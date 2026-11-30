"""Directed road graph: OSM builder, synthetic fallback and the search-friendly wrapper.

NetworkX is only the container / file format. Searches use our own adjacency lists.

CLI:  python -m agrioptima_ml.logistics.graph --source auto|osm|synthetic [--rebuild]
"""
from __future__ import annotations

import argparse
from pathlib import Path

import networkx as nx
import numpy as np

from .. import config as C
from ..utils import haversine_km, log, parse_flag, setup_logging
from .mandis import load_mandis

GRAPH_FILE = "punjab_roads.graphml"
OSM_FILTER = '["highway"~"^(motorway|trunk|primary|secondary)(_link)?$"]'
MAX_OSM_NODES = 150_000
UNPAVED = {"unpaved", "gravel", "dirt", "ground", "sand", "earth", "compacted", "fine_gravel"}


class RoadNetwork:
    """Compact, read-only view of a road graph used by the search algorithms."""

    def __init__(self, G: nx.MultiDiGraph):
        self.graph = G
        self.node_ids = list(G.nodes)
        index = {n: i for i, n in enumerate(self.node_ids)}
        self.lat = np.array([float(G.nodes[n]["lat"]) for n in self.node_ids])
        self.lon = np.array([float(G.nodes[n]["lon"]) for n in self.node_ids])
        n = len(self.node_ids)

        src, dst, length, speed, rough, geoms = [], [], [], [], [], []
        for u, v, data in G.edges(data=True):
            src.append(index[u])
            dst.append(index[v])
            length.append(float(data["length_km"]))
            speed.append(float(data["speed_kmh"]))
            rough.append(float(data["roughness"]))
            geoms.append(data.get("geom") or None)
        self.src = np.array(src, dtype=np.int64)
        self.dst = np.array(dst, dtype=np.int64)
        straight = haversine_km(self.lat[self.src], self.lon[self.src], self.lat[self.dst], self.lon[self.dst])
        self.straight_km = np.asarray(straight, dtype=float)
        # A road can never be shorter than the straight line (keeps the A* bound valid).
        self.length_km = np.maximum(np.array(length, dtype=float), self.straight_km)
        self.speed_kmh = np.clip(np.array(speed, dtype=float), 1.0, None)
        self.roughness = np.clip(np.array(rough, dtype=float), 0.0, 1.0)
        self.time_h = self.length_km / self.speed_kmh
        self.rough_km = self.length_km * self.roughness
        self._geoms = geoms

        self.adj: list[list[tuple[int, int]]] = [[] for _ in range(n)]
        self.radj: list[list[tuple[int, int]]] = [[] for _ in range(n)]
        for e, (u, v) in enumerate(zip(src, dst)):
            self.adj[u].append((v, e))
            self.radj[v].append((u, e))

        meta = G.graph
        basis = [d.get("roughness_basis") for _, _, d in G.edges(data=True)]
        tagged = np.array([b in ("smoothness", "surface") for b in basis], dtype=bool)
        total = float(self.length_km.sum())
        # share of road length whose roughness comes from a mapper's tag, not from its class
        self.roughness_tagged_share = float(self.length_km[tagged].sum() / total) if total else 0.0
        self.synthetic = parse_flag(meta.get("synthetic"))
        self.roughness_synthetic = parse_flag(meta.get("roughness_synthetic"))
        self.source = str(meta.get("source", "unknown"))

    @property
    def n_nodes(self) -> int:
        return len(self.node_ids)

    @property
    def n_edges(self) -> int:
        return len(self.src)

    def nearest_node(self, lat: float, lon: float) -> tuple[int, float]:
        d = haversine_km(lat, lon, self.lat, self.lon)
        i = int(np.argmin(d))
        return i, float(d[i])

    def edge_coords(self, e: int) -> list[list[float]]:
        """[[lon, lat], ...] along one edge, from its start node to its end node."""
        geom = self._geoms[e]
        if geom:
            return [[float(a) for a in pair.split(" ")] for pair in geom.split(",")]
        u, v = self.src[e], self.dst[e]
        return [[float(self.lon[u]), float(self.lat[u])], [float(self.lon[v]), float(self.lat[v])]]

    def info(self) -> dict:
        return dict(nodes=self.n_nodes, edges=self.n_edges, source=self.source,
                    synthetic=self.synthetic, roughness_synthetic=self.roughness_synthetic,
                    roughness_tagged_share=round(self.roughness_tagged_share, 4))


