"""Write ml/artifacts/model_card.md from the metrics files."""
from __future__ import annotations

from . import config as C
from .utils import library_versions, read_json


def md_table(headers: list[str], rows: list[list]) -> str:
    def fmt(v):
        if not isinstance(v, float):
            return str(v)
        return f"{v:,.0f}" if abs(v) >= 1000 else f"{v:.4g}"

    lines = ["| " + " | ".join(headers) + " |", "|" + "|".join("---" for _ in headers) + "|"]
    lines += ["| " + " | ".join(fmt(v) for v in r) + " |" for r in rows]
    return "\n".join(lines)


def yield_summary_rows(metrics: dict) -> list[list]:
    res = metrics["results"]
    rows = []
    for crop, name in metrics["selected_models"].items():
        sel = next(r for r in res if r["crop"] == crop and r["model"] == name)
        base = {r["model"]: r["r2"] for r in res if r["crop"] == crop}
        rows.append([crop, name, sel["r2"], sel["rmse"], sel["mae"], sel["mape"], base["persistence_lag1"],
                     base["crop_linear_trend"], base["crop_mean"],
                     "yes" if sel["r2"] >= metrics["r2_target"] else "no"])
    return rows


YIELD_HEADERS = ["crop", "selected model", "test R²", "RMSE", "MAE", "MAPE %", "R² persistence",
                 "R² trend", "R² mean", f"meets R² ≥ {C.R2_TARGET}"]


def kriging_rows(metrics: dict) -> list[list]:
    methods = sorted({r["method"] for r in metrics["results"]})
    lookup = {(r["target"], r["method"]): r for r in metrics["results"]}
    return [[m] + [f"{lookup[t, m]['rmse']:.4g} / {lookup[t, m]['r2']:.3f}" for t in C.SOIL_TARGETS]
            for m in methods]


def synthetic_warning(flags: dict) -> str:
    real = [k for k, v in flags.items() if not v]
    synth = [k for k, v in flags.items() if v]
    if not synth:
        return "All training inputs are flagged as real data."
    if flags.get("yields", True) or flags.get("weather", True):
        meaning = ("The metrics below only show that the pipeline works. They say nothing about real-world "
                   "accuracy.")
    else:
        meaning = ("Yields and weather are real, so the metrics measure real seasons, but any feature built from "
                   "a synthetic input carries no real information.")
    text = f"> **SYNTHETIC DATA WARNING.** These inputs are synthetic: **{', '.join(synth)}**. {meaning}"
    if real:
        text += f" Inputs flagged real: {', '.join(real)}."
    return text


def write(paths: C.Paths) -> None:
    ym = read_json(paths.artifacts / "metrics_yield.json")
    km = read_json(paths.artifacts / "metrics_kriging.json")
    libs = library_versions("numpy", "pandas", "scikit-learn", "xgboost", "lightgbm", "shap", "pykrige")
    cov = [[r["crop"], r["coverage_raw"], r["coverage_calibrated"], r["band_width_calibrated"], r["conformal_q"]]
           for r in ym["quantile_coverage"]]
    text = f"""# AgriOptima model card

{synthetic_warning(ym["synthetic"])}

## Intended use
Decision support for farmers in 14 Punjab districts: soil interpolation, season yield ranges
for wheat, rice, cotton, maize and sugarcane, and inputs to the crop allocation optimiser.
Not for credit, insurance or policy decisions.

## Yield models (`yield_<crop>.joblib`)
* Features: {len(C.SEASON_FEATS)} season climate, {len(C.SOIL_FEATS)} soil, {len(C.LAG_FEATS)} yield lags.
* Split by year: train ≤ {C.TRAIN_END}, validation {C.TRAIN_END + 1}–{C.VAL_END}, test > {C.VAL_END}.
* Model chosen on validation RMSE only, refit on train+validation, test evaluated once.
* Seed {C.SEED}; single-threaded deterministic training.

{md_table(YIELD_HEADERS, yield_summary_rows(ym))}

Yield units are t/ha. Beating the baselines matters more than the R² value itself.

## Low / median / high bands
LightGBM quantile models (10/50/90 %) fitted on training years, widened by a conformal
adjustment from the validation years. Target coverage {C.TARGET_COVERAGE:.0%}.

{md_table(["crop", "coverage raw", "coverage calibrated", "mean band width (t/ha)", "conformal q"], cov)}

Coverage is measured on a small test set (14 districts × a few years), so it is noisy.
Calibration assumes future years behave like the validation years; a yield trend breaks that.

## Soil interpolation (`kriging_models.joblib`)
{km["n_points"]} sample points, leave-one-out CV. Chosen variograms: {km["best_variogram"]}.
Cells show RMSE / R².

{md_table(["method"] + C.SOIL_TARGETS, kriging_rows(km))}

## Limitations
* District-level yields: within-district differences come only from kriged soil.
* Tree models cannot extrapolate trends beyond the training range.
* SHAP values describe the model, not agronomic cause and effect.

## Library versions
{md_table(["library", "version"], [[k, v] for k, v in libs.items()])}
"""
    (paths.artifacts / "model_card.md").write_text(text, encoding="utf-8")
