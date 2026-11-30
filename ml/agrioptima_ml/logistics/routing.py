"""Route planning and mandi recommendation on top of the search algorithms.

Edge cost = alpha*distance_km + beta*time_h + gamma*rough_km + delta*decay_percent
where rough_km = length * roughness and decay_percent = 100 * perishability hazard.
"""
from __future__ import annotations

import math
import time
from dataclasses import dataclass
from datetime import datetime, timedelta

import numpy as np
import pandas as pd

from .. import config as C
from ..i18n import crop_name, join, tr
from ..utils import haversine_km
from . import search as S
from .graph import RoadNetwork
from .perishability import ambient_temperature, hazard_per_hour, loss_fraction

MAX_SNAP_KM = 120.0  # farther than this from any road node = outside coverage
DIRECT_LIMIT_KM = 8.0  # very short trips may use village roads without touching the network
CRITERIA = ("time_h", "distance_km", "rough_km", "decay_pct")


class RoutingError(ValueError):
    """Bad routing input (unknown crop, outside coverage, no path)."""


@dataclass(frozen=True)
class Weights:
    alpha: float = 1.0  # per km
    beta: float = 30.0  # per hour
    gamma: float = 0.5  # per rough-km
    delta: float = 10.0  # per percent of value lost

    def __post_init__(self):
        values = (self.alpha, self.beta, self.gamma, self.delta)
        if any(v < 0 or not math.isfinite(v) for v in values):
            raise RoutingError(tr("route.weights_negative"))
        if not any(v > 0 for v in values):
            raise RoutingError(tr("route.weights_zero"))

    @classmethod
    def preset(cls, name: str) -> Weights:
        return cls(**C.WEIGHT_PRESETS[name])

    def cost(self, distance_km, time_h, rough_km, decay_pct):
        return self.alpha * distance_km + self.beta * time_h + self.gamma * rough_km + self.delta * decay_pct

    def as_dict(self) -> dict:
        return dict(alpha=self.alpha, beta=self.beta, gamma=self.gamma, delta=self.delta)


@dataclass
class Leg:
    coords: list[list[float]]  # [lon, lat]
    distance_km: float = 0.0
    time_h: float = 0.0
    rough_km: float = 0.0
    decay_pct: float = 0.0


def check_crop(crop: str) -> None:
    if crop not in C.PERISHABILITY:
        raise RoutingError(tr("route.unknown_crop", crop=crop,
                              choices=join([crop_name(c) for c in sorted(C.PERISHABILITY)])))


def edge_decay_pct(net: RoadNetwork, crop: str, temp_c: float) -> np.ndarray:
    base = hazard_per_hour(crop, temp_c, 0.0)
    damage = C.PERISHABILITY[crop]["damage"]
    return 100.0 * base * net.time_h * (1.0 + damage * net.roughness)


def heuristic(net: RoadNetwork, cost: np.ndarray, target: int) -> list[float]:
    """Admissible and consistent haversine bound.

    r = min over edges of cost / straight-line length, so every edge satisfies
    cost >= r * haversine(u, v); by the triangle inequality r * haversine(n, target)
    never exceeds the true remaining cost.
    """
    mask = net.straight_km > 1e-6
    ratio = float(np.min(cost[mask] / net.straight_km[mask])) if mask.any() else 0.0
    ratio *= 1.0 - 1e-9  # guard against floating-point rounding
    return (ratio * haversine_km(net.lat, net.lon, net.lat[target], net.lon[target])).tolist()


def access_leg(a: tuple[float, float], b: tuple[float, float], crop: str, temp_c: float) -> Leg:
    """Farm gate / market gate connection on an assumed local road."""
    road = C.ACCESS_ROAD
    km = float(haversine_km(a[0], a[1], b[0], b[1])) * road["winding"]
    if km < 1e-6:
        return Leg([])
    hours = km / road["speed_kmh"]
    decay = 100.0 * hazard_per_hour(crop, temp_c, road["roughness"]) * hours
    return Leg([[a[1], a[0]], [b[1], b[0]]], km, hours, km * road["roughness"], decay)


def network_leg(net: RoadNetwork, edges: list[int], decay: np.ndarray) -> Leg:
    if not edges:
        return Leg([])
    idx = np.asarray(edges)
    coords: list[list[float]] = []
    for e in edges:
        part = net.edge_coords(e)
        coords.extend(part[1:] if coords and part and coords[-1] == part[0] else part)
    return Leg(coords, float(net.length_km[idx].sum()), float(net.time_h[idx].sum()),
               float(net.rough_km[idx].sum()), float(decay[idx].sum()))


