"""Yield forecasting (production version of notebooks/02_yield_model.ipynb).

Methodology (from the notebook):
  * time split: train <= 2015, validation 2016-2018, test 2019+
  * model selection on validation only; refit on train+validation; test once
  * baselines: crop mean, crop linear trend, persistence
  * SHAP explanations
Changed for real data (config.NOTEBOOK_MODE restores the notebook):
  * the history forecasts (last year, 3-year mean) are candidates too, chosen only if they
    win on the validation years
  * the band is a relative conformal band around the chosen forecast, calibrated on the
    validation years (the notebook used LightGBM quantile models + conformal widening)

CLI:  python -m agrioptima_ml.yield_model
"""
from __future__ import annotations

import json
import warnings

import joblib
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402
import pandas as pd  # noqa: E402
import shap  # noqa: E402
from lightgbm import LGBMRegressor  # noqa: E402
from sklearn.linear_model import Ridge  # noqa: E402
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score  # noqa: E402
from sklearn.pipeline import make_pipeline  # noqa: E402
from sklearn.preprocessing import StandardScaler  # noqa: E402
from xgboost import XGBRegressor  # noqa: E402

from . import config as C  # noqa: E402
from .explain import tree_or_linear_shap  # noqa: E402
from .utils import (  # noqa: E402
    frame_hash,
    library_versions,
    log,
    parse_flag,
    read_json,
    setup_logging,
    synthetic_flag,
    write_csv,
    write_json,
)

# Fixed thread counts and LightGBM's deterministic mode make repeated runs identical.
LGBM_DETERMINISM = dict(deterministic=True, force_row_wise=True, n_jobs=1)

# ---------------------------------------------------------------------------
# Modelling table
# ---------------------------------------------------------------------------


def add_lags(df: pd.DataFrame) -> pd.DataFrame:
    """lag1 = yield in year-1; lag3_mean = mean of years t-1..t-3 (at least 2 present).

    Lags are aligned on the calendar year, not on row position, so a gap in a real
    yield file never makes an older year look like "last year".
    """
    keys = ["crop", "district", "year"]
    # One row per calendar year in every series; missing years become NaN yields.
    full = pd.concat(
        pd.DataFrame(dict(crop=crop, district=district, year=range(int(y.min()), int(y.max()) + 1)))
        for (crop, district), y in df.groupby(["crop", "district"])["year"]
    ).merge(df[keys + ["yield_t_ha"]], on=keys, how="left").sort_values(keys)
    g = full.groupby(["crop", "district"])["yield_t_ha"]
    full["lag1"] = g.shift(1)
    # Same rolling arithmetic as the notebook, so results match bit for bit.
    full["lag3_mean"] = g.transform(lambda s: s.shift(1).rolling(3, min_periods=2).mean())
    return df.merge(full[keys + ["lag1", "lag3_mean"]], on=keys, how="left")


def read_flags(paths: C.Paths, yields: pd.DataFrame) -> dict[str, bool]:
    """Synthetic flags carried from earlier steps. Unknown counts as synthetic."""

    def flag(path, key):
        try:
            return parse_flag(read_json(path)[key])
        except (OSError, KeyError, json.JSONDecodeError):
            log.warning("Cannot read %s from %s; treating as synthetic", key, path.name)
            return True

    return dict(
        weather=flag(paths.processed / "data_summary.json", "weather_is_synthetic"),
        yields=synthetic_flag(yields) if "is_synthetic" in yields.columns
        else flag(paths.processed / "data_summary.json", "yields_are_synthetic"),
        soil=flag(paths.artifacts / "metrics_kriging.json", "soil_is_synthetic"),
    )


def build_table(paths: C.Paths) -> tuple[pd.DataFrame, dict[str, bool]]:
    for name in ("season_features.csv", "yields.csv", "district_soil.csv"):
        if not (paths.processed / name).exists():
            raise FileNotFoundError(f"{name} missing in {paths.processed}; run data prep and kriging first.")
    feat = pd.read_csv(paths.processed / "season_features.csv")
    yld = pd.read_csv(paths.processed / "yields.csv")
    soil = pd.read_csv(paths.processed / "district_soil.csv")[["district"] + C.SOIL_FEATS]
    flags = read_flags(paths, yld)
    # Lags come from the full yield history, then rows are joined to features.
    lagged = add_lags(yld[["district", "year", "crop", "yield_t_ha"]])
    df = lagged.merge(feat, on=["district", "crop", "year"]).merge(soil, on="district")
    df = df.sort_values(["crop", "district", "year"]).reset_index(drop=True)
    df = df.dropna(subset=C.LAG_FEATS).reset_index(drop=True)
    return df, flags


