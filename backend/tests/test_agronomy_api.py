"""Health, lookup, soil, yield, suitability and allocation endpoints."""
from __future__ import annotations

from pathlib import Path

import pandas as pd
import pytest
from sqlalchemy import select

from agrioptima_ml import config as C
from agrioptima_ml.utils import synthetic_flag
from app.models import PredictionLog

from conftest import assert_error

API = "/api/v1"
RAW = C.Paths.from_root(Path(__file__).resolve().parents[2]).raw
# which inputs of the committed data are synthetic; the API must report exactly this
DATA_FLAGS = {key: synthetic_flag(pd.read_csv(RAW / name)) for key, name in (
    ("weather", "weather_daily.csv.gz"), ("yields", "yields.csv"), ("soil", "soil_points.csv"),
    ("prices", "mandi_prices.csv"))}
MODEL_FLAGS = {key: DATA_FLAGS[key] for key in ("weather", "yields", "soil")}


def latest_year(district: str, crop: str) -> int:
    y = pd.read_csv(RAW / "yields.csv")
    return int(y[(y.district == district) & (y.crop == crop)].year.max())


def test_health(client):
    body = client.get(f"{API}/health").json()
    assert body["status"] == "ok" and body["database"] and body["missing"] == []
    for key, expected in DATA_FLAGS.items():
        assert body["synthetic"][key] == expected, key
    names = {m["name"] for m in body["models"]}
    assert {"kriging", "yield:wheat", "road_graph"} <= names


def test_health_method_not_allowed(client):
    assert_error(client.post(f"{API}/health"), 405, "method_not_allowed")


def test_meta_endpoints(client):
    assert len(client.get(f"{API}/meta/districts").json()) == 14
    crops = {c["crop"]: c for c in client.get(f"{API}/meta/crops").json()}
    assert set(crops) == set(C.ALL_CROPS) and crops["tomato"]["perishable"] and crops["wheat"]["has_yield_model"]
    mandis = client.get(f"{API}/meta/mandis").json()
    assert len(mandis) >= 20 and any(m["coords_approximate"] for m in mandis)
    assert {p["name"] for p in client.get(f"{API}/meta/presets").json()} == set(C.WEIGHT_PRESETS)


@pytest.mark.parametrize("path", ["/meta/nothing", "/meta/districts/extra"])
def test_unknown_route_uses_error_envelope(client, path):
    assert_error(client.get(API + path), 404, "not_found")


# ---------- soil ----------


def test_soil_point(client):
    body = client.get(f"{API}/soil", params={"lat": 31.42, "lon": 73.08}).json()
    assert body["nearest_district"] == "Faisalabad" and body["synthetic"] == {"soil": True}
    for key in C.SOIL_TARGETS:
        assert body["values"][key]["std"] >= 0 and body["values"][key]["category"]


def test_soil_warns_outside_sampled_area(client):
    body = client.get(f"{API}/soil", params={"lat": 27.9, "lon": 70.0}).json()
    assert body["outside_sampled_area"] and body["warnings"]


@pytest.mark.parametrize("params", [{"lat": 31.4}, {"lat": 200, "lon": 73}, {"lat": 24.86, "lon": 67.0}])
def test_soil_validation(client, params):
    assert_error(client.get(f"{API}/soil", params=params), 422)


def test_soil_grid_with_and_without_crop(client):
    plain = client.get(f"{API}/soil/grid", params={"res": 6}).json()
    assert len(plain["cells"]) == 36 and plain["cells"][0]["pred_yield_t_ha"] is None
    wheat = client.get(f"{API}/soil/grid", params={"res": 6, "crop": "wheat"}).json()
    assert all(c["pred_yield_t_ha"] > 0 and c["suitability_index"] > 0 for c in wheat["cells"])
    assert wheat["synthetic"]["yields"] == DATA_FLAGS["yields"]
    assert wheat["synthetic"]["soil"] == DATA_FLAGS["soil"]


@pytest.mark.parametrize("params", [{"res": 500}, {"crop": "banana"}])
def test_soil_grid_validation(client, params):
    assert_error(client.get(f"{API}/soil/grid", params=params), 422, "validation_error")