def transport_cost(distance_km: float, rough_km: float, quantity_kg: float) -> float:
    t = C.TRANSPORT
    trucks = max(1, math.ceil(quantity_kg / t["truck_capacity_kg"] - 1e-9))
    per_truck = max(t["min_trip_pkr"],
                    t["rate_pkr_per_km"] * (distance_km + t["rough_surcharge"] * rough_km))
    return trucks * per_truck + t["handling_pkr_per_40kg"] * quantity_kg / C.MAUND_KG


def assemble(legs: list[Leg], weights: Weights, quantity_kg: float, departure: datetime) -> dict:
    coords: list[list[float]] = []
    for leg in legs:
        for point in leg.coords:
            if not coords or coords[-1] != point:
                coords.append(point)
    if len(coords) == 1:
        coords = coords * 2
    km = sum(x.distance_km for x in legs)
    hours = sum(x.time_h for x in legs)
    rough = sum(x.rough_km for x in legs)
    decay = sum(x.decay_pct for x in legs)
    return dict(
        geometry=dict(type="LineString", coordinates=[[round(a, 5), round(b, 5)] for a, b in coords]),
        distance_km=round(km, 3),
        duration_h=round(hours, 4),
        eta=(departure + timedelta(hours=hours)).isoformat(timespec="minutes"),
        rough_km=round(rough, 3),
        avg_roughness=round(rough / km, 4) if km > 0 else 0.0,
        value_lost_pct=round(100.0 * loss_fraction(decay / 100.0), 4),
        decay_pct=round(decay, 4),
        transport_cost_pkr=round(transport_cost(km, rough, quantity_kg), 0),
        weighted_cost=round(weights.cost(km, hours, rough, decay), 6),
    )


def _snap(net: RoadNetwork, point: tuple[float, float], what: str) -> tuple[int, tuple[float, float]]:
    node, km = net.nearest_node(*point)
    if km > MAX_SNAP_KM:
        raise RoutingError(tr(f"route.{what}_far", km=f"{km:.0f}"))
    return node, (float(net.lat[node]), float(net.lon[node]))


def plan_route(
    net: RoadNetwork,
    origin: tuple[float, float],
    destination: tuple[float, float],
    crop: str,
    quantity_kg: float,
    weights: Weights,
    temp_c: float,
    departure: datetime,
    algorithm: str = "astar",
) -> dict:
    """Return {algorithm, routes: [...], search: {...}}. Pareto returns several routes."""
    check_crop(crop)
    if algorithm not in ("dijkstra", "astar", "pareto"):
        raise RoutingError(tr("route.algorithm"))
    o_node, o_pt = _snap(net, origin, "origin")
    d_node, d_pt = _snap(net, destination, "destination")
    first = access_leg(origin, o_pt, crop, temp_c)
    last = access_leg(d_pt, destination, crop, temp_c)
    decay = edge_decay_pct(net, crop, temp_c)
    cost = weights.cost(net.length_km, net.time_h, net.rough_km, decay)

    direct = None
    if float(haversine_km(*origin, *destination)) <= DIRECT_LIMIT_KM:
        direct = assemble([access_leg(origin, destination, crop, temp_c)], weights, quantity_kg, departure)

    started = time.perf_counter()
    info: dict = {}
    if algorithm == "pareto":
        criteria = [net.time_h.tolist(), net.length_km.tolist(), net.rough_km.tolist(), decay.tolist()]
        found = S.pareto_search(
            net.adj, net.radj, criteria, o_node, d_node,
            max_labels_per_node=C.PARETO_LIMITS["max_labels_per_node"],
            max_total_labels=C.PARETO_LIMITS["max_total_labels"])
        if not found.paths:
            raise RoutingError(tr("route.no_path"))
        chosen = S.representative_subset(found.paths, C.PARETO_LIMITS["max_routes"])
        routes = [assemble([first, network_leg(net, p.edges, decay), last], weights, quantity_kg, departure)
                  for p in chosen]
        info = dict(front_size=len(found.paths), nodes_expanded=found.expanded,
                    labels_created=found.labels_created, truncated=found.truncated)
    else:
        if algorithm == "astar":
            found = S.astar(net.adj, cost.tolist(), o_node, d_node, heuristic(net, cost, d_node))
        else:
            found = S.dijkstra(net.adj, cost.tolist(), o_node, d_node)
        if not found.found:
            raise RoutingError(tr("route.no_path"))
        routes = [assemble([first, network_leg(net, found.edges, decay), last], weights, quantity_kg, departure)]
        info = dict(nodes_expanded=found.expanded)
    info["runtime_ms"] = round(1000 * (time.perf_counter() - started), 3)

    if direct and direct["weighted_cost"] < min(r["weighted_cost"] for r in routes):
        routes = [direct]
        info["direct_road"] = True
    routes.sort(key=lambda r: r["weighted_cost"])
    _tag_best(routes)
    return dict(algorithm=algorithm, routes=routes, search=info, temperature_c=round(temp_c, 2),
                weights=weights.as_dict())