# ---------------------------------------------------------------------------
# Models, baselines, metrics
# ---------------------------------------------------------------------------


class HistoryModel:
    """Forecast = one history feature: last year's yield or the mean of the last three.

    Behaves like a fitted scikit-learn regressor. `base_` (the training mean of the
    forecast) is the SHAP base value: the whole difference is owed to that one feature.
    """

    def __init__(self, feature: str):
        self.feature = feature
        self.base_ = 0.0

    def fit(self, X: pd.DataFrame, y=None) -> HistoryModel:
        self.base_ = float(np.mean(X[self.feature]))
        return self

    def predict(self, X: pd.DataFrame) -> np.ndarray:
        return np.asarray(X[self.feature], dtype=float)


def make_models() -> dict:
    """The candidates compared on the validation years."""
    models = notebook_models()
    if not C.NOTEBOOK_MODE:
        models.update({name: HistoryModel(f) for name, f in C.HISTORY_CANDIDATES.items()})
    return models


def notebook_models() -> dict:
    return {
        "ridge": make_pipeline(StandardScaler(), Ridge(alpha=3.0)),
        "xgboost": XGBRegressor(
            n_estimators=400, learning_rate=0.03, max_depth=3, subsample=0.8, colsample_bytree=0.8,
            min_child_weight=3, reg_lambda=2.0, random_state=C.SEED, n_jobs=C.XGB_THREADS),
        "lightgbm": LGBMRegressor(
            n_estimators=400, learning_rate=0.03, num_leaves=8, min_child_samples=8, subsample=0.8,
            subsample_freq=1, colsample_bytree=0.8, reg_lambda=2.0, random_state=C.SEED, verbose=-1,
            **LGBM_DETERMINISM),
    }


def metr(y, p) -> dict:
    y, p = np.asarray(y), np.asarray(p)
    return dict(r2=float(r2_score(y, p)), rmse=float(np.sqrt(mean_squared_error(y, p))),
                mae=float(mean_absolute_error(y, p)), mape=float(np.mean(np.abs((y - p) / y)) * 100))


def baseline_preds(tr: pd.DataFrame, te: pd.DataFrame) -> dict[str, np.ndarray]:
    out = {"crop_mean": np.full(len(te), tr.yield_t_ha.mean()), "persistence_lag1": te.lag1.values}
    k, b = np.polyfit(tr.year, tr.yield_t_ha, 1)
    out["crop_linear_trend"] = k * te.year.values + b
    return out


def split(d: pd.DataFrame) -> tuple[pd.DataFrame, pd.DataFrame, pd.DataFrame]:
    return (d[d.year <= C.TRAIN_END], d[(d.year > C.TRAIN_END) & (d.year <= C.VAL_END)],
            d[d.year > C.VAL_END])


# ---------------------------------------------------------------------------
# Quantiles + conformal calibration
# ---------------------------------------------------------------------------


def fit_quantiles(X, y) -> dict:
    out = {}
    for k, a in C.QUANTILE_ALPHAS.items():
        out[k] = LGBMRegressor(
            objective="quantile", alpha=a, n_estimators=300, learning_rate=0.04, num_leaves=8,
            min_child_samples=8, subsample=0.8, subsample_freq=1, colsample_bytree=0.8,
            random_state=C.SEED, verbose=-1, **LGBM_DETERMINISM).fit(X, y)
    return out


def predict_band(qm: dict, X, q: float = 0.0):
    P = np.column_stack([qm["low"].predict(X), qm["median"].predict(X), qm["high"].predict(X)])
    P.sort(axis=1)  # prevent quantile crossing
    return np.clip(P[:, 0] - q, 0, None), P[:, 1], P[:, 2] + q


def _conformal_level(scores: np.ndarray) -> float:
    n = len(scores)
    level = min(1.0, np.ceil((n + 1) * C.TARGET_COVERAGE) / n)
    return float(max(np.quantile(scores, level), 0.0))


def conformal_q(qm: dict, X_cal, y_cal) -> float:
    lo, _, hi = predict_band(qm, X_cal)
    return _conformal_level(np.maximum(lo - y_cal, y_cal - hi))


def relative_q(point_cal: np.ndarray, y_cal: np.ndarray) -> float:
    """Split-conformal width as a share of the forecast: |y - p| / p on held-out years."""
    point_cal = np.asarray(point_cal, dtype=float)
    return _conformal_level(np.abs(np.asarray(y_cal) - point_cal) / np.clip(point_cal, 1e-9, None))


def relative_band(point: np.ndarray, q: float):
    point = np.asarray(point, dtype=float)
    return np.clip(point * (1 - q), 0, None), point, point * (1 + q)


