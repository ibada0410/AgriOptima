"""API adapter around the logistics engine."""
from __future__ import annotations

from datetime import datetime, timedelta, timezone

from agrioptima_ml import config as C
from agrioptima_ml.i18n import tr
from agrioptima_ml.logistics import routing as R

from ..schemas.logistics import RecommendRequest, RouteRequest, RoutingBase
from .market import MarketService
from .model_registry import ModelRegistry

PKT = timezone(timedelta(hours=5))  # Pakistan Standard Time (no daylight saving)
PRICE_LOOKBACK_DAYS = 400
ASSUMPTION_KEYS = ("route.assumed", "route.locations", "route.one_temperature")


def now_pkt() -> datetime:
    return datetime.now(PKT).replace(tzinfo=None, second=0, microsecond=0)


def local_time(value: datetime | None) -> datetime:
    if value is None:
        return now_pkt()
    return value.astimezone(PKT).replace(tzinfo=None) if value.tzinfo else value


class RoutingService:
    def __init__(self, registry: ModelRegistry, market: MarketService):
        self.registry, self.market = registry, market

    def _context(self, req: RoutingBase):
        net = self.registry.require("road_graph")
        departure = local_time(req.departure_time)
        origin = (req.origin.lat, req.origin.lon)
        if req.weights is not None:
            weights = R.Weights(**req.weights.model_dump())
        else:
            weights = R.Weights.preset(req.preset or "balanced")
        if req.temperature_c is not None:
            temp = req.temperature_c
        else:
            temp = R.temperature_for(self.registry.require("climatology"), origin, departure)
        return net, origin, departure, weights, temp

    def _flags(self, net) -> dict[str, bool]:
        flags = self.registry.synthetic_flags()
        return {"road_graph": net.synthetic, "road_roughness": net.roughness_synthetic,
                "weather": flags.get("weather", True)}

    @staticmethod
    def _version(net) -> str:
        return f"road:{net.source}:{net.n_nodes}-{net.n_edges}"

    def route(self, req: RouteRequest) -> dict:
        net, origin, departure, weights, temp = self._context(req)
        name, mandi_flags = None, {}
        if req.destination_mandi:
            mandi = self.market.mandi(req.destination_mandi)
            name, destination = mandi.name, (mandi.lat, mandi.lon)
            mandi_flags = {"mandis": mandi.is_synthetic}
        else:
            destination = (req.destination.lat, req.destination.lon)
        result = R.plan_route(net, origin, destination, req.crop, req.quantity_kg, weights, temp,
                              departure, req.algorithm)
        return {**result, "crop": req.crop, "quantity_kg": req.quantity_kg,
                "departure_time": departure.isoformat(timespec="minutes"), "destination_name": name,
                "graph": net.info(), "synthetic": {**self._flags(net), **mandi_flags},
                "model_version": self._version(net)}

    def recommend(self, req: RecommendRequest) -> dict:
        net, origin, departure, weights, temp = self._context(req)
        mandis = self.market.mandi_frame()
        prices = self.market.price_frame(req.crop, departure.date(),
                                         departure.date() - timedelta(days=PRICE_LOOKBACK_DAYS))
        result = R.recommend_mandis(net, mandis, prices, origin, req.crop, req.quantity_kg, departure,
                                    weights, temp, req.top)
        price_synth = bool(prices.is_synthetic.any()) if not prices.empty else False
        assumptions = [tr(key) for key in ASSUMPTION_KEYS]
        stale = [r for r in result["recommendations"]
                 if (departure.date() - datetime.fromisoformat(r["price_date"]).date()).days > 30]
        if stale:
            assumptions.append(tr("route.stale"))
        if C.PERISHABILITY[req.crop]["k_ref"] < 1e-4:
            assumptions.append(tr("route.hardly_spoils"))
        return {**result, "departure_time": departure.isoformat(timespec="minutes"),
                "assumptions": assumptions,
                "synthetic": {**self._flags(net), "prices": price_synth,
                              "mandis": bool(mandis.is_synthetic.any())},
                "model_version": self._version(net)}
