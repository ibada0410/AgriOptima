"""Turn yields, mandi prices and cost tables into optimiser options."""
from __future__ import annotations

from collections.abc import Callable
from datetime import datetime
from pathlib import Path

import pandas as pd

from .. import config as C
from ..i18n import crop_name, join, season_name, tr
from .milp import AllocationError, CropOption

PRICE_WINDOW_DAYS = 35


def price_for(prices: pd.DataFrame, mandis: pd.DataFrame, crop: str, district: str,
              on: datetime) -> tuple[float, str, bool]:
    """(PKR per 40 kg, source description, is_synthetic).

    Mean of the latest weeks in the district's mandis, else all mandis, else the sourced
    reference price in config.py. District prices are used only if they are as recent as
    the rest of the file (within PRICE_WINDOW_DAYS of the newest quote for the crop).
    """
    p = prices[(prices.crop == crop) & (prices.date <= pd.Timestamp(on.date()))]
    if not p.empty:
        recent = p[p.date > p.date.max() - pd.Timedelta(days=PRICE_WINDOW_DAYS)]
        local = recent[recent.mandi.isin(mandis[mandis.district == district].name)]
        frame, scope = (local, f"{district} mandis") if not local.empty else (recent, "all Punjab mandis")
        return (float(frame.price_pkr_per_40kg.mean()),
                f"mean of {scope} to {frame.date.max().date().isoformat()}", bool(frame.is_synthetic.any()))
    return float(C.CROP_ECONOMICS[crop]["price_pkr_per_40kg"]), "official reference price", False


def vegetable_band(yields: pd.DataFrame | None, crop: str, district: str) -> tuple[dict, str]:
    """(yield band in t/ha, source) for a crop without a model.

    Official district records give low / median / high of the district's recorded years;
    a district without records gets the 10th / 50th / 90th percentile of all districts.
    """
    rows = None if yields is None else yields[yields.crop == crop]
    if rows is None or rows.empty:
        return C.ASSUMED_YIELD_BANDS_T_HA[crop], "assumed"
    local = rows[rows.district == district].yield_t_ha
    if len(local) >= 2:
        band = (local.min(), local.median(), local.max())
        source = "district records"
    else:
        band = tuple(rows.yield_t_ha.quantile(q) for q in (0.1, 0.5, 0.9))
        source = "Punjab records"
    return dict(zip(("low", "median", "high"), (round(float(v), 3) for v in band))), source


def load_vegetable_yields(path: Path) -> pd.DataFrame | None:
    if not path.exists():
        return None
    frame = pd.read_csv(path)
    need = {"district", "year", "crop", "yield_t_ha"}
    if not need <= set(frame.columns):
        raise ValueError(f"{path.name} needs columns {sorted(need)}")
    return frame[frame.yield_t_ha > 0]


def season_crops(season: str, include_vegetables: bool = False) -> list[str]:
    if season not in C.SEASONS:
        raise AllocationError(tr("plan.bad_season", seasons=C.SEASONS))
    crops = [c for c in C.MODEL_CROPS if C.CROP_SEASON[c] == season]
    if include_vegetables:
        crops += [c for c in C.ASSUMED_YIELD_BANDS_T_HA if C.CROP_SEASON[c] == season]
    return crops


def build_options(
    season: str,
    district: str,
    yield_provider: Callable[[str], dict | None],
    prices: pd.DataFrame,
    mandis: pd.DataFrame,
    on: datetime,
    include_vegetables: bool = False,
    min_acres: dict[str, float] | None = None,
    max_acres: dict[str, float] | None = None,
    vegetable_yields: pd.DataFrame | None = None,
) -> tuple[list[CropOption], bool]:
    """yield_provider(crop) -> {low, median, high} in t/ha, or None if unavailable.

    Returns (options, any_price_is_synthetic). Raises if min/max name a crop that is
    not grown in this season.
    """
    min_acres, max_acres = min_acres or {}, max_acres or {}
    crops = season_crops(season, include_vegetables)
    wrong = [c for c, v in min_acres.items() if v > 0 and c not in crops]
    if wrong:
        raise AllocationError(tr("plan.wrong_season", crops=join([crop_name(c) for c in wrong]),
                                 season=season_name(season)))
    options, price_synth = [], False
    for crop in crops:
        if crop in C.ASSUMED_YIELD_BANDS_T_HA:
            band, source = vegetable_band(vegetable_yields, crop, district)
        else:
            band, source = yield_provider(crop), "model"
            if band is None:
                continue
        price, price_source, synth = price_for(prices, mandis, crop, district, on)
        if crop in C.SEASONAL_PRICE_CROPS:
            # A vegetable is sold months after planting, and its mandi price swings with the
            # season (tomato quotes in this file range about 3x). Today's quote would value the
            # whole future harvest at today's price, so plan with the official price of the
            # same cost sheet instead and only mention today's quote.
            today = f"; today's mandi average Rs {price:,.0f}" if price_source != "official reference price" else ""
            price, synth = float(C.CROP_ECONOMICS[crop]["price_pkr_per_40kg"]), False
            price_source = f"official {C.COST_YEAR} price, same sheet as the cost{today}"
        price_synth |= synth
        econ = C.CROP_ECONOMICS[crop]
        options.append(CropOption(
            crop=crop, price_pkr_per_40kg=price, price_source=price_source,
            yield_low=band["low"], yield_median=band["median"], yield_high=band["high"], yield_source=source,
            cost_pkr_per_acre=econ["cost_pkr_per_acre"], water_m3_per_acre=econ["water_m3_per_acre"],
            min_acres=float(min_acres.get(crop, 0.0)), max_acres=max_acres.get(crop)))
    return options, price_synth
