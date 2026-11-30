"""Worked allocation examples saved to ml/artifacts/metrics_allocation.json."""
from __future__ import annotations

from datetime import datetime

import joblib
import pandas as pd

from .. import config as C
from ..logistics.mandis import load_mandis, load_prices
from ..utils import write_json
from ..yield_model import forecast_band
from .economics import build_options, load_vegetable_yields
from .milp import optimise

EXAMPLE = dict(district="Faisalabad", total_acres=12.0, capital_pkr=900_000.0, water_m3=40_000.0,
               date="2026-11-29")


def latest_yield_provider(paths: C.Paths, district: str):
    """Yield bands from the saved quantile models using the district's latest season."""
    feat = pd.read_csv(paths.processed / "season_features.csv")
    yld = pd.read_csv(paths.processed / "yields.csv")
    soil = pd.read_csv(paths.processed / "district_soil.csv").set_index("district")

    def provide(crop: str) -> dict | None:
        art_path = paths.artifacts / f"yield_{crop}.joblib"
        if not art_path.exists():
            return None
        art = joblib.load(art_path)
        f = feat[(feat.district == district) & (feat.crop == crop)].sort_values("year").tail(1)
        h = yld[(yld.district == district) & (yld.crop == crop)].sort_values("year").yield_t_ha
        if f.empty or h.empty:
            return None
        row = {k: float(f[k].iloc[0]) for k in C.SEASON_FEATS}
        row.update({k: float(soil.loc[district, k]) for k in C.SOIL_FEATS})
        row.update(lag1=float(h.iloc[-1]), lag3_mean=float(h.tail(3).mean()))
        lo, md, hi = forecast_band(art, pd.DataFrame([row]))
        return dict(low=float(lo[0]), median=float(md[0]), high=float(hi[0]))

    return provide


def run(paths: C.Paths | None = None) -> dict:
    paths = (paths or C.Paths.from_root()).ensure()
    mandis, prices = load_mandis(paths.raw), load_prices(paths.raw)
    provider = latest_yield_provider(paths, EXAMPLE["district"])
    examples = []
    for season, vegetables in (("rabi", True), ("kharif", False)):
        options, price_synth = build_options(
            season, EXAMPLE["district"], provider, prices, mandis,
            datetime.fromisoformat(EXAMPLE["date"]), include_vegetables=vegetables,
            vegetable_yields=load_vegetable_yields(paths.raw / "vegetable_yields.csv"))
        for risk in (0.0, 1.0):
            result = optimise(options, EXAMPLE["total_acres"], EXAMPLE["capital_pkr"], EXAMPLE["water_m3"], risk)
            examples.append(dict(season=season, include_vegetables=vegetables, risk_aversion=risk,
                                 prices_synthetic=price_synth, result=result))
    payload = dict(inputs=EXAMPLE, examples=examples,
                   note=f"Costs: Punjab CRS {C.COST_YEAR} without land rent. Water: FAO indicative need. "
                        "Prices: the price file (see prices_synthetic).")
    write_json(paths.artifacts / "metrics_allocation.json", payload)
    return payload


if __name__ == "__main__":
    run()
