"""Routing, mandi recommendation and market price schemas."""
from __future__ import annotations

import datetime as dt
from typing import Literal

from pydantic import BaseModel, Field, model_validator

from agrioptima_ml import config as C

from .common import Location, Weights, example

PresetName = Literal["balanced", "fastest", "cheapest", "gentlest", "freshest"]


class RoutingBase(BaseModel):
    origin: Location
    crop: str = Field(description=f"One of {C.ALL_CROPS}")
    quantity_kg: float = Field(gt=0, le=1_000_000)
    preset: PresetName | None = Field(None, description="Weight preset; ignored if weights are given")
    weights: Weights | None = None
    departure_time: dt.datetime | None = Field(None, description="Pakistan time if no offset is given")
    temperature_c: float | None = Field(None, ge=-10, le=60, description="Override transit temperature")

    @model_validator(mode="after")
    def _check(self):
        if self.crop not in C.ALL_CROPS:
            raise ValueError(f"unknown crop; choose from {C.ALL_CROPS}")
        w = self.weights
        if w and not any((w.alpha, w.beta, w.gamma, w.delta)):
            raise ValueError("at least one weight must be positive")
        return self


class RouteRequest(RoutingBase):
    model_config = example({"origin": {"lat": 31.40, "lon": 73.20},
                            "destination": {"lat": 31.597, "lon": 74.317}, "crop": "tomato",
                            "quantity_kg": 2000, "preset": "freshest", "algorithm": "astar"})
    destination: Location | None = None
    destination_mandi: str | None = Field(None, description="Mandi name instead of coordinates")
    algorithm: Literal["dijkstra", "astar", "pareto"] = "astar"

    @model_validator(mode="after")
    def _destination(self):
        if (self.destination is None) == (self.destination_mandi is None):
            raise ValueError("give exactly one of destination or destination_mandi")
        return self


class LineString(BaseModel):
    model_config = example({"type": "LineString", "coordinates": [[73.2, 31.4], [74.317, 31.597]]})
    type: Literal["LineString"] = "LineString"
    coordinates: list[list[float]] = Field(description="[lon, lat] pairs (GeoJSON order)")


class Route(BaseModel):
    model_config = example({"geometry": {"type": "LineString", "coordinates": [[73.2, 31.4], [74.3, 31.6]]},
                            "distance_km": 142.3, "duration_h": 2.6, "eta": "2026-11-29T08:36",
                            "rough_km": 31.2, "avg_roughness": 0.22, "value_lost_pct": 1.9, "decay_pct": 1.92,
                            "transport_cost_pkr": 19500, "weighted_cost": 240.5, "best_for": ["fastest"]})
    geometry: LineString
    distance_km: float
    duration_h: float
    eta: str
    rough_km: float
    avg_roughness: float
    value_lost_pct: float
    decay_pct: float
    transport_cost_pkr: float
    weighted_cost: float
    best_for: list[str] = Field(default_factory=list)


class GraphInfo(BaseModel):
    model_config = example({"nodes": 21000, "edges": 47000, "source": "osm", "synthetic": False,
                            "roughness_synthetic": True})
    nodes: int
    edges: int
    source: str
    synthetic: bool
    roughness_synthetic: bool


class RouteResponse(BaseModel):
    model_config = example({"algorithm": "astar", "crop": "tomato", "quantity_kg": 2000,
                            "departure_time": "2026-11-29T06:00", "temperature_c": 12.4,
                            "weights": {"alpha": 0, "beta": 0.001, "gamma": 0, "delta": 1},
                            "destination_name": None, "routes": [],
                            "search": {"nodes_expanded": 5120, "runtime_ms": 31.0},
                            "graph": {"nodes": 100, "edges": 320, "source": "synthetic", "synthetic": True,
                                      "roughness_synthetic": True},
                            "synthetic": {"road_graph": True, "road_roughness": True}, "model_version": "road:100"},
                           protected_namespaces=())
    algorithm: str
    crop: str
    quantity_kg: float
    departure_time: str
    temperature_c: float
    weights: Weights
    destination_name: str | None
    routes: list[Route]
    search: dict
    graph: GraphInfo
    synthetic: dict[str, bool]
    model_version: str


class RecommendRequest(RoutingBase):
    model_config = example({"origin": {"lat": 31.40, "lon": 73.20}, "crop": "tomato", "quantity_kg": 2000,
                            "preset": "balanced", "top": 3})
    top: int = Field(3, ge=1, le=10)


class MandiRecommendation(BaseModel):
    model_config = example({"mandi": "Lahore Mandi", "district": "Lahore", "lat": 31.6029,
                            "lon": 74.3079, "coords_approximate": False, "price_pkr_per_40kg": 3800,
                            "price_date": "2026-11-29", "price_synthetic": False, "gross_value_pkr": 155000,
                            "spoilage_loss_pkr": 1400, "transport_cost_pkr": 4200, "net_revenue_pkr": 149400,
                            "route": {"geometry": {"type": "LineString", "coordinates": []}, "distance_km": 18.0,
                                      "duration_h": 0.5, "eta": "2026-11-29T06:30", "rough_km": 5.0,
                                      "avg_roughness": 0.28, "value_lost_pct": 0.9, "decay_pct": 0.9,
                                      "transport_cost_pkr": 4200, "weighted_cost": 45.0, "best_for": []}})
    mandi: str
    district: str
    lat: float
    lon: float
    coords_approximate: bool
    price_pkr_per_40kg: float
    price_date: str
    price_synthetic: bool
    gross_value_pkr: float
    spoilage_loss_pkr: float
    transport_cost_pkr: float
    net_revenue_pkr: float
    route: Route


class RecommendResponse(BaseModel):
    model_config = example({"crop": "tomato", "quantity_kg": 2000, "departure_time": "2026-11-29T06:00",
                            "temperature_c": 12.4, "weights": {"alpha": 1, "beta": 30, "gamma": 0.5, "delta": 10},
                            "mandis_considered": 14, "recommendations": [],
                            "assumptions": ["Spoilage rates, transport costs and road speeds are assumptions."],
                            "synthetic": {"prices": False, "mandis": False, "road_graph": False,
                                          "road_roughness": True}, "model_version": "road:100"},
                           protected_namespaces=())
    crop: str
    quantity_kg: float
    departure_time: str
    temperature_c: float
    weights: Weights
    mandis_considered: int
    recommendations: list[MandiRecommendation]
    assumptions: list[str]
    synthetic: dict[str, bool]
    model_version: str


class PricePoint(BaseModel):
    model_config = example({"date": "2026-11-23", "price_pkr_per_40kg": 3550.0})
    date: dt.date
    price_pkr_per_40kg: float


class PriceSeries(BaseModel):
    model_config = example({"mandi": "Lahore Mandi", "district": "Lahore", "points": []})
    mandi: str
    district: str
    points: list[PricePoint]


class LatestPrice(BaseModel):
    model_config = example({"mandi": "Lahore Mandi", "district": "Lahore", "date": "2026-11-29",
                            "price_pkr_per_40kg": 3550.0})
    mandi: str
    district: str
    date: dt.date
    price_pkr_per_40kg: float


class PricesResponse(BaseModel):
    model_config = example({"crop": "wheat", "unit": "PKR per 40 kg", "days": 180, "series": [], "latest": [],
                            "synthetic": {"prices": True}})
    crop: str
    unit: str
    days: int
    series: list[PriceSeries]
    latest: list[LatestPrice] = Field(description="Newest price per mandi, highest first")
    synthetic: dict[str, bool]
