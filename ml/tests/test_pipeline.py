"""Data preparation, kriging and yield-model behaviour (including synthetic flags)."""
from __future__ import annotations

import shutil

import joblib
import numpy as np
import pandas as pd
import pytest

from agrioptima_ml import config as C
from agrioptima_ml import data_prep as D
from agrioptima_ml import kriging as K
from agrioptima_ml import yield_model as Y
from agrioptima_ml.explain import top_drivers, tree_or_linear_shap
from agrioptima_ml.utils import parse_flag, read_json, synthetic_flag


def shrink_soil(paths: C.Paths, n: int = 18) -> None:
    pts = pd.read_csv(paths.raw / "soil_points.csv").head(n)
    pts.to_csv(paths.raw / "soil_points.csv", index=False)


def run_all(paths: C.Paths) -> dict:
    D.run(paths)
    K.run(paths, make_plots=False)
    return Y.run(paths, make_plots=False)


def test_flag_parsing():
    assert parse_flag("False") is False and parse_flag("true") is True and parse_flag(0) is False
    assert parse_flag(None) is True and parse_flag("maybe") is True and parse_flag(np.nan) is True
    assert synthetic_flag(pd.DataFrame({"is_synthetic": ["False", "False"]})) is False
    assert synthetic_flag(pd.DataFrame({"is_synthetic": [False, True]})) is True
    assert synthetic_flag(pd.DataFrame({"x": [1]})) is False


def test_cached_weather_keeps_synthetic_flag(tmp_path, monkeypatch):
    """Regression test for the notebook bug: the flag must survive the CSV cache."""
    paths = C.Paths.from_root(tmp_path).ensure()
    cache = paths.raw / "weather_cache"
    cache.mkdir()
    rng = np.random.default_rng(0)
    for district, (lat, lon) in C.DISTRICT_CENTROIDS.items():
        frame = D.synth_weather(lat, lon, 2002, 2003, rng).assign(is_synthetic=True)
        frame.to_csv(cache / f"weather_{district.replace(' ', '_')}.csv")
    monkeypatch.setattr(D, "fetch_nasa", lambda *a: pytest.fail("cache should be used"))
    weather, synthetic = D.get_weather(paths, 2003)
    assert synthetic is True and len(weather) == 14


def test_nasa_failure_falls_back_to_flagged_synthetic(tmp_path, monkeypatch):
    def boom(*_):
        raise ConnectionError("offline")

    monkeypatch.setattr(D, "fetch_nasa", boom)
    paths = C.Paths.from_root(tmp_path).ensure()
    _, synthetic = D.get_weather(paths, 2004)
    assert synthetic is True
    with pytest.raises(RuntimeError):
        D.get_weather(paths, 2004, allow_synthetic=False)


def test_season_features_match_committed_file(tmp_path, repo_paths):
    """The committed processed files are what the committed raw files produce."""
    paths = C.Paths.from_root(tmp_path).ensure()
    for name in ("weather_daily.csv.gz", "yields.csv"):
        shutil.copy(repo_paths.raw / name, paths.raw / name)
    D.run(paths)
    new = pd.read_csv(paths.processed / "season_features.csv")
    old = pd.read_csv(repo_paths.processed / "season_features.csv")
    pd.testing.assert_frame_equal(new, old, check_exact=False, atol=1e-9)
    summary = read_json(paths.processed / "data_summary.json")
    for key, name in (("weather_is_synthetic", "weather_daily.csv.gz"), ("yields_are_synthetic", "yields.csv")):
        assert summary[key] == synthetic_flag(pd.read_csv(repo_paths.raw / name))


def test_synthetic_inputs_stay_flagged(sandbox):
    D.run(sandbox)
    summary = read_json(sandbox.processed / "data_summary.json")
    assert summary["weather_is_synthetic"] and summary["yields_are_synthetic"]
    assert synthetic_flag(pd.read_csv(sandbox.processed / "weather_daily.csv.gz"))


def test_wheat_season_starts_previous_year():
    start, end = D.season_window(2010, "wheat")
    assert (start.year, start.month, end.year, end.month, end.day) == (2009, 11, 2010, 4, 30)


def test_duplicate_yield_rows_rejected(tmp_path):
    path = tmp_path / "yields.csv"
    pd.DataFrame([("Lahore", 2010, "wheat", 3.0)] * 2,
                 columns=["district", "year", "crop", "yield_t_ha"]).to_csv(path, index=False)
    with pytest.raises(ValueError, match="duplicate"):
        D.load_yields(path)


def test_lags_follow_calendar_years_not_row_order():
    df = pd.DataFrame(dict(crop="wheat", district="Lahore", year=[2010, 2011, 2012, 2015, 2016],
                           yield_t_ha=[1.0, 2.0, 3.0, 6.0, 7.0]))
    out = Y.add_lags(df).set_index("year")
    assert out.loc[2012, "lag1"] == 2.0 and out.loc[2012, "lag3_mean"] == 1.5
    assert np.isnan(out.loc[2015, "lag1"])  # 2014 is missing, so no "last year"
    assert out.loc[2016, "lag1"] == 6.0 and np.isnan(out.loc[2016, "lag3_mean"])


