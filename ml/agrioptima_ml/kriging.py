"""Ordinary Kriging for soil fields (production version of notebooks/01_kriging_soil.ipynb).

Compares kriging (3 variograms) with IDW, Random Forest and a mean baseline using
leave-one-out CV, then saves the final models and a district-level soil table.

CLI:  python -m agrioptima_ml.kriging
"""
from __future__ import annotations

import warnings

import joblib
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402
import pandas as pd  # noqa: E402
from pykrige.ok import OrdinaryKriging  # noqa: E402
from scipy.spatial import Delaunay  # noqa: E402
from sklearn.ensemble import RandomForestRegressor  # noqa: E402
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score  # noqa: E402
from sklearn.model_selection import LeaveOneOut, cross_val_predict  # noqa: E402

from . import config as C  # noqa: E402
from .utils import (  # noqa: E402
    frame_hash,
    haversine_km,
    library_versions,
    log,
    setup_logging,
    synthetic_flag,
    write_csv,
    write_json,
)

# ---------------------------------------------------------------------------
# Data
# ---------------------------------------------------------------------------


def synth_soil_points(n: int = 70) -> pd.DataFrame:
    """Spatially correlated placeholder field (flagged synthetic)."""
    rng = np.random.default_rng(C.SEED)

    def grf(n_feat=40, length=1.8):
        W = rng.normal(0, 1 / length, (n_feat, 2))
        b = rng.uniform(0, 2 * np.pi, n_feat)
        return lambda la, lo: np.sqrt(2 / n_feat) * np.cos(np.c_[la, lo] @ W.T + b).sum(1)

    lat = rng.uniform(*C.BBOX["lat"], n)
    lon = rng.uniform(*C.BBOX["lon"], n)
    f1, f2, f3 = grf(), grf(), grf()
    return pd.DataFrame(dict(
        lat=lat, lon=lon,
        ph=8.0 + 0.30 * f1(lat, lon) + rng.normal(0, 0.05, n),
        nitrogen_pct=np.clip(0.045 + 0.012 * f2(lat, lon) + rng.normal(0, 0.003, n), 0.01, None),
        moisture_pct=np.clip(18 + 5 * f3(lat, lon) + rng.normal(0, 0.8, n), 3, None),
        is_synthetic=True,
    ))


def load_soil_points(paths: C.Paths, allow_synthetic: bool = True) -> tuple[pd.DataFrame, bool]:
    path = paths.raw / "soil_points.csv"
    if path.exists():
        pts = pd.read_csv(path)
        need = {"lat", "lon", *C.SOIL_TARGETS}
        if not need <= set(pts.columns):
            # The yield model needs all three soil features, so fail loudly here.
            raise ValueError(f"soil_points.csv needs columns {sorted(need)}")
        synth = synthetic_flag(pts)
        pts = pts.dropna(subset=["lat", "lon", *C.SOIL_TARGETS])
        # Repeated coordinates make the kriging system singular: average them.
        if pts.duplicated(["lat", "lon"]).any():
            log.warning("Averaging %d duplicate soil sample locations",
                        int(pts.duplicated(["lat", "lon"]).sum()))
            pts = pts.groupby(["lat", "lon"], as_index=False, sort=False)[C.SOIL_TARGETS].mean()
        pts = pts.reset_index(drop=True)
        if len(pts) < 5:
            raise ValueError("soil_points.csv needs at least 5 distinct sample locations")
        log.info("Loaded %d soil points | synthetic=%s", len(pts), synth)
        return pts, synth
    if not allow_synthetic:
        raise FileNotFoundError("data/raw/soil_points.csv not found and synthetic data disabled.")
    pts = synth_soil_points()
    log.warning("Generated %d SYNTHETIC soil points", len(pts))
    return pts, True


# ---------------------------------------------------------------------------
# Cross-validation
# ---------------------------------------------------------------------------


def make_ok(lon, lat, z, model: str) -> OrdinaryKriging:
    return OrdinaryKriging(lon, lat, z, variogram_model=model, coordinates_type="geographic",
                           verbose=False, enable_plotting=False)


