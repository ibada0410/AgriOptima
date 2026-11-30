"""Own implementations of Dijkstra, A* and Pareto multi-criteria search.

All functions work on a compact adjacency representation:
    adj[u] = list of (v, edge_index)
and per-edge cost lists indexed by edge_index. Costs must be non-negative.
"""
from __future__ import annotations

import heapq
from dataclasses import dataclass, field
from math import inf

Adj = list  # list[list[tuple[int, int]]]
EPS = 1e-12


@dataclass
class SearchResult:
    cost: float
    nodes: list[int]
    edges: list[int]
    expanded: int  # number of settled (expanded) nodes

    @property
    def found(self) -> bool:
        return self.cost < inf


@dataclass
class Tree:
    """Shortest-path tree. parent_edge[v] is the edge used to reach v (-1 if none)."""

    dist: list[float]
    parent_edge: list[int]
    parent_node: list[int]
    expanded: int = 0

    def path(self, target: int) -> tuple[list[int], list[int]]:
        """(nodes, edges) from the root to target."""
        nodes, edges = [target], []
        v = target
        while self.parent_node[v] >= 0:
            edges.append(self.parent_edge[v])
            v = self.parent_node[v]
            nodes.append(v)
        nodes.reverse()
        edges.reverse()
        return nodes, edges


def dijkstra_tree(adj: Adj, cost: list[float], source: int, targets: set[int] | None = None) -> Tree:
    """Binary-heap Dijkstra, O((V + E) log V). Stops early once all targets are settled."""
    n = len(adj)
    dist = [inf] * n
    parent_edge = [-1] * n
    parent_node = [-1] * n
    done = bytearray(n)
    remaining = set(targets) if targets is not None else None
    dist[source] = 0.0
    heap = [(0.0, source)]
    expanded = 0
    push, pop = heapq.heappush, heapq.heappop
    while heap:
        d, u = pop(heap)
        if done[u]:
            continue
        done[u] = 1
        expanded += 1
        if remaining is not None:
            remaining.discard(u)
            if not remaining:
                break
        for v, e in adj[u]:
            nd = d + cost[e]
            if nd < dist[v]:
                dist[v] = nd
                parent_edge[v] = e
                parent_node[v] = u
                push(heap, (nd, v))
    return Tree(dist, parent_edge, parent_node, expanded)


def dijkstra(adj: Adj, cost: list[float], source: int, target: int) -> SearchResult:
    tree = dijkstra_tree(adj, cost, source, {target})
    if tree.dist[target] == inf:
        return SearchResult(inf, [], [], tree.expanded)
    nodes, edges = tree.path(target)
    return SearchResult(tree.dist[target], nodes, edges, tree.expanded)


def astar(adj: Adj, cost: list[float], source: int, target: int, heuristic: list[float]) -> SearchResult:
    """A* with a precomputed heuristic[v] <= true remaining cost.

    Nodes are re-opened if a cheaper way to them is found, so the result stays
    optimal for any admissible heuristic (consistent ones never re-open).
    """
    n = len(adj)
    g = [inf] * n
    parent_edge = [-1] * n
    parent_node = [-1] * n
    g[source] = 0.0
    heap = [(heuristic[source], 0.0, source)]
    expanded = 0
    push, pop = heapq.heappush, heapq.heappop
    while heap:
        _, gu, u = pop(heap)
        if gu > g[u]:
            continue  # stale entry
        expanded += 1
        if u == target:
            tree = Tree(g, parent_edge, parent_node)
            nodes, edges = tree.path(target)
            return SearchResult(gu, nodes, edges, expanded)
        for v, e in adj[u]:
            nd = gu + cost[e]
            if nd < g[v]:
                g[v] = nd
                parent_edge[v] = e
                parent_node[v] = u
                push(heap, (nd + heuristic[v], nd, v))
    return SearchResult(inf, [], [], expanded)


# ---------------------------------------------------------------------------
# Pareto (multi-criteria label-setting search)
# ---------------------------------------------------------------------------


def dominates(a: tuple, b: tuple) -> bool:
    """a is at least as good as b in every criterion (includes equality)."""
    for x, y in zip(a, b):
        if x > y + EPS:
            return False
    return True


@dataclass(slots=True)
class _Label:
    node: int
    cost: tuple
    key: float
    parent: _Label | None
    edge: int
    alive: bool = True


@dataclass
class ParetoPath:
    cost: tuple
    edges: list[int]
    nodes: list[int]


@dataclass
class ParetoResult:
    paths: list[ParetoPath] = field(default_factory=list)
    expanded: int = 0
    labels_created: int = 0
    truncated: bool = False  # True if a label cap was hit (front may be incomplete)


def _path_vector(costs: list[list[float]], edges: list[int]) -> tuple:
    return tuple(sum(c[e] for e in edges) for c in costs)


