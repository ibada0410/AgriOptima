"""Mandi (wholesale market) list and placeholder price history.

* Names: widely used market names (e.g. Badami Bagh and Akbari Mandi in Lahore, Ganj
  Mandi in Rawalpindi) plus the conventional "Ghalla Mandi" (grain) / "Sabzi Mandi"
  (fruit & vegetable) naming for other cities. NOT verified against an official register.
* Coordinates: APPROXIMATE (city-level), never survey data.
* Accepted crops: ASSUMPTION. In practice sugarcane mostly goes to sugar mills and
  seed cotton to ginneries; they are attached to grain markets here for the demo.
* Prices: SYNTHETIC.

Real files with the same columns dropped into data/raw/ replace these; existing files
are never overwritten.
"""
from __future__ import annotations

from pathlib import Path

import numpy as np
import pandas as pd

from .. import config as C
from ..utils import log, parse_flag, write_csv

GRAIN = "wheat;rice;maize"
GRAIN_COTTON = "wheat;rice;maize;cotton;sugarcane"
VEG = "potato;tomato;mango"
GENERAL = "wheat;rice;maize;potato;tomato"

# name, lat, lon, district, crops
MANDIS: list[tuple[str, float, float, str, str]] = [
    ("Badami Bagh Fruit and Vegetable Market", 31.5970, 74.3170, "Lahore", VEG),
    ("Akbari Mandi", 31.5840, 74.3205, "Lahore", GRAIN),
    ("Kot Lakhpat Sabzi Mandi", 31.4620, 74.3350, "Lahore", VEG),
    ("Ghalla Mandi Faisalabad", 31.4180, 73.0800, "Faisalabad", GRAIN_COTTON),
    ("Sabzi Mandi Faisalabad", 31.3950, 73.0550, "Faisalabad", VEG),
    ("Ghalla Mandi Multan", 30.1930, 71.4700, "Multan", GRAIN_COTTON),
    ("Sabzi Mandi Multan", 30.1650, 71.5000, "Multan", VEG),
    ("Ganj Mandi Rawalpindi", 33.6140, 73.0550, "Rawalpindi", GRAIN),
    ("Sabzi Mandi Rawalpindi", 33.6330, 73.0450, "Rawalpindi", VEG),
    ("Ghalla Mandi Sargodha", 32.0750, 72.6860, "Sargodha", GRAIN_COTTON),
    ("Sabzi Mandi Sargodha", 32.0920, 72.6620, "Sargodha", VEG),
    ("Ghalla Mandi Gujranwala", 32.1620, 74.1830, "Gujranwala", GRAIN),
    ("Sabzi Mandi Gujranwala", 32.1730, 74.1680, "Gujranwala", VEG),
    ("Ghalla Mandi Bahawalpur", 29.3900, 71.6700, "Bahawalpur", GRAIN_COTTON),
    ("Sabzi Mandi Bahawalpur", 29.4050, 71.6850, "Bahawalpur", VEG),
    ("Ghalla Mandi Sahiwal", 30.6600, 73.1010, "Sahiwal", GRAIN_COTTON),
    ("Sabzi Mandi Sahiwal", 30.6740, 73.1220, "Sahiwal", VEG),
    ("Ghalla Mandi Rahim Yar Khan", 28.4230, 70.3030, "Rahim Yar Khan", GRAIN_COTTON),
    ("Sabzi Mandi Rahim Yar Khan", 28.4120, 70.2900, "Rahim Yar Khan", VEG),
    ("Ghalla Mandi Dera Ghazi Khan", 30.0520, 70.6400, "Dera Ghazi Khan", GRAIN_COTTON),
    ("Sabzi Mandi Dera Ghazi Khan", 30.0420, 70.6520, "Dera Ghazi Khan", VEG),
    ("Ghalla Mandi Jhang", 31.2720, 72.3240, "Jhang", GRAIN_COTTON),
    ("Ghalla Mandi Okara", 30.8100, 73.4490, "Okara", GRAIN_COTTON),
    ("Sabzi Mandi Okara", 30.8200, 73.4620, "Okara", VEG),
    ("Ghalla Mandi Sialkot", 32.4900, 74.5330, "Sialkot", GRAIN),
    ("Sabzi Mandi Sialkot", 32.5050, 74.5150, "Sialkot", VEG),
    ("Ghalla Mandi Bahawalnagar", 29.9930, 73.2500, "Bahawalnagar", GRAIN_COTTON + ";potato;tomato"),
]

