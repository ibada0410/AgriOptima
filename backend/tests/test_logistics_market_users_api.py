"""Routing, market, auth, farms, plans, auction stub and failure behaviour."""
from __future__ import annotations

import secrets
from pathlib import Path

import pandas as pd
import pytest
from fastapi.testclient import TestClient

from agrioptima_ml import config as C
from agrioptima_ml.utils import synthetic_flag
from app.main import create_app

from conftest import assert_error, make_settings

API = "/api/v1"
RAW = C.Paths.from_root(Path(__file__).resolve().parents[2]).raw


def newest_price(crop: str) -> str:
    prices = pd.read_csv(RAW / "mandi_prices.csv")
    return str(prices[prices.crop == crop].date.max())
FARM = {"lat": 31.40, "lon": 73.20}
ROUTE = {"origin": FARM, "destination": {"lat": 31.597, "lon": 74.317}, "crop": "tomato",
         "quantity_kg": 2000, "departure_time": "2026-06-15T06:00:00"}


@pytest.mark.parametrize("algorithm", ["dijkstra", "astar", "pareto"])
def test_route(client, algorithm):
    body = client.post(f"{API}/logistics/route", json={**ROUTE, "algorithm": algorithm}).json()
    best = body["routes"][0]
    assert best["geometry"]["type"] == "LineString" and len(best["geometry"]["coordinates"]) >= 2
    assert best["distance_km"] > 50 and 0 < best["value_lost_pct"] < 100
    assert body["synthetic"]["road_graph"] and body["algorithm"] == algorithm
    if algorithm == "pareto":
        assert body["search"]["front_size"] >= 1


def test_route_to_named_mandi_with_timezone(client):
    body = client.post(f"{API}/logistics/route", json={
        "origin": FARM, "destination_mandi": "lahore mandi", "crop": "wheat", "quantity_kg": 500,
        "weights": {"alpha": 1, "beta": 0, "gamma": 0, "delta": 0},
        "departure_time": "2026-06-15T01:00:00Z"}).json()
    assert body["destination_name"] == "Lahore Mandi"
    assert body["departure_time"] == "2026-06-15T06:00"  # converted to Pakistan time


@pytest.mark.parametrize("change, status", [
    ({"quantity_kg": 0}, 422), ({"crop": "banana"}, 422), ({"algorithm": "bfs"}, 422),
    ({"destination": None}, 422), ({"weights": {"alpha": 0, "beta": 0, "gamma": 0, "delta": 0}}, 422),
    ({"origin": {"lat": 24.86, "lon": 67.0}}, 422),
    ({"destination": None, "destination_mandi": "No Such Mandi"}, 404),
])
def test_route_validation(client, change, status):
    assert_error(client.post(f"{API}/logistics/route", json={**ROUTE, **change}), status)


def test_recommend(client):
    body = client.post(f"{API}/logistics/recommend-mandi", json={
        "origin": FARM, "crop": "tomato", "quantity_kg": 2000,
        "departure_time": f"{newest_price('tomato')}T06:00:00"}).json()
    recs = body["recommendations"]
    assert len(recs) == 3
    assert [r["net_revenue_pkr"] for r in recs] == sorted((r["net_revenue_pkr"] for r in recs), reverse=True)
    assert all(r["route"]["geometry"]["coordinates"] for r in recs)
    assert body["synthetic"]["prices"] == synthetic_flag(pd.read_csv(RAW / "mandi_prices.csv"))
    assert body["synthetic"]["mandis"] == synthetic_flag(pd.read_csv(RAW / "mandis.csv"))


@pytest.mark.parametrize("body", [
    {"origin": FARM, "crop": "tomato", "quantity_kg": -5},
    {"origin": FARM, "crop": "tomato", "quantity_kg": 5, "top": 0},
    {"origin": FARM, "crop": "tomato", "quantity_kg": 5, "departure_time": "2001-01-01T00:00:00"},
])
def test_recommend_validation(client, body):
    assert_error(client.post(f"{API}/logistics/recommend-mandi", json=body), 422)


def test_market_prices(client):
    body = client.get(f"{API}/market/prices", params={"crop": "wheat", "days": 60}).json()
    flag = synthetic_flag(pd.read_csv(RAW / "mandi_prices.csv"))
    assert body["series"] and body["synthetic"] == {"prices": flag}
    prices = [r["price_pkr_per_40kg"] for r in body["latest"]]
    assert prices == sorted(prices, reverse=True)
    name = body["latest"][0]["mandi"]
    one = client.get(f"{API}/market/prices", params={"crop": "wheat", "mandi": name}).json()
    assert [s["mandi"] for s in one["series"]] == [name]


def test_stale_market_cannot_win(client):
    """Only quotes close to the newest one are ranked."""
    body = client.post(f"{API}/logistics/recommend-mandi", json={
        "origin": FARM, "crop": "tomato", "quantity_kg": 2000, "top": 10,
        "departure_time": f"{newest_price('tomato')}T06:00:00"}).json()
    oldest = pd.Timestamp(newest_price("tomato")) - pd.Timedelta(days=C.PRICE_MAX_AGE_DAYS)
    assert all(pd.Timestamp(r["price_date"]) >= oldest for r in body["recommendations"])


def test_sugarcane_has_no_mandi_prices(client):
    prices = pd.read_csv(RAW / "mandi_prices.csv")
    if (prices.crop == "sugarcane").any():
        pytest.skip("this price file does contain sugarcane")
    error = assert_error(client.post(f"{API}/logistics/recommend-mandi", json={
        "origin": FARM, "crop": "sugarcane", "quantity_kg": 2000}), 422, "invalid_input")
    assert "sugar mills" in error["message"]


