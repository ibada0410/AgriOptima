"""Graph building, perishability, route planning and mandi recommendation."""
from __future__ import annotations

from datetime import datetime

import networkx as nx
import pandas as pd
import pytest

from agrioptima_ml import config as C
from agrioptima_ml.logistics import graph as G
from agrioptima_ml.logistics import mandis as M
from agrioptima_ml.logistics import routing as R
from agrioptima_ml.logistics.perishability import ambient_temperature, loss_after
from agrioptima_ml.utils import haversine_km

WHEN = datetime(2026, 6, 15, 6, 0)
FARM = (31.40, 73.20)


@pytest.fixture(scope="module")
def mandi_df():
    return M.mandi_frame()


@pytest.fixture(scope="module")
def net(mandi_df):
    return G.RoadNetwork(G.build_synthetic_graph(mandi_df))


@pytest.fixture(scope="module")
def prices(mandi_df):
    df = M.synth_prices(mandi_df)
    df["date"] = pd.to_datetime(df.date)
    return df


def test_synthetic_graph_is_connected_directed_and_flagged(net, mandi_df):
    assert net.synthetic and net.roughness_synthetic
    assert nx.is_strongly_connected(net.graph)
    kinds = nx.get_node_attributes(net.graph, "kind")
    assert sum(k == "district" for k in kinds.values()) == 14
    assert sum(k == "mandi" for k in kinds.values()) == len(mandi_df)
    assert 20 <= len(mandi_df) <= 30
    one_way = sum(1 for u, v in net.graph.edges() if not net.graph.has_edge(v, u))
    assert one_way >= 1
    assert (net.length_km >= net.straight_km - 1e-9).all()
    assert ((net.roughness >= 0) & (net.roughness <= 1)).all()


def test_synthetic_graph_is_deterministic(mandi_df):
    a, b = G.build_synthetic_graph(mandi_df), G.build_synthetic_graph(mandi_df)
    assert list(a.edges(data=True)) == list(b.edges(data=True))


def test_graph_round_trip(tmp_path, net):
    path = tmp_path / "g.graphml"
    G.save_graph(net.graph, path)
    again = G.load_network(path)
    assert (again.n_nodes, again.n_edges, again.synthetic) == (net.n_nodes, net.n_edges, True)


def test_perishability_orders_crops_and_temperature():
    assert loss_after("wheat", 10, 35) < loss_after("potato", 10, 35) < loss_after("tomato", 10, 35)
    assert loss_after("tomato", 5, 40) > loss_after("tomato", 5, 20)
    assert loss_after("tomato", 5, 25, roughness=1.0) > loss_after("tomato", 5, 25, roughness=0.0)
    assert loss_after("tomato", 0, 25) == 0
    assert 0 < loss_after("tomato", 1000, 45) <= 1


def test_ambient_temperature_follows_day_cycle():
    clim = pd.DataFrame([dict(district="Faisalabad", month=6, tmax=42.0, tmin=28.0)])
    noon = ambient_temperature(clim, 31.45, 73.13, datetime(2026, 6, 1, 15))
    night = ambient_temperature(clim, 31.45, 73.13, datetime(2026, 6, 1, 3))
    assert noon == pytest.approx(42.0) and night == pytest.approx(28.0)


@pytest.mark.parametrize("algorithm", ["dijkstra", "astar", "pareto"])
def test_plan_route(net, algorithm):
    dest = (31.597, 74.317)
    out = R.plan_route(net, FARM, dest, "tomato", 2000, R.Weights.preset("balanced"), 35.0, WHEN, algorithm)
    best = out["routes"][0]
    assert best["distance_km"] >= haversine_km(*FARM, *dest)
    assert best["geometry"]["coordinates"][0] == [FARM[1], FARM[0]]
    assert best["geometry"]["coordinates"][-1] == [dest[1], dest[0]]
    assert 0 < best["value_lost_pct"] < 100
    if algorithm == "pareto":
        tags = {t for r in out["routes"] for t in r["best_for"]}
        assert tags == {"fastest", "shortest", "gentlest", "freshest"}