# ---------------------------------------------------------------------------
# Synthetic graph
# ---------------------------------------------------------------------------

# Main corridors between district centres (a stylised network, not real road geometry).
CORRIDORS = [
    ("Rawalpindi", "Gujranwala", "trunk"), ("Gujranwala", "Lahore", "trunk"),
    ("Lahore", "Okara", "trunk"), ("Okara", "Sahiwal", "trunk"), ("Sahiwal", "Multan", "trunk"),
    ("Multan", "Bahawalpur", "trunk"), ("Bahawalpur", "Rahim Yar Khan", "trunk"),
    ("Rawalpindi", "Sargodha", "motorway"), ("Lahore", "Faisalabad", "motorway"),
    ("Faisalabad", "Jhang", "primary"), ("Jhang", "Multan", "motorway"),
    ("Sargodha", "Faisalabad", "primary"), ("Sargodha", "Jhang", "secondary"),
    ("Gujranwala", "Sialkot", "primary"), ("Sargodha", "Gujranwala", "secondary"),
    ("Multan", "Dera Ghazi Khan", "primary"), ("Bahawalpur", "Bahawalnagar", "primary"),
    ("Sahiwal", "Bahawalnagar", "secondary"), ("Dera Ghazi Khan", "Rahim Yar Khan", "secondary"),
    ("Okara", "Faisalabad", "secondary"), ("Lahore", "Sialkot", "secondary"),
]


def _add_road(G, u, v, road_class: str, rng, two_way: bool = True) -> None:
    a, b = G.nodes[u], G.nodes[v]
    straight = float(haversine_km(a["lat"], a["lon"], b["lat"], b["lon"]))
    attrs = dict(
        length_km=round(straight * float(rng.uniform(1.2, 1.4)), 4),
        speed_kmh=C.ROAD_SPEED_KMH[road_class],
        roughness=round(float(rng.uniform(*C.ROAD_ROUGHNESS_RANGE[road_class])), 4),
        road_class=road_class,
    )
    G.add_edge(u, v, **attrs)
    if two_way:
        G.add_edge(v, u, **attrs)


def _nearest(G, node, candidates, k: int) -> list:
    a = G.nodes[node]
    scored = sorted(
        (float(haversine_km(a["lat"], a["lon"], G.nodes[c]["lat"], G.nodes[c]["lon"])), c)
        for c in candidates if c != node
    )
    return [c for _, c in scored[:k]]