def forecast_band(artifact: dict, X: pd.DataFrame):
    """(low, median, high) for a saved yield artifact, whichever band it was trained with."""
    X = X[artifact["features"]]
    if artifact.get("band_method") == "relative_conformal":
        return relative_band(artifact["model"].predict(X), artifact["conformal_q"])
    return predict_band(artifact["quantile_models"], X, artifact["conformal_q"])


# ---------------------------------------------------------------------------
# Pipeline step
# ---------------------------------------------------------------------------


def _usable_crops(df: pd.DataFrame) -> list[str]:
    out = []
    for crop in C.MODEL_CROPS:
        tr, va, te = split(df[df.crop == crop])
        if len(tr) < 30 or len(va) < 10 or len(te) < 10:
            log.warning("%s: not enough rows (train %d, val %d, test %d) - skipped",
                        crop, len(tr), len(va), len(te))
            continue
        out.append(crop)
    if not out:
        raise ValueError("No crop has enough data for the time-based split.")
    return out


def train(df: pd.DataFrame) -> tuple[pd.DataFrame, dict, pd.DataFrame, dict]:
    """Select on validation, refit on train+val, evaluate on test once."""
    records, selected, preds_test, val_scores = [], {}, [], {}
    for crop in _usable_crops(df):
        tr, va, te = split(df[df.crop == crop])
        trva = pd.concat([tr, va])
        val_rmse = {}
        for name, m in make_models().items():
            m.fit(tr[C.FEATURES], tr.yield_t_ha)
            val_rmse[name] = float(np.sqrt(mean_squared_error(va.yield_t_ha, m.predict(va[C.FEATURES]))))
        best = min(val_rmse, key=val_rmse.get)
        selected[crop], val_scores[crop] = best, val_rmse
        for name, p in baseline_preds(trva, te).items():
            records.append(dict(crop=crop, model=name, selected=False, **metr(te.yield_t_ha, p)))
        for name, m in make_models().items():
            m.fit(trva[C.FEATURES], trva.yield_t_ha)
            p = m.predict(te[C.FEATURES])
            records.append(dict(crop=crop, model=name, selected=(name == best), **metr(te.yield_t_ha, p)))
            if name == best:
                preds_test.append(te[["district", "crop", "year", "yield_t_ha"]].assign(pred=p))
        log.info("%s: best on validation = %s (val RMSE %.3f)", crop, best, val_rmse[best])
    return pd.DataFrame(records), selected, pd.concat(preds_test), val_scores


def calibrate(df: pd.DataFrame, selected: dict[str, str]) -> tuple[pd.DataFrame, dict, dict]:
    """Band per crop, calibrated on the validation years and checked once on the test years.

    Notebook mode: LightGBM 10/50/90% quantile models + conformal widening (the notebook).
    Otherwise: a relative conformal band around the validation-selected forecast. The
    quantile models are still fitted so their raw (uncalibrated) coverage stays comparable.
    """
    cov_rows, qmodels, qadj = [], {}, {}
    for crop, name in selected.items():
        tr, va, te = split(df[df.crop == crop])
        qmodels[crop] = fit_quantiles(tr[C.FEATURES], tr.yield_t_ha)  # train years only
        lo0, _, hi0 = predict_band(qmodels[crop], te[C.FEATURES])
        if C.NOTEBOOK_MODE:
            qadj[crop] = conformal_q(qmodels[crop], va[C.FEATURES], va.yield_t_ha.values)  # validation
            lo, _, hi = predict_band(qmodels[crop], te[C.FEATURES], qadj[crop])
            method = "quantile_conformal"
        else:
            on_train = make_models()[name].fit(tr[C.FEATURES], tr.yield_t_ha)
            qadj[crop] = relative_q(on_train.predict(va[C.FEATURES]), va.yield_t_ha.values)  # validation
            trva = pd.concat([tr, va])
            final = make_models()[name].fit(trva[C.FEATURES], trva.yield_t_ha)
            lo, _, hi = relative_band(final.predict(te[C.FEATURES]), qadj[crop])
            method = "relative_conformal"
        cov_rows.append(dict(
            crop=crop,
            coverage_raw=float(np.mean((te.yield_t_ha >= lo0) & (te.yield_t_ha <= hi0))),
            coverage_calibrated=float(np.mean((te.yield_t_ha >= lo) & (te.yield_t_ha <= hi))),
            band_width_calibrated=float(np.mean(hi - lo)), conformal_q=qadj[crop], band_method=method))
    return pd.DataFrame(cov_rows).round(3), qmodels, qadj


