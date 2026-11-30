"""Data preparation (production version of notebooks/00_data_prep.ipynb).

Daily weather -> season features per district x crop x year, plus yields
(real file if present, otherwise flagged synthetic placeholders).

CLI:  python -m agrioptima_ml.data_prep
"""
from __future__ import annotations

import argparse
from pathlib import Path

import numpy as np
import pandas as pd
import requests

from . import config as C
from .utils import log, parse_flag, setup_logging, synthetic_flag, write_csv, write_json

NASA_URL = "https://power.larc.nasa.gov/api/temporal/daily/point"
RENAME = {
    "T2M": "tmean", "T2M_MAX": "tmax", "T2M_MIN": "tmin",
    "PRECTOTCORR": "rain", "ALLSKY_SFC_SW_DWN": "solar",
}

# ---------------------------------------------------------------------------
# Weather
# ---------------------------------------------------------------------------


def fetch_nasa(lat: float, lon: float, y0: int, y1: int) -> pd.DataFrame:
    params = dict(
        parameters=",".join(RENAME), community="AG", longitude=lon, latitude=lat,
        start=f"{y0}0101", end=f"{y1}1231", format="JSON",
    )
    r = requests.get(NASA_URL, params=params, timeout=180)
    r.raise_for_status()
    p = r.json()["properties"]["parameter"]
    df = pd.DataFrame(p).rename(columns=RENAME)
    df.index = pd.to_datetime(df.index, format="%Y%m%d")
    df.index.name = "date"
    df = df.replace(-999, np.nan).interpolate(limit=5)
    return df[C.WEATHER_COLS]


def synth_weather(lat: float, lon: float, y0: int, y1: int, rng: np.random.Generator) -> pd.DataFrame:
    dates = pd.date_range(f"{y0}-01-01", f"{y1}-12-31")
    n = len(dates)
    doy = dates.dayofyear.values
    years = dates.year.values
    arid = np.clip((32.5 - lat) / 4.5, 0, 1)  # south = hotter + drier
    ya = pd.Series({y: rng.normal(0, 0.9) for y in range(y0, y1 + 1)})[years].values
    rm = pd.Series({y: rng.lognormal(0, 0.35) for y in range(y0, y1 + 1)})[years].values
    tmean = 24.5 + 11.5 * np.sin(2 * np.pi * (doy - 105) / 365) + 1.5 * arid + ya + rng.normal(0, 1.5, n)
    tmax = tmean + 7 + rng.normal(0, 1.2, n)
    tmin = tmean - 7 + rng.normal(0, 1.2, n)
    monsoon = np.exp(-(((doy - 210) / 35) ** 2))
    winter = 0.25 * np.exp(-(((doy - 45) / 40) ** 2))
    p_rain = np.clip(0.04 + 0.45 * monsoon + 0.12 * winter, 0, 0.6) * (1 - 0.45 * arid)
    wet = rng.random(n) < p_rain
    rain = np.where(wet, rng.gamma(1.2, 9, n) * (0.5 + monsoon) * rm, 0.0)
    solar = 17 + 8 * np.sin(2 * np.pi * (doy - 80) / 365) - 0.06 * rain + rng.normal(0, 1.2, n)
    return pd.DataFrame(
        dict(tmean=tmean, tmax=tmax, tmin=tmin, rain=rain, solar=solar),
        index=pd.Index(dates, name="date"),
    )


def find_weather_file(raw: Path) -> Path | None:
    for name in ("weather_daily.csv.gz", "weather_daily.csv"):
        if (raw / name).exists():
            return raw / name
    return None


def load_weather_file(path: Path) -> tuple[dict[str, pd.DataFrame], bool]:
    wd = pd.read_csv(path, parse_dates=["date"])
    need = {"district", "date", *C.WEATHER_COLS}
    if not need <= set(wd.columns):
        raise ValueError(f"{path.name} needs columns {sorted(need)}; missing {sorted(need - set(wd.columns))}")
    flag = synthetic_flag(wd)
    out = {}
    for d in C.DISTRICTS:
        sub = wd[wd.district == d]
        if sub.empty:
            raise ValueError(f"{path.name} has no rows for district '{d}'")
        if sub.date.duplicated().any():
            raise ValueError(f"{path.name} has duplicate dates for district '{d}'")
        out[d] = sub.set_index("date")[C.WEATHER_COLS].sort_index()
    return out, flag