def _tag_best(routes: list[dict]) -> None:
    """Label which route is best on each criterion (useful for Pareto results)."""
    keys = {"fastest": "duration_h", "shortest": "distance_km", "gentlest": "rough_km",
            "freshest": "value_lost_pct"}
    for r in routes:
        r["best_for"] = []
    for tag, key in keys.items():
        min(routes, key=lambda r: (r[key], r["weighted_cost"]))["best_for"].append(tag)


# ---------------------------------------------------------------------------
# Mandi recommendation
# ---------------------------------------------------------------------------


def latest_prices(prices: pd.DataFrame, crop: str, on: datetime) -> pd.DataFrame:
    """Most recent price per mandi on or before `on` (index: mandi).

    Quotes more than PRICE_MAX_AGE_DAYS older than the newest one are ignored, so a
    market cannot win with a price from another season.
    """
    p = prices[(prices.crop == crop) & (prices.date <= pd.Timestamp(on.date()))]
    p = p[p.date >= p.date.max() - pd.Timedelta(days=C.PRICE_MAX_AGE_DAYS)]
    return p.sort_values("date").groupby("mandi").tail(1).set_index("mandi")


def recommend_mandis(
    net: RoadNetwork,
    mandis: pd.DataFrame,
    prices: pd.DataFrame,
    origin: tuple[float, float],
    crop: str,
    quantity_kg: float,
    departure: datetime,
    weights: Weights,
    temp_c: float,
    top: int = 3,
) -> dict:
    """Rank mandis by price * quantity * (1 - loss) - transport cost."""
    check_crop(crop)
    quotes = latest_prices(prices, crop, departure)
    accepting = mandis[mandis.crops_accepted.str.split(";").map(lambda cs: crop in cs)]
    candidates = accepting[accepting.name.isin(quotes.index)]
    if candidates.empty:
        if crop == "sugarcane" and quotes.empty:
            raise RoutingError(tr("route.sugarcane"))
        raise RoutingError(tr("route.no_price", crop=crop_name(crop), date=departure.date()))

    o_node, o_pt = _snap(net, origin, "origin")
    first = access_leg(origin, o_pt, crop, temp_c)
    decay = edge_decay_pct(net, crop, temp_c)
    cost = weights.cost(net.length_km, net.time_h, net.rough_km, decay).tolist()
    nodes = {m.name: net.nearest_node(m.lat, m.lon)[0] for m in candidates.itertuples()}
    tree = S.dijkstra_tree(net.adj, cost, o_node, set(nodes.values()))  # one search serves all mandis

    ranked = []
    for m in candidates.itertuples():
        node = nodes[m.name]
        options = []
        if tree.dist[node] < math.inf:
            _, edges = tree.path(node)
            last = access_leg((float(net.lat[node]), float(net.lon[node])), (m.lat, m.lon), crop, temp_c)
            options.append(assemble([first, network_leg(net, edges, decay), last],
                                    weights, quantity_kg, departure))
        if float(haversine_km(*origin, m.lat, m.lon)) <= DIRECT_LIMIT_KM:
            options.append(assemble([access_leg(origin, (m.lat, m.lon), crop, temp_c)],
                                    weights, quantity_kg, departure))
        if not options:
            continue
        route = min(options, key=lambda r: r["weighted_cost"])
        quote = quotes.loc[m.name]
        gross = float(quote.price_pkr_per_40kg) * quantity_kg / C.MAUND_KG
        revenue = gross * (1.0 - route["value_lost_pct"] / 100.0)
        ranked.append(dict(
            mandi=m.name, district=m.district, lat=float(m.lat), lon=float(m.lon),
            coords_approximate=bool(getattr(m, "coords_approximate", False)),
            price_pkr_per_40kg=float(quote.price_pkr_per_40kg),
            price_date=pd.Timestamp(quote.date).date().isoformat(),
            price_synthetic=bool(quote.is_synthetic),
            gross_value_pkr=round(gross, 0),
            spoilage_loss_pkr=round(gross - revenue, 0),
            transport_cost_pkr=route["transport_cost_pkr"],
            net_revenue_pkr=round(revenue - route["transport_cost_pkr"], 0),
            route=route,
        ))
    if not ranked:
        raise RoutingError(tr("route.unreachable"))
    ranked.sort(key=lambda r: (-r["net_revenue_pkr"], r["mandi"]))
    return dict(crop=crop, quantity_kg=quantity_kg, temperature_c=round(temp_c, 2),
                weights=weights.as_dict(), mandis_considered=len(ranked), recommendations=ranked[:top])


def temperature_for(climatology: pd.DataFrame, origin: tuple[float, float], departure: datetime) -> float:
    return ambient_temperature(climatology, origin[0], origin[1], departure)