def loo_kriging(df: pd.DataFrame, target: str, model: str) -> np.ndarray:
    n = len(df)
    lon, lat, z = df.lon.values, df.lat.values, df[target].values
    pred = np.zeros(n)
    for i in range(n):
        m = np.arange(n) != i
        ok = make_ok(lon[m], lat[m], z[m], model)
        pred[i] = float(np.asarray(ok.execute("points", lon[i:i + 1], lat[i:i + 1])[0])[0])
    return pred


def loo_idw(df: pd.DataFrame, target: str, power: float = 2.0) -> np.ndarray:
    n = len(df)
    lon, lat, z = df.lon.values, df.lat.values, df[target].values
    pred = np.zeros(n)
    for i in range(n):
        m = np.arange(n) != i
        d = haversine_km(lat[i], lon[i], lat[m], lon[m]) + 1e-6
        w = 1 / d**power
        pred[i] = (w * z[m]).sum() / w.sum()
    return pred


def loo_rf(df: pd.DataFrame, target: str) -> np.ndarray:
    X = df[["lat", "lon"]].values
    # n_jobs does not change a random forest's numbers; 1 avoids per-fit thread start-up cost.
    rf = RandomForestRegressor(n_estimators=200, min_samples_leaf=2, random_state=C.SEED, n_jobs=1)
    return cross_val_predict(rf, X, df[target].values, cv=LeaveOneOut())


def metr(y, p) -> dict:
    return dict(rmse=float(np.sqrt(mean_squared_error(y, p))), mae=float(mean_absolute_error(y, p)),
                r2=float(r2_score(y, p)))


def cross_validate(pts: pd.DataFrame) -> pd.DataFrame:
    results = []
    for t in C.SOIL_TARGETS:
        y = pts[t].values
        methods = {f"kriging_{v}": loo_kriging(pts, t, v) for v in C.VARIOGRAMS}
        methods["idw"] = loo_idw(pts, t)
        methods["random_forest"] = loo_rf(pts, t)
        methods["mean_baseline"] = np.array([np.delete(y, i).mean() for i in range(len(y))])
        for name, p in methods.items():
            results.append(dict(target=t, method=name, **metr(y, p)))
    return pd.DataFrame(results)


def best_variograms(res: pd.DataFrame) -> dict[str, str]:
    out = {}
    for t in C.SOIL_TARGETS:
        sub = res[(res.target == t) & res.method.str.startswith("kriging_")].sort_values("rmse")
        out[t] = sub.iloc[0].method.replace("kriging_", "")
    return out


# ---------------------------------------------------------------------------
# Prediction (used by the API)
# ---------------------------------------------------------------------------


def interpolate_points(bundle: dict, lats, lons) -> pd.DataFrame:
    """Soil values and kriging std-dev at many points. Columns: <t>, <t>_std."""
    lats = np.atleast_1d(np.asarray(lats, dtype=float))
    lons = np.atleast_1d(np.asarray(lons, dtype=float))
    out = {}
    for t, ok in bundle["models"].items():
        z, ss = ok.execute("points", lons, lats)
        out[t] = np.asarray(z, dtype=float).reshape(-1)
        out[f"{t}_std"] = np.sqrt(np.clip(np.asarray(ss, dtype=float).reshape(-1), 0, None))
    return pd.DataFrame(out)


def interpolate(bundle: dict, lat: float, lon: float) -> dict[str, dict[str, float]]:
    row = interpolate_points(bundle, [lat], [lon]).iloc[0]
    return {t: dict(value=float(row[t]), std=float(row[f"{t}_std"])) for t in bundle["models"]}