# ---------- yield ----------


def test_yield_by_district(client, app):
    body = client.post(f"{API}/yield/predict", json={"crop": "wheat", "district": "faisalabad"}).json()
    assert body["district"] == "Faisalabad" and body["year"] == latest_year("Faisalabad", "wheat") + 1
    assert 0 <= body["low"] <= body["median"] <= body["high"]
    # a history forecast ("same as last year") has one reason; a fitted model lists five
    assert len(body["drivers"]) == (1 if body["point_model"] in C.HISTORY_CANDIDATES else 5)
    assert body["feature_source"]["climate"].startswith("latest observed")
    assert body["synthetic"] == MODEL_FLAGS
    assert body["maund_per_acre"]["median"] == pytest.approx(C.t_ha_to_maund_acre(body["median"]), abs=0.01)
    with app.state.session_factory() as db:
        log = db.scalars(select(PredictionLog).where(PredictionLog.endpoint == "yield/predict")).first()
        assert log.model_version == body["model_version"] and log.inputs["crop"] == "wheat"


def test_yield_by_point_year_and_overrides(client):
    base = {"crop": "sugarcane", "lat": 31.42, "lon": 73.08, "year": 2020}
    observed = client.post(f"{API}/yield/predict", json=base).json()
    assert "observed 2020" in observed["feature_source"]["climate"]
    assert "point" in observed["feature_source"]["soil"] and "2019" in observed["feature_source"]["lags"]
    hot = client.post(f"{API}/yield/predict", json={**base, "weather_overrides": {"tmean": 35.0}}).json()
    assert hot["features"]["tmean"] == 35.0 and "your values" in hot["feature_source"]["climate"]
    clim = client.post(f"{API}/yield/predict",
                       json={"crop": "rice", "district": "Okara", "year": 2035,
                             "climate_source": "climatology"}).json()
    assert clim["feature_source"]["climate"].startswith("average of")
    assert any("stands in for 2034" in w for w in clim["warnings"])


@pytest.mark.parametrize("body", [
    {"crop": "banana", "district": "Lahore"},
    {"crop": "wheat"},
    {"crop": "wheat", "district": "Karachi"},
    {"crop": "wheat", "district": "Lahore", "weather_overrides": {"nope": 1}},
    {"crop": "wheat", "lat": 31.0},
    {"crop": "wheat", "district": "Lahore", "year": 1980},
])
def test_yield_validation(client, body):
    assert_error(client.post(f"{API}/yield/predict", json=body), 422)


def test_suitability_matches_pipeline_table(client, root):
    body = client.get(f"{API}/suitability", params={"district": "Multan"}).json()
    table = pd.read_csv(root / "ml" / "artifacts" / "suitability_table.csv")
    expected = table[table.district == "Multan"].set_index("crop").suitability_index
    assert [c["rank"] for c in body["crops"]] == list(range(1, 6))
    for row in body["crops"]:
        assert row["suitability_index"] == pytest.approx(expected[row["crop"]], abs=0.0015)


def test_suitability_by_point(client):
    body = client.get(f"{API}/suitability", params={"lat": 30.2, "lon": 71.5}).json()
    assert body["district"] == "Multan" and len(body["crops"]) == 5


@pytest.mark.parametrize("params", [{}, {"lat": 31}, {"district": "Atlantis"}])
def test_suitability_validation(client, params):
    assert_error(client.get(f"{API}/suitability", params=params), 422)


# ---------- language and honesty ----------

URDU = {"Accept-Language": "ur"}
PLAN = {"district": "Faisalabad", "season": "kharif", "total_acres": 12, "capital_pkr": 900000,
        "water_m3": 40000, "risk_aversion": 0.3, "max_crop_share": 0.6}


def has_urdu(text: str) -> bool:
    return any("\u0600" <= ch <= "\u06ff" for ch in text)