def _plots(df: pd.DataFrame, preds: pd.DataFrame, artifacts: dict, paths: C.Paths) -> None:
    crops = list(artifacts)
    fig, axes = plt.subplots(1, len(crops), figsize=(3.6 * len(crops), 3.6))
    for ax, crop in zip(np.atleast_1d(axes), crops):
        s = preds[preds.crop == crop]
        ax.scatter(s.yield_t_ha, s.pred, s=12, alpha=0.7)
        lim = [min(s.yield_t_ha.min(), s.pred.min()), max(s.yield_t_ha.max(), s.pred.max())]
        ax.plot(lim, lim, "k--", lw=1)
        ax.set_title(f"{crop} (test)")
        ax.set_xlabel("actual t/ha")
        ax.set_ylabel("predicted")
    fig.tight_layout()
    fig.savefig(paths.plots / "yield_pred_vs_actual.png", dpi=150)
    plt.close(fig)

    for crop, art in artifacts.items():
        te = df[(df.crop == crop) & (df.year > C.VAL_END)]
        values, _ = tree_or_linear_shap(art, te[C.FEATURES])
        np.random.seed(C.SEED)  # shap's beeswarm jitter
        plt.figure()
        shap.summary_plot(values, te[C.FEATURES], show=False, max_display=10)
        plt.title(f"SHAP - {crop} ({art['model_name']})")
        plt.tight_layout()
        plt.savefig(paths.plots / f"shap_{crop}.png", dpi=150, bbox_inches="tight")
        plt.close("all")


def suitability_table(df: pd.DataFrame, artifacts: dict) -> pd.DataFrame:
    """Predicted median yield (test years) relative to the crop's training mean."""
    rows = []
    for crop, art in artifacts.items():
        d = df[df.crop == crop]
        te = d[d.year > C.VAL_END]
        _, md, _ = forecast_band(art, te)
        t = te[["district"]].assign(pred=md).groupby("district").pred.mean()
        mean_y = d[d.year <= C.VAL_END].yield_t_ha.mean()
        for dist, v in t.items():
            rows.append(dict(district=dist, crop=crop, pred_yield_t_ha=round(float(v), 3),
                             suitability_index=round(float(v / mean_y), 3)))
    suit = pd.DataFrame(rows)
    suit["rank_in_district"] = (
        suit.groupby("district").suitability_index.rank(ascending=False, method="min").astype(int))
    return suit


def run(paths: C.Paths | None = None, make_plots: bool = True) -> dict:
    paths = (paths or C.Paths.from_root()).ensure()
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        df, flags = build_table(paths)
        res, selected, preds, val_scores = train(df)
        cov, qmodels, qadj = calibrate(df, selected)

        artifacts = {}
        for crop in selected:
            d = df[df.crop == crop]
            trva = d[d.year <= C.VAL_END]
            best_model = make_models()[selected[crop]].fit(trva[C.FEATURES], trva.yield_t_ha)
            band = (dict(band_method="quantile_conformal", quantile_models=qmodels[crop]) if C.NOTEBOOK_MODE
                    else dict(band_method="relative_conformal"))
            artifacts[crop] = dict(
                crop=crop, features=list(C.FEATURES), model_name=selected[crop], model=best_model,
                conformal_q=qadj[crop], **band,
                train_years=[int(trva.year.min()), C.VAL_END],
                crop_train_mean=float(trva.yield_t_ha.mean()),
                synthetic=dict(flags),
                model_version=frame_hash(trva[C.FEATURES + ["yield_t_ha"]], selected[crop]),
                libraries=library_versions("scikit-learn", "xgboost", "lightgbm", "shap", "numpy"),
            )
            joblib.dump(artifacts[crop], paths.artifacts / f"yield_{crop}.joblib")
        # remove artifacts of crops that no longer have enough data
        for crop in set(C.MODEL_CROPS) - set(selected):
            (paths.artifacts / f"yield_{crop}.joblib").unlink(missing_ok=True)

        if make_plots:
            _plots(df, preds, artifacts, paths)
        suit = suitability_table(df, artifacts)
        write_csv(suit, paths.artifacts / "suitability_table.csv")

    metrics = dict(
        synthetic=flags,
        split=dict(train_end=C.TRAIN_END, val_end=C.VAL_END, test="> val_end"),
        r2_target=C.R2_TARGET, selected_models=selected, notebook_mode=C.NOTEBOOK_MODE,
        candidates=list(make_models()),
        validation_rmse={c: {k: round(v, 5) for k, v in s.items()} for c, s in val_scores.items()},
        results=res.round(4).to_dict(orient="records"),
        quantile_coverage=cov.to_dict(orient="records"),
        rows={c: dict(zip(("train", "validation", "test"), map(len, split(df[df.crop == c]))))
              for c in selected},
    )
    write_json(paths.artifacts / "metrics_yield.json", metrics)
    return metrics


def main() -> None:
    setup_logging()
    run()


if __name__ == "__main__":
    main()