def sampled_area_check(bundle: dict, lat: float, lon: float) -> dict:
    """Is the point inside the convex hull of the soil samples (and inside Punjab bbox)?"""
    pts = np.asarray(bundle["sample_points"], dtype=float)  # [[lat, lon], ...]
    inside_hull = bool(Delaunay(pts).find_simplex([[lat, lon]])[0] >= 0)
    nearest = float(haversine_km(lat, lon, pts[:, 0], pts[:, 1]).min())
    bbox = bundle["bbox"]
    inside_bbox = bbox["lat"][0] <= lat <= bbox["lat"][1] and bbox["lon"][0] <= lon <= bbox["lon"][1]
    return dict(inside_hull=inside_hull, inside_bbox=bool(inside_bbox), nearest_sample_km=nearest,
                outside_sampled_area=not (inside_hull and inside_bbox))


# ---------------------------------------------------------------------------
# Pipeline step
# ---------------------------------------------------------------------------


def _plots(res: pd.DataFrame, pts: pd.DataFrame, models: dict, variograms: dict, paths: C.Paths) -> None:
    fig, ax = plt.subplots(figsize=(8, 4))
    piv = res[res.method != "mean_baseline"].pivot(index="method", columns="target", values="rmse")
    (piv / piv.max()).plot.bar(ax=ax)
    ax.set_ylabel("RMSE (normalised per target)")
    ax.set_title("LOO-CV: lower is better")
    fig.tight_layout()
    fig.savefig(paths.plots / "kriging_vs_baselines.png", dpi=150)
    plt.close(fig)

    gl = np.linspace(*C.BBOX["lon"], 70)
    ga = np.linspace(*C.BBOX["lat"], 70)
    fig, axes = plt.subplots(1, len(models), figsize=(5.2 * len(models), 4.6))
    for ax, t in zip(np.atleast_1d(axes), models):
        z, _ = models[t].execute("grid", gl, ga)
        im = ax.imshow(np.asarray(z), origin="lower", extent=[gl[0], gl[-1], ga[0], ga[-1]], aspect="auto")
        ax.scatter(pts.lon, pts.lat, c="k", s=8)
        ax.set_title(f"{C.SOIL_LABELS[t]} ({variograms[t]})")
        plt.colorbar(im, ax=ax, shrink=0.8)
    fig.tight_layout()
    fig.savefig(paths.plots / "kriging_fields.png", dpi=150)
    plt.close(fig)


def run(paths: C.Paths | None = None, make_plots: bool = True, allow_synthetic: bool = True) -> dict:
    paths = (paths or C.Paths.from_root()).ensure()
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        pts, soil_synth = load_soil_points(paths, allow_synthetic)
        res = cross_validate(pts)
        variograms = best_variograms(res)
        models = {t: make_ok(pts.lon.values, pts.lat.values, pts[t].values, variograms[t])
                  for t in C.SOIL_TARGETS}
        if make_plots:
            _plots(res, pts, models, variograms, paths)

        bundle = dict(
            models=models, targets=list(C.SOIL_TARGETS), variograms=variograms, bbox=C.BBOX,
            synthetic=soil_synth,
            sample_points=pts[["lat", "lon"]].values.tolist(),
            model_version=frame_hash(pts[["lat", "lon", *C.SOIL_TARGETS]], str(variograms)),
            libraries=library_versions("pykrige", "numpy", "scipy"),
        )
        joblib.dump(bundle, paths.artifacts / "kriging_models.joblib")

        rows = []
        for district, (lat, lon) in C.DISTRICT_CENTROIDS.items():
            v = interpolate(bundle, lat, lon)
            rows.append(dict(district=district, lat=lat, lon=lon,
                             **{t: v[t]["value"] for t in C.SOIL_TARGETS},
                             **{f"{t}_std": v[t]["std"] for t in C.SOIL_TARGETS}))
        write_csv(pd.DataFrame(rows).assign(is_synthetic=soil_synth), paths.processed / "district_soil.csv")

    metrics = dict(soil_is_synthetic=soil_synth, n_points=len(pts), cv="leave-one-out",
                   best_variogram=variograms, results=res.round(5).to_dict(orient="records"))
    write_json(paths.artifacts / "metrics_kriging.json", metrics)
    log.info("Kriging done: variograms=%s synthetic=%s", variograms, soil_synth)
    return metrics


def main() -> None:
    setup_logging()
    run()


if __name__ == "__main__":
    main()