def _add_to_front(front: list[ParetoPath], cand: ParetoPath) -> None:
    for p in front:
        if dominates(p.cost, cand.cost):
            return
    front[:] = [p for p in front if not dominates(cand.cost, p.cost)]
    front.append(cand)


def pareto_search(
    adj: Adj,
    radj: Adj,
    costs: list[list[float]],
    source: int,
    target: int,
    max_labels_per_node: int = 12,
    max_total_labels: int = 150_000,
) -> ParetoResult:
    """Martins-style label-setting search returning non-dominated source->target paths.

    costs: one non-negative per-edge list per criterion. radj is the reverse adjacency.

    Speed-ups that keep the search exact while no cap is hit:
      * a backward Dijkstra per criterion gives lower bounds; labels whose optimistic
        total is already dominated by a found solution are discarded;
      * the single-criterion optimal paths seed the solution set, so the extremes
        are always present even when the label caps truncate the search.
    """
    result = ParetoResult()
    k = len(costs)
    if source == target:
        result.paths = [ParetoPath(tuple(0.0 for _ in costs), [], [source])]
        return result

    back = [dijkstra_tree(radj, c, target) for c in costs]
    if back[0].dist[source] == inf:
        return result
    bounds = [t.dist for t in back]
    scale = [max(b[source], 1e-9) for b in bounds]

    front: list[ParetoPath] = []
    for tree in back:  # seed with each single-criterion optimum (walk the reverse tree)
        nodes, edges = [source], []
        v = source
        while v != target:
            edges.append(tree.parent_edge[v])
            v = tree.parent_node[v]
            nodes.append(v)
        _add_to_front(front, ParetoPath(_path_vector(costs, edges), edges, nodes))

    def priority(node: int, cost: tuple) -> float:
        return sum((cost[i] + bounds[i][node]) / scale[i] for i in range(k))

    start = _Label(source, tuple(0.0 for _ in costs), 0.0, None, -1)
    start.key = priority(source, start.cost)
    node_labels: dict[int, list[_Label]] = {source: [start]}
    heap = [(start.key, 0, start)]
    counter = 1

    while heap:
        _, _, label = heapq.heappop(heap)
        if not label.alive:
            continue
        u = label.node
        optimistic = tuple(label.cost[i] + bounds[i][u] for i in range(k))
        if any(dominates(p.cost, optimistic) for p in front):
            continue
        result.expanded += 1
        for v, e in adj[u]:
            if bounds[0][v] == inf:
                continue
            cost = tuple(label.cost[i] + costs[i][e] for i in range(k))
            optimistic = tuple(cost[i] + bounds[i][v] for i in range(k))
            if any(dominates(p.cost, optimistic) for p in front):
                continue
            if v == target:
                edges, nodes, cur = [e], [v], label
                while cur is not None:
                    nodes.append(cur.node)
                    if cur.edge >= 0:
                        edges.append(cur.edge)
                    cur = cur.parent
                _add_to_front(front, ParetoPath(cost, edges[::-1], nodes[::-1]))
                continue
            bucket = node_labels.setdefault(v, [])
            if any(dominates(other.cost, cost) for other in bucket):
                continue
            keep = []
            for other in bucket:
                if dominates(cost, other.cost):
                    other.alive = False
                else:
                    keep.append(other)
            bucket[:] = keep
            new = _Label(v, cost, priority(v, cost), label, e)
            if len(bucket) >= max_labels_per_node:
                result.truncated = True
                worst = max(bucket, key=lambda lb: lb.key)
                if new.key >= worst.key:
                    continue
                worst.alive = False
                bucket.remove(worst)
            bucket.append(new)
            result.labels_created += 1
            heapq.heappush(heap, (new.key, counter, new))
            counter += 1
        if result.labels_created >= max_total_labels:
            result.truncated = True
            break

    result.paths = sorted(front, key=lambda p: p.cost)
    return result


def representative_subset(paths: list[ParetoPath], limit: int) -> list[ParetoPath]:
    """Keep each criterion's best path, then add the most different ones (max-min distance)."""
    if len(paths) <= limit:
        return paths
    k = len(paths[0].cost)
    lo = [min(p.cost[i] for p in paths) for i in range(k)]
    span = [max(max(p.cost[i] for p in paths) - lo[i], 1e-9) for i in range(k)]
    norm = [[(p.cost[i] - lo[i]) / span[i] for i in range(k)] for p in paths]
    chosen: list[int] = []
    for i in range(k):
        best = min(range(len(paths)), key=lambda j: (norm[j][i], sum(norm[j])))
        if best not in chosen and len(chosen) < limit:
            chosen.append(best)

    def gap(j: int) -> float:
        return min(sum((norm[j][i] - norm[c][i]) ** 2 for i in range(k)) for c in chosen)

    while len(chosen) < limit:
        chosen.append(max((j for j in range(len(paths)) if j not in chosen), key=gap))
    return [paths[j] for j in sorted(chosen)]