def test_conformal_band_is_ordered_and_widens():
    class Const:
        def __init__(self, v):
            self.v = v

        def predict(self, X):
            return np.full(len(X), self.v, dtype=float)

    qm = dict(low=Const(3.0), median=Const(2.0), high=Const(1.0))  # crossed on purpose
    lo, md, hi = Y.predict_band(qm, np.zeros((2, 1)), q=0.5)
    assert (lo[0], md[0], hi[0]) == (0.5, 2.0, 3.5)


def test_real_data_drop_in_clears_flags_without_code_changes(sandbox):
    """Files with the same columns and no synthetic flag flow through as real data."""
    for name in ("weather_daily.csv.gz", "yields.csv", "soil_points.csv"):
        frame = pd.read_csv(sandbox.raw / name).drop(columns="is_synthetic")
        frame.to_csv(sandbox.raw / name, index=False)
    shrink_soil(sandbox)
    metrics = run_all(sandbox)
    assert metrics["synthetic"] == dict(weather=False, yields=False, soil=False)
    art = joblib.load(sandbox.artifacts / "yield_wheat.joblib")
    assert art["synthetic"] == dict(weather=False, yields=False, soil=False)


def test_training_is_deterministic_and_artifacts_explainable(sandbox):
    shrink_soil(sandbox)
    first = run_all(sandbox)
    second = Y.run(sandbox, make_plots=False)
    assert first["results"] == second["results"]
    assert first["quantile_coverage"] == second["quantile_coverage"]
    assert first["synthetic"] == dict(weather=True, yields=True, soil=True)
    df, _ = Y.build_table(sandbox)
    for crop in C.MODEL_CROPS:
        art = joblib.load(sandbox.artifacts / f"yield_{crop}.joblib")
        row = df[df.crop == crop].tail(1)
        values, base = tree_or_linear_shap(art, row[C.FEATURES])
        assert base + values.sum() == pytest.approx(float(art["model"].predict(row[C.FEATURES])[0]), rel=1e-4)
        drivers = top_drivers(art, row)
        expected = 1 if art["model_name"] in C.HISTORY_CANDIDATES else 5
        assert len(drivers) == expected and all("yield by" in d["text"] for d in drivers)


def test_kriging_bundle_predicts_and_flags_outside_area(sandbox):
    shrink_soil(sandbox)
    K.run(sandbox, make_plots=False)
    bundle = joblib.load(sandbox.artifacts / "kriging_models.joblib")
    value = K.interpolate(bundle, 31.4, 73.1)
    assert set(value) == set(C.SOIL_TARGETS) and all(v["std"] >= 0 for v in value.values())
    assert K.sampled_area_check(bundle, 24.8, 67.0)["outside_sampled_area"] is True
    sample = bundle["sample_points"][0]
    assert K.sampled_area_check(bundle, *sample)["nearest_sample_km"] < 1e-6


def test_explicit_shap_matches_for_committed_artifacts(repo_paths):
    paths = repo_paths
    if not (paths.artifacts / "yield_wheat.joblib").exists():
        pytest.skip("run `make train` first")
    df, _ = Y.build_table(paths)
    for crop in C.MODEL_CROPS:
        art = joblib.load(paths.artifacts / f"yield_{crop}.joblib")
        X = df[df.crop == crop].tail(5)[C.FEATURES]
        values, base = tree_or_linear_shap(art, X)
        np.testing.assert_allclose(base + values.sum(axis=1), art["model"].predict(X), rtol=1e-4)


def test_history_candidate_is_explained_exactly_and_band_is_relative():
    X = pd.DataFrame({f: [1.0, 2.0, 3.0] for f in C.FEATURES}).assign(lag3_mean=[2.0, 4.0, 6.0])
    model = Y.HistoryModel("lag3_mean").fit(X)
    art = dict(model=model, model_name="history_3yr_mean", features=list(C.FEATURES),
               band_method="relative_conformal", conformal_q=0.1)
    values, base = tree_or_linear_shap(art, X)
    np.testing.assert_allclose(base + values.sum(axis=1), [2.0, 4.0, 6.0])
    assert np.count_nonzero(values[:, C.FEATURES.index("lag3_mean")]) == 2  # the middle row equals the base
    lo, md, hi = Y.forecast_band(art, X)
    np.testing.assert_allclose(lo, [1.8, 3.6, 5.4])
    np.testing.assert_allclose(hi, [2.2, 4.4, 6.6])
    # conformal level: about 80 % of the validation errors fit inside the band
    q = Y.relative_q(np.ones(10), 1 + np.linspace(-0.2, 0.2, 10))
    assert 0.15 <= q <= 0.2
