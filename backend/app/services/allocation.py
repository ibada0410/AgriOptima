"""Crop allocation: yields from the yield service, prices from the database, then the MILP."""
from __future__ import annotations

from datetime import datetime

from agrioptima_ml import config as C
from agrioptima_ml.allocation.economics import build_options
from agrioptima_ml.allocation.milp import optimise
from agrioptima_ml.i18n import tr

from ..core.errors import InvalidInput
from ..schemas.agronomy import AllocationRequest
from .market import MarketService
from .yields import YieldService

ASSUMPTION_KEYS = ("plan.cost", "plan.water", "plan.prices", "plan.bands")


class AllocationService:
    def __init__(self, yields: YieldService, market: MarketService):
        self.yields, self.market = yields, market

    def optimise(self, req: AllocationRequest, today: datetime) -> dict:
        where = self.yields.resolve(req.district, req.lat, req.lon)
        on = datetime.combine(req.plan_date, datetime.min.time()) if req.plan_date else today
        forecasts: dict[str, dict] = {}

        def provider(crop: str) -> dict | None:
            if self.yields.registry.get(f"yield:{crop}") is None:
                return None
            forecasts[crop] = self.yields.forecast(crop, where, explain=False)
            return {k: forecasts[crop][k] for k in ("low", "median", "high")}

        mandis = self.market.mandi_frame()
        crops = C.MODEL_CROPS + list(C.ASSUMED_YIELD_BANDS_T_HA)
        import pandas as pd

        prices = pd.concat([self.market.price_frame(c, on.date()) for c in crops], ignore_index=True)
        season_models = [c for c in C.MODEL_CROPS if C.CROP_SEASON[c] == req.season]
        if not any(self.yields.registry.get(f"yield:{c}") for c in season_models):
            self.yields.registry.require(f"yield:{season_models[0]}")  # raises 503
        options, price_synth = build_options(
            req.season, where.district, provider, prices, mandis, on,
            include_vegetables=req.include_vegetables, min_acres=req.min_acres, max_acres=req.max_acres,
            vegetable_yields=self.yields.registry.get("vegetable_yields"))
        if not options:
            raise InvalidInput(tr("plan.no_crop"))
        result = optimise(options, req.total_acres, req.capital_pkr, req.water_m3, req.risk_aversion,
                          req.max_crop_share, req.acre_step)
        synthetic = {"prices": price_synth}
        for f in forecasts.values():
            for k, v in f["synthetic"].items():
                synthetic[k] = synthetic.get(k, False) or v
        assumptions = [tr(key, year=C.COST_YEAR) for key in ASSUMPTION_KEYS]
        sources = {o.yield_source for o in options if o.crop not in C.MODEL_CROPS}
        if "assumed" in sources:
            assumptions.append(tr("plan.vegetables_assumed"))
            synthetic["assumed_yields"] = True
        elif sources:
            assumptions.append(tr("plan.vegetables_records"))
        notes = list(result["notes"])
        for f in forecasts.values():
            notes += [w for w in f["warnings"] if w not in notes]
        return {**result, "notes": notes, "season": req.season, "district": where.district,
                "assumptions": assumptions, "synthetic": synthetic,
                "model_version": ",".join(f"{c}:{f['model_version']}" for c, f in sorted(forecasts.items()))
                or "assumed-yields-only"}
