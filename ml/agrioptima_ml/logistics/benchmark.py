"""Benchmark our Dijkstra / A* / Pareto against NetworkX (correctness, time, nodes expanded).

CLI:  python -m agrioptima_ml.logistics.benchmark
"""
from __future__ import annotations

import platform
import time

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import networkx as nx  # noqa: E402
import numpy as np  # noqa: E402
from scipy.spatial import cKDTree  # noqa: E402

from .. import config as C  # noqa: E402
from ..utils import log, setup_logging, write_json  # noqa: E402
from . import routing as R  # noqa: E402
from . import search as S  # noqa: E402
from .graph import GRAPH_FILE, RoadNetwork, load_network  # noqa: E402

BENCH_CROP, BENCH_TEMP = "tomato", 30.0
PRESETS = ["balanced", "fastest", "cheapest", "gentlest", "freshest"]


def random_network(n: int, seed: int = C.SEED, k: int = 4) -> RoadNetwork:
    """Random geometric road graph (k nearest neighbours) used for scaling tests."""
    rng = np.random.default_rng(seed)
    lat = rng.uniform(*C.BBOX["lat"], n)
    lon = rng.uniform(*C.BBOX["lon"], n)
    xy = np.c_[lat, lon * np.cos(np.radians(lat.mean()))]
    _, nbr = cKDTree(xy).query(xy, k=k + 1)
    G = nx.MultiDiGraph(synthetic=True, roughness_synthetic=True, source="random")
    for i in range(n):
        G.add_node(str(i), lat=float(lat[i]), lon=float(lon[i]))
    classes = list(C.ROAD_SPEED_KMH)
    seen = set()
    for i in range(n):
        for j in nbr[i][1:]:
            pair = (min(i, int(j)), max(i, int(j)))
            if pair in seen:
                continue
            seen.add(pair)
            cls = classes[int(rng.integers(len(classes)))]
            straight = float(R.haversine_km(lat[i], lon[i], lat[j], lon[j]))
            attrs = dict(length_km=straight * float(rng.uniform(1.2, 1.4)),
                         speed_kmh=C.ROAD_SPEED_KMH[cls],
                         roughness=float(rng.uniform(*C.ROAD_ROUGHNESS_RANGE[cls])))
            G.add_edge(str(pair[0]), str(pair[1]), **attrs)
            G.add_edge(str(pair[1]), str(pair[0]), **attrs)
    main = max(nx.strongly_connected_components(G), key=len)
    return RoadNetwork(G.subgraph(sorted(main, key=int)).copy())


def to_digraph(net: RoadNetwork, cost: list[float]) -> nx.DiGraph:
    """NetworkX reference graph: cheapest parallel edge per (u, v)."""
    H = nx.DiGraph()
    H.add_nodes_from(range(net.n_nodes))
    for u in range(net.n_nodes):
        for v, e in net.adj[u]:
            if not H.has_edge(u, v) or cost[e] < H[u][v]["w"]:
                H.add_edge(u, v, w=cost[e])
    return H


def _pairs(net: RoadNetwork, n: int, seed: int) -> list[tuple[int, int]]:
    rng = np.random.default_rng(seed)
    out = []
    while len(out) < n:
        a, b = (int(x) for x in rng.integers(net.n_nodes, size=2))
        if a != b:
            out.append((a, b))
    return out


def compare(net: RoadNetwork, preset: str, n_queries: int, seed: int = C.SEED) -> dict:
    weights = R.Weights.preset(preset)
    decay = R.edge_decay_pct(net, BENCH_CROP, BENCH_TEMP)
    cost_arr = weights.cost(net.length_km, net.time_h, net.rough_km, decay)
    cost = cost_arr.tolist()
    H = to_digraph(net, cost)
    times = {"dijkstra": [], "astar": [], "networkx": []}
    expanded = {"dijkstra": [], "astar": []}
    max_diff = 0.0
    for s, t in _pairs(net, n_queries, seed):
        t0 = time.perf_counter()
        d = S.dijkstra(net.adj, cost, s, t)
        t1 = time.perf_counter()
        h = R.heuristic(net, cost_arr, t)  # heuristic construction is part of A*'s cost
        a = S.astar(net.adj, cost, s, t, h)
        t2 = time.perf_counter()
        ref = nx.dijkstra_path_length(H, s, t, weight="w")
        t3 = time.perf_counter()
        times["dijkstra"].append(t1 - t0)
        times["astar"].append(t2 - t1)
        times["networkx"].append(t3 - t2)
        expanded["dijkstra"].append(d.expanded)
        expanded["astar"].append(a.expanded)
        scale = max(1.0, abs(ref))
        max_diff = max(max_diff, abs(d.cost - ref) / scale, abs(a.cost - ref) / scale)
    return dict(
        preset=preset, queries=n_queries,
        all_costs_match_networkx=bool(max_diff < 1e-9), max_relative_cost_difference=float(max_diff),
        mean_runtime_ms={k: round(1000 * float(np.mean(v)), 4) for k, v in times.items()},
        median_runtime_ms={k: round(1000 * float(np.median(v)), 4) for k, v in times.items()},
        mean_nodes_expanded={k: round(float(np.mean(v)), 1) for k, v in expanded.items()},
    )