def build_synthetic_graph(mandis, seed: int = C.SEED, n_junctions: int = 35) -> nx.MultiDiGraph:
    rng = np.random.default_rng(seed + 11)
    G = nx.MultiDiGraph(synthetic=True, roughness_synthetic=True, source="synthetic")
    for d, (lat, lon) in C.DISTRICT_CENTROIDS.items():
        G.add_node(f"d:{d}", lat=lat, lon=lon, kind="district", name=d)

    linked: set[frozenset] = set()

    def road(u, v, cls):
        if u != v and frozenset((u, v)) not in linked:
            linked.add(frozenset((u, v)))
            _add_road(G, u, v, cls, rng)

    # corridors with an intermediate junction roughly every 35 km
    j = 0
    for a, b, cls in CORRIDORS:
        (la1, lo1), (la2, lo2) = C.DISTRICT_CENTROIDS[a], C.DISTRICT_CENTROIDS[b]
        pieces = max(1, int(round(float(haversine_km(la1, lo1, la2, lo2)) / 35.0)))
        prev = f"d:{a}"
        for i in range(1, pieces):
            t = i / pieces
            node = f"j:{j}"
            j += 1
            G.add_node(node, lat=round(float(la1 + t * (la2 - la1) + rng.normal(0, 0.05)), 5),
                       lon=round(float(lo1 + t * (lo2 - lo1) + rng.normal(0, 0.05)), 5),
                       kind="junction", name="")
            road(prev, node, cls)
            prev = node
        road(prev, f"d:{b}", cls)

    backbone = list(G.nodes)
    # village junctions scattered near the corridors, joined by smaller roads
    added = 0
    while added < n_junctions:
        base = G.nodes[backbone[int(rng.integers(len(backbone)))]]
        lat = float(base["lat"] + rng.normal(0, 0.3))
        lon = float(base["lon"] + rng.normal(0, 0.3))
        if not (C.BBOX["lat"][0] <= lat <= C.BBOX["lat"][1] and C.BBOX["lon"][0] <= lon <= C.BBOX["lon"][1]):
            continue
        node = f"j:{j}"
        j += 1
        added += 1
        others = list(G.nodes)
        G.add_node(node, lat=round(lat, 5), lon=round(lon, 5), kind="junction", name="")
        for i, v in enumerate(_nearest(G, node, others, 3)):
            road(node, v, "secondary" if i < 2 else "local")

    network = list(G.nodes)
    for m in mandis.itertuples():
        node = f"m:{m.name}"
        G.add_node(node, lat=float(m.lat), lon=float(m.lon), kind="mandi", name=m.name)
        for i, v in enumerate(_nearest(G, node, network, 3)):
            road(node, v, "primary" if i == 0 else "secondary")

    # join any remaining components through their closest node pair
    while True:
        comps = list(nx.weakly_connected_components(G))
        if len(comps) == 1:
            break
        main = max(comps, key=len)
        other = next(c for c in comps if c is not main)
        _, u, v = min(
            (float(haversine_km(G.nodes[u]["lat"], G.nodes[u]["lon"], G.nodes[v]["lat"], G.nodes[v]["lon"])), u, v)
            for u in sorted(other) for v in sorted(main))
        road(u, v, "secondary")

    # a few one-way streets, only where the graph stays strongly connected
    minor = [(u, v) for u, v, d in G.edges(data=True) if d["road_class"] in ("secondary", "local") and u < v]
    order = rng.permutation(len(minor))
    target, made = max(3, len(minor) // 12), 0
    for i in order:
        if made >= target:
            break
        u, v = minor[int(i)]
        if not G.has_edge(v, u):
            continue
        data = dict(G.get_edge_data(v, u)[0])
        G.remove_edge(v, u)
        if nx.is_strongly_connected(G):
            made += 1
            G[u][v][0]["oneway"] = True
        else:
            G.add_edge(v, u, **data)
    G.graph["one_way_roads"] = made
    return G


# ---------------------------------------------------------------------------
# OpenStreetMap graph
# ---------------------------------------------------------------------------


def _first(value):
    return value[0] if isinstance(value, list) else value


def _values(value) -> list[str]:
    """OSM tag value(s) of one simplified edge: merged ways give a list."""
    items = value if isinstance(value, list) else [value]
    return [str(v).strip().lower() for v in items if v is not None]


def road_roughness(road_class: str, smoothness=None, surface=None) -> tuple[float, str]:
    """(roughness in [0, 1], basis). The roughest tag wins on merged edges."""
    tagged = [C.SMOOTHNESS_ROUGHNESS[v] for v in _values(smoothness) if v in C.SMOOTHNESS_ROUGHNESS]
    unpaved = any(v in UNPAVED for v in _values(surface))
    if tagged:
        value, basis = max(tagged), "smoothness"
    else:
        lo, hi = C.ROAD_ROUGHNESS_RANGE[road_class]
        value, basis = (lo + hi) / 2.0, "class"
    if unpaved and value < C.UNPAVED_ROUGHNESS:
        value, basis = C.UNPAVED_ROUGHNESS, "surface"
    return float(value), basis


def road_speed(road_class: str, *limits) -> float:
    """Class speed, lowered to 80% of the lowest numeric speed limit tag."""
    speed = C.ROAD_SPEED_KMH[road_class]
    for value in (v for limit in limits for v in _values(limit)):
        number = value.split()[0] if value else ""
        if number.replace(".", "", 1).isdigit() and float(number) > 0:
            speed = min(speed, 0.8 * float(number))
    return speed


def build_osm_graph(cache_dir: Path | None = None, timeout_s: int = 600) -> nx.MultiDiGraph:
    """Major roads in the Punjab bounding box from OpenStreetMap (ODbL).

    Geometry, road classes, speed limits and surface/smoothness tags are real; speeds are
    modelled from class and limit, and roughness of untagged roads is ASSUMED by class.
    """
    import osmnx as ox
    import shapely

    extra = ["surface", "smoothness", "maxspeed:hgv"]  # not kept by default
    ox.settings.useful_tags_way = list(dict.fromkeys([*ox.settings.useful_tags_way, *extra]))
    ox.settings.requests_timeout = timeout_s
    ox.settings.max_query_area_size = 4e10  # fewer, larger Overpass queries
    ox.settings.use_cache = True
    if cache_dir:
        ox.settings.cache_folder = str(cache_dir)
    bbox = (C.BBOX["lon"][0], C.BBOX["lat"][0], C.BBOX["lon"][1], C.BBOX["lat"][1])
    raw = ox.graph_from_bbox(bbox, network_type="drive", simplify=True, retain_all=False,
                             custom_filter=OSM_FILTER)
    # The box also covers part of India. Keep Pakistani roads only, so that no route can
    # "shortcut" across the border. If the boundary cannot be fetched this raises.
    border = ox.geocode_to_gdf("Pakistan").geometry.iloc[0]
    ids = np.array(list(raw.nodes))
    inside = shapely.contains_xy(border, [raw.nodes[n]["x"] for n in ids], [raw.nodes[n]["y"] for n in ids])
    raw = raw.subgraph(ids[inside].tolist()).copy()
    raw = ox.truncate.largest_component(raw, strongly=True)
    if raw.number_of_nodes() > MAX_OSM_NODES:
        raise RuntimeError(f"OSM graph too large ({raw.number_of_nodes()} nodes)")

    G = nx.MultiDiGraph(synthetic=False, roughness_synthetic=True, source="osm",
                        attribution="© OpenStreetMap contributors (ODbL)")
    for n, d in raw.nodes(data=True):
        G.add_node(str(n), lat=round(float(d["y"]), 6), lon=round(float(d["x"]), 6), kind="junction", name="")
    for u, v, d in raw.edges(data=True):
        highway = str(_first(d.get("highway", "secondary"))).replace("_link", "")
        cls = highway if highway in C.ROAD_SPEED_KMH else "secondary"
        speed = road_speed(cls, d.get("maxspeed"), d.get("maxspeed:hgv"))
        rough, basis = road_roughness(cls, d.get("smoothness"), d.get("surface"))
        attrs = dict(length_km=round(float(d["length"]) / 1000.0, 4), speed_kmh=round(speed, 1),
                     roughness=round(rough, 4), roughness_basis=basis, road_class=cls)
        if "geometry" in d:
            line = d["geometry"].simplify(0.0003)
            attrs["geom"] = ",".join(f"{x:.5f} {y:.5f}" for x, y in line.coords)
        G.add_edge(str(u), str(v), **attrs)
    return G


# ---------------------------------------------------------------------------
# Files
# ---------------------------------------------------------------------------


def save_graph(G: nx.MultiDiGraph, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".tmp")
    nx.write_graphml(G, tmp)
    tmp.replace(path)


def load_network(path: Path) -> RoadNetwork:
    if not path.exists():
        raise FileNotFoundError(f"{path} not found; run `make train` (graph step).")
    G = nx.read_graphml(path, force_multigraph=True)
    return RoadNetwork(G)


def run(paths: C.Paths | None = None, source: str = "auto", rebuild: bool = False) -> dict:
    """Build data/graph/punjab_roads.graphml (kept if it already exists)."""
    paths = (paths or C.Paths.from_root()).ensure()
    target = paths.graph / GRAPH_FILE
    if target.exists() and not rebuild:
        net = load_network(target)
        log.info("Using cached road graph: %s", net.info())
        return net.info()
    G = None
    if source in ("auto", "osm"):
        try:
            G = build_osm_graph(cache_dir=paths.graph / "osm_cache")
        except Exception as exc:
            if source == "osm":
                raise
            log.warning("OSM download failed (%s: %.200s); using the synthetic graph",
                        type(exc).__name__, exc)
    if G is None:
        G = build_synthetic_graph(load_mandis(paths.raw))
    save_graph(G, target)
    info = load_network(target).info()
    log.info("Road graph saved: %s", info)
    return info


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--source", choices=["auto", "osm", "synthetic"], default="auto")
    ap.add_argument("--rebuild", action="store_true")
    args = ap.parse_args()
    setup_logging()
    run(source=args.source, rebuild=args.rebuild)


if __name__ == "__main__":
    main()