def test_soil_answers_in_urdu_and_english(client):
    params = {"lat": 31.42, "lon": 73.08}
    urdu = client.get(f"{API}/soil", params=params, headers=URDU)
    assert urdu.headers["content-language"] == "ur"
    assert all(has_urdu(v["interpretation"]) for v in urdu.json()["values"].values())
    english = client.get(f"{API}/soil", params=params)
    assert english.headers["content-language"] == "en"
    assert not any(has_urdu(v["interpretation"]) for v in english.json()["values"].values())


def test_forecast_plan_and_errors_in_urdu(client):
    forecast = client.post(f"{API}/yield/predict", headers=URDU,
                           json={"crop": "wheat", "district": "Faisalabad"}).json()
    assert all(has_urdu(t) for t in [*forecast["feature_source"].values(), *forecast["warnings"],
                                     forecast["interval"], forecast["drivers"][0]["text"]])
    plan = client.post(f"{API}/allocation/optimize", headers=URDU, json=PLAN).json()
    assert plan["assumptions"] and all(has_urdu(t) for t in [*plan["assumptions"], *plan["notes"]])
    infeasible = client.post(f"{API}/allocation/optimize", headers=URDU,
                             json={**PLAN, "capital_pkr": 1000, "min_acres": {"rice": 4}}).json()
    assert has_urdu(infeasible["message"])
    for response in (client.get(f"{API}/soil", params={"lat": 24.86, "lon": 67.0}, headers=URDU),
                     client.get(f"{API}/nothing", headers=URDU),
                     client.post(f"{API}/yield/predict", json={"crop": "banana"}, headers=URDU),
                     client.get(f"{API}/farms", headers=URDU)):
        assert has_urdu(response.json()["error"]["message"]), response.text


def test_weak_forecasts_are_declared(client, app):
    """A crop whose saved test error is worse than 'same as last year' must carry the warning."""
    metrics = app.state.registry.require("yield_metrics")
    for crop in C.MODEL_CROPS:
        scores = {r["model"]: r["rmse"] for r in metrics["results"] if r["crop"] == crop}
        weaker = scores[metrics["selected_models"][crop]] > scores["persistence_lag1"]
        body = client.post(f"{API}/yield/predict", json={"crop": crop, "district": "Faisalabad"}).json()
        assert any("last year's yield" in w for w in body["warnings"]) == weaker, crop


# ---------- allocation ----------

def test_allocation_respects_limits(client):
    body = client.post(f"{API}/allocation/optimize", json=PLAN).json()
    assert body["status"] == "optimal" and body["synthetic"]["prices"] == DATA_FLAGS["prices"]
    totals = body["totals"]
    assert totals["acres_used"] <= 12 and totals["capital_used_pkr"] <= 900000
    assert totals["water_used_m3"] <= 40000
    assert all(r["acres"] <= 0.6 * 12 + 1e-6 for r in body["allocation"])
    assert totals["profit_low_pkr"] <= totals["profit_median_pkr"] <= totals["profit_high_pkr"]
    assert any(c["binding"] for c in body["constraints"])


def test_allocation_rabi_with_vegetables_uses_district_records(client):
    body = client.post(f"{API}/allocation/optimize",
                       json={**PLAN, "season": "rabi", "include_vegetables": True}).json()
    assert {r["crop"] for r in body["allocation"]} == {"wheat", "potato", "tomato"}
    assert "assumed_yields" not in body["synthetic"]
    assert {r["yield_source"] for r in body["allocation"] if r["crop"] != "wheat"} <= {
        "district records", "Punjab records"}
    assert any("district records" in a for a in body["assumptions"])


def test_allocation_infeasible_is_explained(client):
    body = client.post(f"{API}/allocation/optimize",
                       json={**PLAN, "capital_pkr": 1000, "min_acres": {"rice": 4}}).json()
    assert body["status"] == "infeasible" and "capital" in body["message"]


@pytest.mark.parametrize("change", [
    {"total_acres": -1}, {"season": "summer"}, {"risk_aversion": 3}, {"min_acres": {"banana": 1}},
    {"min_acres": {"wheat": 2}},  # wheat is not a kharif crop
])
def test_allocation_validation(client, change):
    assert_error(client.post(f"{API}/allocation/optimize", json={**PLAN, **change}), 422)
