"""The MILP respects every constraint and matches brute force on small cases."""
from __future__ import annotations

import itertools

import numpy as np
import pytest

from agrioptima_ml.allocation.milp import AllocationError, CropOption, optimise


def option(crop, price, median, cost, water, low=None, high=None, **kw):
    return CropOption(crop=crop, price_pkr_per_40kg=price, yield_low=low if low is not None else median * 0.8,
                      yield_median=median, yield_high=high if high is not None else median * 1.2,
                      cost_pkr_per_acre=cost, water_m3_per_acre=water, **kw)


def kharif():
    return [
        option("rice", 6000, 2.5, 75_000, 2300),
        option("cotton", 20000, 0.7, 85_000, 4000, low=0.4),
        option("maize", 2500, 5.0, 70_000, 2600, low=4.6),
        option("sugarcane", 450, 60.0, 140_000, 8000),
    ]


def check_constraints(result, options, acres, capital, water, share):
    assert result["status"] == "optimal"
    rows = {r["crop"]: r for r in result["allocation"]}
    by_crop = {o.crop: o for o in options}
    total = sum(r["acres"] for r in rows.values())
    assert total <= acres + 1e-6
    assert sum(r["acres"] * by_crop[c].cost_pkr_per_acre for c, r in rows.items()) <= capital + 1e-3
    assert sum(r["acres"] * by_crop[c].water_m3_per_acre for c, r in rows.items()) <= water + 1e-3
    for c, r in rows.items():
        o = by_crop[c]
        assert r["acres"] >= o.min_acres - 1e-6
        if o.max_acres is not None:
            assert r["acres"] <= o.max_acres + 1e-6
        if share < 1 and len(options) > 1:
            assert r["acres"] <= share * acres + 1e-6
        assert abs(r["acres"] * 2 - round(r["acres"] * 2)) < 1e-6  # 0.5-acre steps


@pytest.mark.parametrize("seed", range(30))
def test_constraints_respected_on_random_problems(seed):
    rng = np.random.default_rng(seed)
    options = kharif()
    options[int(rng.integers(4))].max_acres = float(rng.integers(1, 10))
    acres = float(rng.integers(2, 60))
    capital = float(rng.uniform(5e4, 5e6))
    water = float(rng.uniform(3e3, 3e5))
    share = float(rng.choice([0.4, 0.6, 1.0]))
    result = optimise(options, acres, capital, water, float(rng.random()), share)
    check_constraints(result, options, acres, capital, water, share)


@pytest.mark.parametrize("risk", [0.0, 0.5, 1.0])
def test_matches_brute_force(risk):
    options = kharif()
    acres, capital, water, share = 4.0, 320_000.0, 14_000.0, 0.75
    steps = [i * 0.5 for i in range(int(acres * 2) + 1)]
    best = 0.0
    for combo in itertools.product(steps, repeat=len(options)):
        if (sum(combo) > acres or max(combo) > share * acres
                or sum(a * o.cost_pkr_per_acre for a, o in zip(combo, options)) > capital
                or sum(a * o.water_m3_per_acre for a, o in zip(combo, options)) > water):
            continue
        best = max(best, sum(a * o.margin(o.blended_yield(risk)) for a, o in zip(combo, options)))
    result = optimise(options, acres, capital, water, risk, share)
    assert result["totals"]["expected_profit_pkr"] == pytest.approx(best, abs=20)


def test_risk_aversion_changes_objective_towards_low_yield():
    safe = option("maize", 2500, 4.0, 60_000, 2000, low=3.9, high=4.1)
    risky = option("cotton", 20000, 0.9, 60_000, 2000, low=0.35, high=1.4)
    neutral = optimise([safe, risky], 10, 1e7, 1e7, 0.0, 1.0)
    averse = optimise([safe, risky], 10, 1e7, 1e7, 1.0, 1.0)
    assert neutral["allocation"][0]["crop"] == "cotton"
    assert averse["allocation"][0]["crop"] == "maize"
    assert averse["totals"]["expected_profit_pkr"] == averse["totals"]["profit_low_pkr"]
    assert neutral["totals"]["profit_low_pkr"] <= neutral["totals"]["profit_median_pkr"] <= \
        neutral["totals"]["profit_high_pkr"]


def test_binding_constraints_and_shadow_prices():
    result = optimise(kharif(), 100, 750_000, 1e7, 0.0, 1.0)
    cons = {c["name"]: c for c in result["constraints"]}
    assert cons["capital"]["binding"] and not cons["land"]["binding"] and not cons["water"]["binding"]
    assert cons["capital"]["shadow_price"] > 0
    assert cons["water"]["shadow_price"] == pytest.approx(0)


def test_unprofitable_crops_are_not_planted():
    result = optimise([option("rice", 10, 2.0, 80_000, 1000)], 5, 1e7, 1e7)
    assert result["totals"]["acres_used"] == 0 and result["totals"]["expected_profit_pkr"] == 0


def test_minimum_is_honoured_even_if_unprofitable():
    result = optimise([option("rice", 10, 2.0, 80_000, 1000, min_acres=2), kharif()[2]], 10, 1e7, 1e7)
    assert next(r for r in result["allocation"] if r["crop"] == "rice")["acres"] == pytest.approx(2)


def test_infeasible_minimum_is_explained():
    options = kharif()
    options[0].min_acres = 5
    result = optimise(options, 10, 1000, 1e7)
    assert result["status"] == "infeasible" and "capital" in result["message"]


def test_single_crop_relaxes_diversity():
    result = optimise([kharif()[0]], 10, 1e7, 1e7, 0.0, 0.5)
    assert result["totals"]["acres_used"] == 10 and result["notes"]


@pytest.mark.parametrize("kwargs", [
    dict(total_acres=0), dict(capital_pkr=-1), dict(risk_aversion=2), dict(max_crop_share=0),
])
def test_invalid_input(kwargs):
    args = dict(total_acres=10, capital_pkr=1e6, water_m3=1e5, risk_aversion=0.0, max_crop_share=0.6)
    args.update(kwargs)
    with pytest.raises(AllocationError):
        optimise(kharif(), **args)


def test_vegetables_are_planned_at_the_cost_sheet_price_not_todays_quote():
    from datetime import datetime

    import pandas as pd

    from agrioptima_ml import config as C
    from agrioptima_ml.allocation.economics import build_options

    mandis = pd.DataFrame(dict(name=["M"], district=["Faisalabad"]))
    prices = pd.DataFrame(dict(mandi=["M", "M"], crop=["tomato", "wheat"], price_pkr_per_40kg=[9000.0, 5000.0],
                               date=pd.to_datetime(["2026-11-29"] * 2), is_synthetic=[False, False]))
    options, _ = build_options("rabi", "Faisalabad", lambda crop: dict(low=2.5, median=3.0, high=3.5), prices,
                               mandis, datetime(2026, 11, 30), include_vegetables=True)
    by_crop = {o.crop: o for o in options}
    assert by_crop["wheat"].price_pkr_per_40kg == 5000.0  # grains: today's mandi average
    tomato = by_crop["tomato"]
    assert tomato.price_pkr_per_40kg == C.CROP_ECONOMICS["tomato"]["price_pkr_per_40kg"]
    assert "9,000" in tomato.price_source  # today's quote is still reported