def test_dijkstra_and_astar_routes_agree_and_presets_trade_off(net):
    args = (net, FARM, (30.19, 71.47), "tomato", 2000)
    a = R.plan_route(*args, R.Weights.preset("balanced"), 35.0, WHEN, "astar")["routes"][0]
    d = R.plan_route(*args, R.Weights.preset("balanced"), 35.0, WHEN, "dijkstra")["routes"][0]
    assert a["weighted_cost"] == pytest.approx(d["weighted_cost"])
    fast = R.plan_route(*args, R.Weights.preset("fastest"), 35.0, WHEN)["routes"][0]
    gentle = R.plan_route(*args, R.Weights.preset("gentlest"), 35.0, WHEN)["routes"][0]
    assert fast["duration_h"] <= gentle["duration_h"] + 1e-9
    assert gentle["rough_km"] <= fast["rough_km"] + 1e-9


def test_short_trip_uses_direct_road(net):
    out = R.plan_route(net, FARM, (31.405, 73.205), "tomato", 500, R.Weights(), 30.0, WHEN)
    assert out["search"].get("direct_road") is True
    assert out["routes"][0]["distance_km"] < 2


def test_invalid_inputs(net):
    with pytest.raises(R.RoutingError):
        R.Weights(0, 0, 0, 0)
    with pytest.raises(R.RoutingError):
        R.Weights(alpha=-1)
    with pytest.raises(R.RoutingError):
        R.plan_route(net, (24.8, 67.0), FARM, "tomato", 100, R.Weights(), 30, WHEN)  # Karachi
    with pytest.raises(R.RoutingError):
        R.plan_route(net, FARM, FARM, "banana", 100, R.Weights(), 30, WHEN)
    with pytest.raises(R.RoutingError):
        R.plan_route(net, FARM, FARM, "tomato", 100, R.Weights(), 30, WHEN, "bfs")


def test_transport_cost_scales_with_trucks_and_roughness():
    one = R.transport_cost(100, 0, C.TRANSPORT["truck_capacity_kg"])
    two = R.transport_cost(100, 0, C.TRANSPORT["truck_capacity_kg"] + 1)
    assert two > 1.8 * one * 0.9
    assert R.transport_cost(100, 50, 1000) > R.transport_cost(100, 0, 1000)


def test_recommendation_is_ranked_by_net_revenue(net, mandi_df, prices):
    out = R.recommend_mandis(net, mandi_df, prices, FARM, "tomato", 2000, WHEN, R.Weights(), 35.0, top=3)
    recs = out["recommendations"]
    assert len(recs) == 3
    nets = [r["net_revenue_pkr"] for r in recs]
    assert nets == sorted(nets, reverse=True)
    for r in recs:
        expected = r["gross_value_pkr"] - r["spoilage_loss_pkr"] - r["transport_cost_pkr"]
        assert r["net_revenue_pkr"] == pytest.approx(expected, abs=2)
        assert "tomato" in mandi_df.set_index("name").loc[r["mandi"], "crops_accepted"]
        assert r["price_date"] <= WHEN.date().isoformat()
    # one shared search must give the same cost as a dedicated route query
    top = recs[0]
    single = R.plan_route(net, FARM, (top["lat"], top["lon"]), "tomato", 2000, R.Weights(), 35.0, WHEN)
    assert single["routes"][0]["weighted_cost"] == pytest.approx(top["route"]["weighted_cost"])


def test_recommendation_without_prices_fails(net, mandi_df, prices):
    with pytest.raises(R.RoutingError):
        R.recommend_mandis(net, mandi_df, prices, FARM, "tomato", 100, datetime(2001, 1, 1),
                           R.Weights(), 30.0)


def test_existing_market_files_are_not_overwritten(tmp_path):
    paths = C.Paths.from_root(tmp_path).ensure()
    M.run(paths)
    custom = pd.read_csv(paths.raw / "mandis.csv").head(3)
    custom.to_csv(paths.raw / "mandis.csv", index=False)
    assert M.run(paths)["mandis"] == 3