def get_weather(
    paths: C.Paths,
    end_year: int = C.END_YEAR,
    allow_synthetic: bool = True,
    force_synthetic: bool = False,
) -> tuple[dict[str, pd.DataFrame], bool]:
    """Weather source priority: raw file -> NASA cache -> NASA POWER -> synthetic."""
    wfile = find_weather_file(paths.raw)
    if wfile is not None and not force_synthetic:
        weather, flag = load_weather_file(wfile)
        log.info("Loaded weather from %s | synthetic=%s", wfile.name, flag)
        return weather, flag

    rng = np.random.default_rng(C.SEED)
    y0 = C.START_YEAR - 1  # wheat season starts in Nov of the previous year
    cache_dir = paths.raw / "weather_cache"
    weather: dict[str, pd.DataFrame] = {}
    flags: list[bool] = []
    for district, (lat, lon) in C.DISTRICT_CENTROIDS.items():
        cache = cache_dir / f"weather_{district.replace(' ', '_')}.csv"
        df, synth = None, False
        if cache.exists() and not force_synthetic:
            df = pd.read_csv(cache, index_col="date", parse_dates=True)
            # The flag is stored as a column: DataFrame.attrs does not survive a CSV round-trip.
            synth = synthetic_flag(df)
            df = df[C.WEATHER_COLS]
        if df is None and not force_synthetic:
            try:
                df = fetch_nasa(lat, lon, y0, end_year)
                cache_dir.mkdir(parents=True, exist_ok=True)
                df.assign(is_synthetic=False).to_csv(cache)
                log.info("[NASA] %s: %d days", district, len(df))
            except Exception as exc:  # network/API failure -> fallback
                log.warning("[NASA] %s failed: %s: %.80s", district, type(exc).__name__, exc)
        if df is None:
            if not allow_synthetic:
                raise RuntimeError("Weather download failed and synthetic weather is disabled.")
            df, synth = synth_weather(lat, lon, y0, end_year, rng), True
            log.warning("[SYNTHETIC] weather for %s", district)
        weather[district] = df
        flags.append(synth)
    return weather, any(flags)


# ---------------------------------------------------------------------------
# Season features
# ---------------------------------------------------------------------------


def season_window(year: int, crop: str) -> tuple[pd.Timestamp, pd.Timestamp]:
    c = C.SEASON_WINDOWS[crop]
    start = pd.Timestamp(year - 1 if c["prev"] else year, c["start"], 1)
    end = pd.Timestamp(year, c["end"], 1) + pd.offsets.MonthEnd(0)
    return start, end


def season_features(w: pd.DataFrame, crop: str, year: int) -> dict | None:
    s, e = season_window(year, crop)
    x = w.loc[s:e]
    if len(x) < 0.9 * ((e - s).days + 1):
        return None
    late = x.iloc[-45:]
    return dict(
        tmean=x.tmean.mean(), tmax=x.tmax.mean(), tmin=x.tmin.mean(), dtr=(x.tmax - x.tmin).mean(),
        rain_total=x.rain.sum(), rain_days=int((x.rain > 1).sum()), solar=x.solar.mean(),
        hot_days35=int((x.tmax > 35).sum()), hot_days40=int((x.tmax > 40).sum()),
        tmax_late=late.tmax.mean(), rain_late=late.rain.sum(), tmin_early=x.iloc[:30].tmin.mean(),
    )


def build_season_features(weather: dict[str, pd.DataFrame], end_year: int) -> pd.DataFrame:
    rows = []
    for district in C.DISTRICTS:
        for crop in C.SEASON_WINDOWS:
            for year in range(C.START_YEAR, end_year + 1):
                f = season_features(weather[district], crop, year)
                if f:
                    rows.append(dict(district=district, crop=crop, year=year, **f))
    if not rows:
        raise ValueError("No complete crop season found in the weather data.")
    return pd.DataFrame(rows)


# ---------------------------------------------------------------------------
# Yields
# ---------------------------------------------------------------------------


def load_yields(path: Path) -> pd.DataFrame:
    y = pd.read_csv(path)
    need = {"district", "year", "crop", "yield_t_ha"}
    if not need <= set(y.columns):
        raise ValueError(f"{path.name} needs columns {sorted(need)}")
    y["crop"] = y["crop"].astype(str).str.lower().str.strip()
    y["district"] = y["district"].astype(str).str.strip()
    unknown = set(y.district) - set(C.DISTRICTS)
    if unknown:
        log.warning("Districts not in our list (dropped): %s", sorted(unknown))
    unknown_crops = set(y.crop) - set(C.MODEL_CROPS)
    if unknown_crops:
        log.warning("Crops without a season window (dropped): %s", sorted(unknown_crops))
    y = y[y.district.isin(C.DISTRICTS) & y.crop.isin(C.MODEL_CROPS)].copy()
    bad = y.yield_t_ha.isna() | (y.yield_t_ha <= 0)
    if bad.any():
        log.warning("Dropping %d rows with missing or non-positive yield", int(bad.sum()))
        y = y[~bad]
    dup = y.duplicated(["district", "crop", "year"])
    if dup.any():
        raise ValueError(f"{path.name} has {int(dup.sum())} duplicate (district, crop, year) rows")
    if "is_synthetic" not in y.columns:
        y["is_synthetic"] = False
    else:
        y["is_synthetic"] = y["is_synthetic"].map(parse_flag).astype(bool)
    return y


