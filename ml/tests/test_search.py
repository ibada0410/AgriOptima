"""Dijkstra, A* and Pareto search checked against NetworkX and brute force."""
from __future__ import annotations

import networkx as nx
import numpy as np
import pytest

from agrioptima_ml.logistics import routing as R
from agrioptima_ml.logistics import search as S
from agrioptima_ml.logistics.benchmark import random_network, to_digraph


def random_adj(rng, n: int, p: float, k: int = 1):
    """Random directed graph with k non-negative integer-ish edge cost lists."""
    adj = [[] for _ in range(n)]
    radj = [[] for _ in range(n)]
    costs = [[] for _ in range(k)]
    e = 0
    for u in range(n):
        for v in range(n):
            if u != v and rng.random() < p:
                adj[u].append((v, e))
                radj[v].append((u, e))
                for c in costs:
                    c.append(float(rng.integers(0, 10)))
                e += 1
    return adj, radj, costs


def digraph(adj, cost):
    H = nx.DiGraph()
    H.add_nodes_from(range(len(adj)))
    H.add_weighted_edges_from((u, v, cost[e]) for u in range(len(adj)) for v, e in adj[u])
    return H


def check_path(adj, cost, result, source, target):
    assert result.nodes[0] == source and result.nodes[-1] == target
    for (u, v), e in zip(zip(result.nodes, result.nodes[1:]), result.edges):
        assert (v, e) in adj[u]
    assert result.cost == pytest.approx(sum(cost[e] for e in result.edges))


@pytest.mark.parametrize("seed", range(40))
def test_dijkstra_and_astar_match_networkx_on_random_graphs(seed):
    rng = np.random.default_rng(seed)
    n = int(rng.integers(2, 40))
    adj, _, (cost,) = random_adj(rng, n, float(rng.uniform(0.03, 0.35)))
    H = digraph(adj, cost)
    source, target = (int(x) for x in rng.integers(n, size=2))
    found = S.dijkstra(adj, cost, source, target)
    star = S.astar(adj, cost, source, target, [0.0] * n)
    if not nx.has_path(H, source, target):
        assert not found.found and not star.found
        return
    expected = nx.dijkstra_path_length(H, source, target)
    assert found.cost == pytest.approx(expected)
    assert star.cost == pytest.approx(expected)
    check_path(adj, cost, found, source, target)
    check_path(adj, cost, star, source, target)


@pytest.mark.parametrize("preset", ["balanced", "fastest", "cheapest", "gentlest", "freshest"])
def test_astar_heuristic_is_admissible_and_optimal_on_road_graphs(preset):
    net = random_network(300, seed=3)
    weights = R.Weights.preset(preset)
    decay = R.edge_decay_pct(net, "tomato", 33.0)
    cost_arr = weights.cost(net.length_km, net.time_h, net.rough_km, decay)
    cost = cost_arr.tolist()
    H = to_digraph(net, cost)
    rng = np.random.default_rng(1)
    for _ in range(25):
        s, t = (int(x) for x in rng.choice(net.n_nodes, 2, replace=False))
        h = R.heuristic(net, cost_arr, t)
        true_remaining = S.dijkstra_tree(net.radj, cost, t).dist
        assert all(h[v] <= true_remaining[v] + 1e-9 for v in range(net.n_nodes))
        d = S.dijkstra(net.adj, cost, s, t)
        a = S.astar(net.adj, cost, s, t, h)
        expected = nx.dijkstra_path_length(H, s, t, weight="w")
        assert d.cost == pytest.approx(expected, rel=1e-9)
        assert a.cost == pytest.approx(expected, rel=1e-9)
        assert a.expanded <= d.expanded + 1


def pareto_brute_force(adj, costs, source, target):
    H = digraph(adj, costs[0])
    edge = {(u, v): e for u in range(len(adj)) for v, e in adj[u]}
    vectors = set()
    for path in nx.all_simple_paths(H, source, target):
        edges = [edge[a, b] for a, b in zip(path, path[1:])]
        vectors.add(tuple(sum(c[e] for e in edges) for c in costs))
    return {v for v in vectors
            if not any(o != v and all(a <= b for a, b in zip(o, v)) for o in vectors)}


@pytest.mark.parametrize("seed", range(40))
def test_pareto_front_matches_brute_force(seed):
    rng = np.random.default_rng(1000 + seed)
    n = int(rng.integers(3, 8))
    adj, radj, costs = random_adj(rng, n, 0.5, k=4 if seed % 2 else 2)
    source, target = 0, n - 1
    result = S.pareto_search(adj, radj, costs, source, target,
                             max_labels_per_node=10_000, max_total_labels=1_000_000)
    expected = pareto_brute_force(adj, costs, source, target)
    assert not result.truncated
    assert {p.cost for p in result.paths} == expected
    for p in result.paths:
        assert tuple(sum(c[e] for e in p.edges) for c in costs) == p.cost
        assert p.nodes[0] == source and p.nodes[-1] == target


def test_pareto_caps_keep_single_criterion_optima():
    net = random_network(400, seed=9)
    decay = R.edge_decay_pct(net, "tomato", 30.0)
    crit = [net.time_h.tolist(), net.length_km.tolist(), net.rough_km.tolist(), decay.tolist()]
    res = S.pareto_search(net.adj, net.radj, crit, 0, net.n_nodes - 1,
                          max_labels_per_node=2, max_total_labels=500)
    assert res.paths and res.labels_created <= 500 + 16
    for i, c in enumerate(crit):
        assert min(p.cost[i] for p in res.paths) <= S.dijkstra(net.adj, c, 0, net.n_nodes - 1).cost + 1e-9
    for p in res.paths:
        assert not any(q is not p and S.dominates(q.cost, p.cost) for q in res.paths)


def test_same_source_and_target():
    adj, radj, costs = random_adj(np.random.default_rng(0), 4, 0.5)
    assert S.dijkstra(adj, costs[0], 2, 2).cost == 0
    assert S.pareto_search(adj, radj, costs, 2, 2).paths[0].edges == []


def test_representative_subset_keeps_extremes():
    paths = [S.ParetoPath((float(i), float(20 - i)), [], []) for i in range(21)]
    subset = S.representative_subset(paths, 5)
    assert len(subset) == 5
    assert paths[0] in subset and paths[-1] in subset