def pareto_stats(net: RoadNetwork, n_queries: int = 20, seed: int = C.SEED + 1) -> dict:
    decay = R.edge_decay_pct(net, BENCH_CROP, BENCH_TEMP)
    crit = [net.time_h.tolist(), net.length_km.tolist(), net.rough_km.tolist(), decay.tolist()]
    times, sizes, truncated, expanded, extreme_ok = [], [], 0, [], True
    for s, t in _pairs(net, n_queries, seed):
        t0 = time.perf_counter()
        res = S.pareto_search(net.adj, net.radj, crit, s, t,
                              max_labels_per_node=C.PARETO_LIMITS["max_labels_per_node"],
                              max_total_labels=C.PARETO_LIMITS["max_total_labels"])
        times.append(time.perf_counter() - t0)
        sizes.append(len(res.paths))
        expanded.append(res.expanded)
        truncated += res.truncated
        for i, c in enumerate(crit):  # the front must contain each single-criterion optimum
            best = S.dijkstra(net.adj, c, s, t).cost
            extreme_ok &= min(p.cost[i] for p in res.paths) <= best + 1e-9
    return dict(queries=n_queries, mean_runtime_ms=round(1000 * float(np.mean(times)), 2),
                max_runtime_ms=round(1000 * float(np.max(times)), 2),
                mean_front_size=round(float(np.mean(sizes)), 2), max_front_size=int(max(sizes)),
                mean_labels_expanded=round(float(np.mean(expanded)), 1),
                truncated_queries=int(truncated), extremes_match_dijkstra=bool(extreme_ok),
                caps=C.PARETO_LIMITS)


def run(paths: C.Paths | None = None, scale_sizes=(500, 2000, 8000, 32000), make_plots: bool = True) -> dict:
    paths = (paths or C.Paths.from_root()).ensure()
    net = load_network(paths.graph / GRAPH_FILE)
    n_main = 200 if net.n_nodes < 5000 else 50
    road = [compare(net, p, n_main) for p in PRESETS]
    log.info("Road graph compared on %d presets", len(road))
    scaling = []
    for n in scale_sizes:
        rn = random_network(n)
        row = compare(rn, "balanced", 30 if n > 5000 else 100)
        scaling.append(dict(nodes=rn.n_nodes, edges=rn.n_edges, **row))
        log.info("Scaling n=%d done", rn.n_nodes)
    metrics = dict(
        graph=net.info(),
        machine=dict(python=platform.python_version(), system=platform.system(),
                     note="Runtimes depend on the machine; nodes expanded and costs do not."),
        crop=BENCH_CROP, temperature_c=BENCH_TEMP,
        road_graph=road, pareto=pareto_stats(net, 20 if net.n_nodes < 5000 else 8), scaling=scaling,
    )
    write_json(paths.artifacts / "metrics_logistics.json", metrics)
    if make_plots and scaling:
        fig, (a1, a2) = plt.subplots(1, 2, figsize=(10, 4))
        x = [r["nodes"] for r in scaling]
        for k in ("dijkstra", "astar", "networkx"):
            a1.plot(x, [r["mean_runtime_ms"][k] for r in scaling], marker="o", label=k)
        for k in ("dijkstra", "astar"):
            a2.plot(x, [r["mean_nodes_expanded"][k] for r in scaling], marker="o", label=k)
        for ax, title in ((a1, "Mean query time (ms)"), (a2, "Mean nodes expanded")):
            ax.set_xscale("log")
            ax.set_yscale("log")
            ax.set_xlabel("graph nodes")
            ax.set_title(title)
            ax.legend()
        fig.tight_layout()
        fig.savefig(paths.plots / "logistics_scaling.png", dpi=150)
        plt.close(fig)
    return metrics


def main() -> None:
    setup_logging()
    run()


if __name__ == "__main__":
    main()