def synth_yields(feat: pd.DataFrame) -> pd.DataFrame:
    """Placeholder yields so the pipeline can be built and tested. Not real data."""
    z = lambda s: (s - s.mean()) / s.std()  # noqa: E731
    drng = np.random.default_rng(C.SEED + 1)
    d_eff = {d: drng.normal(0, 0.07) for d in C.DISTRICTS}
    out = []
    for crop, g in feat.groupby("crop"):
        g = g.copy()
        h, lh, r, s = C.SYNTH_SENSITIVITY[crop]
        factor = (
            1 - 0.06 * h * np.clip(z(g.tmean), 0, None) - 0.05 * lh * np.clip(z(g.tmax_late), 0, None)
            + 0.06 * r * np.tanh(z(g.rain_total)) + 0.03 * s * z(g.solar)
            - 0.015 * (g.hot_days40 > 10)
        )
        trend = 1 + 0.012 * (g.year - C.START_YEAR)
        noise = drng.normal(0, 0.04, len(g))
        g["yield_t_ha"] = (
            C.SYNTH_BASE_YIELD[crop] * factor * trend * (1 + g.district.map(d_eff)) * (1 + noise)
        ).clip(lower=0.1)
        out.append(g[["district", "year", "crop", "yield_t_ha"]])
    y = pd.concat(out)
    y["is_synthetic"] = True
    return y


# ---------------------------------------------------------------------------
# Pipeline step
# ---------------------------------------------------------------------------


def write_templates(raw: Path) -> None:
    tdir = raw / "templates"
    write_csv(
        pd.DataFrame([("Lahore", 2019, "wheat", 3.1), ("Lahore", 2020, "wheat", 3.0)],
                     columns=["district", "year", "crop", "yield_t_ha"]),
        tdir / "yields_template.csv",
    )
    write_csv(
        pd.DataFrame([(31.55, 74.34, 8.1, 0.045, 17.5), (30.16, 71.52, 8.3, 0.038, 15.2)],
                     columns=["lat", "lon", "ph", "nitrogen_pct", "moisture_pct"]),
        tdir / "soil_points_template.csv",
    )


def run(
    paths: C.Paths | None = None,
    allow_synthetic_weather: bool = True,
    allow_synthetic_yields: bool = True,
    force_synthetic_weather: bool = False,
) -> dict:
    paths = (paths or C.Paths.from_root()).ensure()
    yields_path = paths.raw / "yields.csv"
    yields = load_yields(yields_path) if yields_path.exists() else None
    end_year = C.END_YEAR if yields is None or yields.empty else max(C.END_YEAR, int(yields.year.max()))

    weather, weather_synth = get_weather(paths, end_year, allow_synthetic_weather, force_synthetic_weather)
    end_year = max(end_year, max(int(w.index.max().year) for w in weather.values()))
    daily = pd.concat(weather, names=["district"]).reset_index()
    write_csv(daily.assign(is_synthetic=weather_synth), paths.processed / "weather_daily.csv.gz")
    # Monthly mean day/night temperature per district (used for transit temperature).
    clim = (daily.assign(month=pd.to_datetime(daily.date).dt.month)
            .groupby(["district", "month"], sort=True)[["tmax", "tmin"]].mean().round(3).reset_index())
    write_csv(clim.assign(is_synthetic=weather_synth), paths.processed / "climatology_monthly.csv")

    feat = build_season_features(weather, end_year)
    write_csv(feat, paths.processed / "season_features.csv")

    if yields is None:
        if not allow_synthetic_yields:
            raise FileNotFoundError("data/raw/yields.csv not found and synthetic yields are disabled.")
        yields = synth_yields(feat)
        log.warning("Generated SYNTHETIC yields: %d rows", len(yields))
    yields_synth = synthetic_flag(yields)
    write_csv(yields, paths.processed / "yields.csv")

    summary = dict(
        weather_is_synthetic=weather_synth,
        yields_are_synthetic=yields_synth,
        districts=len(C.DISTRICTS),
        crops=C.MODEL_CROPS,
        years=[int(yields.year.min()), int(yields.year.max())],
        season_feature_rows=len(feat),
        yield_rows=len(yields),
    )
    write_json(paths.processed / "data_summary.json", summary)
    write_templates(paths.raw)
    log.info("Data prep done: %s", summary)
    return summary


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--force-synthetic-weather", action="store_true")
    ap.add_argument("--no-synthetic", action="store_true", help="fail instead of generating synthetic data")
    args = ap.parse_args()
    setup_logging()
    run(
        allow_synthetic_weather=not args.no_synthetic,
        allow_synthetic_yields=not args.no_synthetic,
        force_synthetic_weather=args.force_synthetic_weather,
    )


if __name__ == "__main__":
    main()