# crop -> (seasonal amplitude, day of year when the price peaks, months traded)
_SEASONALITY = {
    "wheat": (0.08, 20, None), "rice": (0.07, 150, None), "cotton": (0.07, 140, None),
    "maize": (0.10, 350, None), "sugarcane": (0.04, 250, None), "potato": (0.28, 300, None),
    "tomato": (0.40, 320, None), "mango": (0.20, 125, (5, 6, 7, 8, 9)),
}
PRICE_START, PRICE_END = "2024-01-01", "2026-11-23"
PRICE_REFERENCE_DATE = "2026-01-01"  # config base prices refer to this date
ANNUAL_PRICE_DRIFT = 0.07


def mandi_frame() -> pd.DataFrame:
    df = pd.DataFrame(MANDIS, columns=["name", "lat", "lon", "district", "crops_accepted"])
    return df.assign(coords_approximate=True, is_synthetic=True)


def synth_prices(mandis: pd.DataFrame) -> pd.DataFrame:
    rng = np.random.default_rng(C.SEED + 7)
    dates = pd.date_range(PRICE_START, PRICE_END, freq="W-MON")
    ref = pd.Timestamp(PRICE_REFERENCE_DATE)
    years = ((dates - ref).days / 365.25).to_numpy()
    doy = dates.dayofyear.to_numpy()
    rows = []
    for m in mandis.itertuples():
        mandi_factor = rng.normal(0, 0.035)
        for crop in str(m.crops_accepted).split(";"):
            amp, peak, months = _SEASONALITY[crop]
            noise = np.zeros(len(dates))
            shocks = rng.normal(0, 0.018, len(dates))
            for i in range(1, len(dates)):
                noise[i] = 0.75 * noise[i - 1] + shocks[i]
            price = (
                C.CROP_ECONOMICS[crop]["price_pkr_per_40kg"]
                * (1 + amp * np.cos(2 * np.pi * (doy - peak) / 365.25))
                * (1 + ANNUAL_PRICE_DRIFT) ** years
                * (1 + mandi_factor + rng.normal(0, 0.025))
                * (1 + noise)
            )
            for d, p in zip(dates, price):
                if months and d.month not in months:
                    continue
                rows.append((m.name, crop, d.date().isoformat(), round(float(p), 1), True))
    return pd.DataFrame(rows, columns=["mandi", "crop", "date", "price_pkr_per_40kg", "is_synthetic"])


def load_mandis(raw: Path) -> pd.DataFrame:
    path = raw / "mandis.csv"
    if not path.exists():
        raise FileNotFoundError(f"{path} not found; run `make train` (market step).")
    df = pd.read_csv(path)
    need = {"name", "lat", "lon", "district", "crops_accepted"}
    if not need <= set(df.columns):
        raise ValueError(f"mandis.csv needs columns {sorted(need)}")
    if df.name.duplicated().any():
        raise ValueError("mandis.csv has duplicate mandi names")
    df["is_synthetic"] = df["is_synthetic"].map(parse_flag).astype(bool) if "is_synthetic" in df else False
    if "coords_approximate" in df:
        df["coords_approximate"] = df["coords_approximate"].map(parse_flag).astype(bool)
    else:
        df["coords_approximate"] = False
    return df


def load_prices(raw: Path) -> pd.DataFrame:
    path = raw / "mandi_prices.csv"
    if not path.exists():
        raise FileNotFoundError(f"{path} not found; run `make train` (market step).")
    df = pd.read_csv(path, parse_dates=["date"])
    need = {"mandi", "crop", "date", "price_pkr_per_40kg"}
    if not need <= set(df.columns):
        raise ValueError(f"mandi_prices.csv needs columns {sorted(need)}")
    df["crop"] = df.crop.str.lower().str.strip()
    df = df[df.price_pkr_per_40kg > 0].copy()
    df["is_synthetic"] = df["is_synthetic"].map(parse_flag).astype(bool) if "is_synthetic" in df else False
    return df


def run(paths: C.Paths | None = None) -> dict:
    """Create placeholder mandi files only if they are missing, then validate."""
    paths = (paths or C.Paths.from_root()).ensure()
    mfile, pfile = paths.raw / "mandis.csv", paths.raw / "mandi_prices.csv"
    if not mfile.exists():
        write_csv(mandi_frame(), mfile)
        log.warning("Generated mandis.csv (approximate coordinates)")
    mandis = load_mandis(paths.raw)
    if not pfile.exists():
        unknown = {c for s in mandis.crops_accepted for c in str(s).split(";")} - set(_SEASONALITY)
        if unknown:
            raise ValueError(f"Cannot synthesise prices for unknown crops {unknown}; provide mandi_prices.csv")
        write_csv(synth_prices(mandis), pfile)
        log.warning("Generated SYNTHETIC mandi_prices.csv")
    prices = load_prices(paths.raw)
    return dict(mandis=len(mandis), price_rows=len(prices),
                prices_synthetic=bool(prices.is_synthetic.any()),
                mandis_synthetic=bool(mandis.is_synthetic.any()))