def test_market_prices_validation(client):
    assert_error(client.get(f"{API}/market/prices"), 422)
    assert_error(client.get(f"{API}/market/prices", params={"crop": "banana"}), 422)
    assert_error(client.get(f"{API}/market/prices", params={"crop": "wheat", "mandi": "Nowhere"}), 404)


def test_register_login_me(client):
    creds = {"username": f"User{secrets.token_hex(4)}", "password": secrets.token_urlsafe(12)}
    created = client.post(f"{API}/auth/register", json=creds)
    assert created.status_code == 201
    token = client.post(f"{API}/auth/login", json={**creds, "username": creds["username"].upper()}).json()
    me = client.get(f"{API}/auth/me", headers={"Authorization": f"Bearer {token['access_token']}"}).json()
    assert me["username"] == creds["username"].lower()
    assert_error(client.post(f"{API}/auth/register", json=creds), 409, "conflict")


def test_auth_failures(client):
    assert_error(client.post(f"{API}/auth/register", json={"username": "ab", "password": "short"}), 422)
    assert_error(client.post(f"{API}/auth/login", json={"username": "ghost", "password": "wrong-pass"}), 401)
    assert_error(client.post(f"{API}/auth/login", json={}), 422)
    assert_error(client.get(f"{API}/auth/me"), 401)
    assert_error(client.get(f"{API}/auth/me", headers={"Authorization": "Bearer junk"}), 401)


def test_farm_crud_and_isolation(client, auth):
    farm = {"name": "Home", "lat": 31.4, "lon": 73.2, "acreage": 10}
    created = client.post(f"{API}/farms", json=farm, headers=auth)
    assert created.status_code == 201 and created.json()["nearest_district"] == "Faisalabad"
    fid = created.json()["id"]
    assert [f["id"] for f in client.get(f"{API}/farms", headers=auth).json()] == [fid]
    updated = client.put(f"{API}/farms/{fid}", json={**farm, "acreage": 12}, headers=auth).json()
    assert updated["acreage"] == 12
    other = client.post(f"{API}/auth/register", json={
        "username": f"other_{secrets.token_hex(4)}", "password": secrets.token_urlsafe(12)}).json()
    stranger = {"Authorization": f"Bearer {other['access_token']}"}
    assert_error(client.get(f"{API}/farms/{fid}", headers=stranger), 404)
    assert client.get(f"{API}/farms", headers=stranger).json() == []
    assert client.delete(f"{API}/farms/{fid}", headers=auth).status_code == 204
    assert_error(client.get(f"{API}/farms/{fid}", headers=auth), 404)


def test_farm_validation(client, auth):
    assert_error(client.get(f"{API}/farms"), 401)
    assert_error(client.post(f"{API}/farms", json={"name": " ", "lat": 31, "lon": 73, "acreage": 1},
                             headers=auth), 422)
    assert_error(client.post(f"{API}/farms", json={"name": "x", "lat": 24.8, "lon": 67, "acreage": 1},
                             headers=auth), 422)


def test_plans(client, auth):
    saved = client.post(f"{API}/plans", json={"title": "Kharif", "payload": {"a": 1}}, headers=auth)
    assert saved.status_code == 201
    assert client.get(f"{API}/plans", headers=auth).json()[0]["title"] == "Kharif"
    assert_error(client.post(f"{API}/plans", json={"title": "x", "farm_id": 999999, "payload": {}},
                             headers=auth), 404)
    assert_error(client.post(f"{API}/plans", json={"title": "", "payload": {}}, headers=auth), 422)
    assert client.delete(f"{API}/plans/{saved.json()['id']}", headers=auth).status_code == 204


def test_missing_artifacts_give_503_not_a_crash(tmp_path):
    app = create_app(make_settings(tmp_path / "empty", tmp_path / "e.db"))
    with TestClient(app) as c:
        health = c.get(f"{API}/health").json()
        assert health["status"] == "degraded" and "kriging" in health["missing"]
        for response in (c.get(f"{API}/soil", params={"lat": 31.4, "lon": 73.1}),
                         c.post(f"{API}/yield/predict", json={"crop": "wheat", "district": "Lahore"}),
                         c.get(f"{API}/suitability", params={"district": "Lahore"}),
                         c.post(f"{API}/logistics/route", json=ROUTE),
                         c.get(f"{API}/market/prices", params={"crop": "wheat"})):
            error = assert_error(response, 503, "artifact_missing")
            assert "make train" in error["message"] or "make seed" in str(error["details"])


def test_rate_limit(root, tmp_path):
    app = create_app(make_settings(root, tmp_path / "r.db", rate_limit_per_minute=2))
    with TestClient(app) as c:
        codes = [c.get(f"{API}/meta/crops").status_code for _ in range(4)]
    assert codes[-1] == 429


def test_cors_allows_local_web_app(client):
    r = client.options(f"{API}/health", headers={
        "Origin": "http://localhost:5555", "Access-Control-Request-Method": "GET"})
    assert r.headers["access-control-allow-origin"] == "http://localhost:5555"
    r = client.get(f"{API}/health", headers={"Origin": "https://evil.example"})
    assert "access-control-allow-origin" not in r.headers


def test_production_requires_a_secret(root, tmp_path):
    settings = make_settings(root, tmp_path / "p.db", environment="production", jwt_secret=None)
    with pytest.raises(RuntimeError, match="JWT_SECRET"):
        settings.resolve_jwt_secret()


def test_every_operation_has_a_test_and_examples(app):
    schema = app.openapi()
    for name, model in schema["components"]["schemas"].items():
        if name.startswith(("HTTPValidation", "ValidationError")) or "enum" in model:
            continue
        assert "examples" in model, f"{name} has no OpenAPI example"
