"""Crop allocation as a bounded multi-choice knapsack MILP (PuLP + CBC).

Decision: x_c = acre_step * n_c acres of crop c (n_c integer), or continuous acres.
Maximise  sum_c x_c * (price_c * blended_yield_c - cost_c)
blended_yield = (1 - risk_aversion) * median + risk_aversion * low
subject to land, capital, water, season, diversity and per-crop min/max limits.
"""
from __future__ import annotations

import math
from dataclasses import dataclass

import pulp

from .. import config as C
from ..i18n import crop_name, tr
from ..utils import log

TOL = 1e-6


class AllocationError(ValueError):
    """Invalid optimiser input."""


@dataclass
class CropOption:
    crop: str
    price_pkr_per_40kg: float
    yield_low: float  # t/ha
    yield_median: float
    yield_high: float
    cost_pkr_per_acre: float
    water_m3_per_acre: float
    yield_source: str = "model"
    price_source: str = "config"
    min_acres: float = 0.0
    max_acres: float | None = None

    def revenue_per_acre(self, yield_t_ha: float) -> float:
        maunds = C.t_ha_to_maund_acre(yield_t_ha)
        return maunds * self.price_pkr_per_40kg

    def margin(self, yield_t_ha: float) -> float:
        return self.revenue_per_acre(yield_t_ha) - self.cost_pkr_per_acre

    def blended_yield(self, risk_aversion: float) -> float:
        return (1 - risk_aversion) * self.yield_median + risk_aversion * self.yield_low


def _validate(options, total_acres, capital, water, risk_aversion, max_share, step):
    if not options:
        raise AllocationError(tr("plan.no_option"))
    for name, v in (("total_acres", total_acres), ("capital_pkr", capital), ("water_m3", water)):
        if not math.isfinite(v) or v < 0:
            raise AllocationError(tr("plan.negative", name=name))
    if total_acres <= 0:
        raise AllocationError(tr("plan.acres_zero"))
    if not 0 <= risk_aversion <= 1:
        raise AllocationError(tr("plan.risk"))
    if not 0 < max_share <= 1:
        raise AllocationError(tr("plan.share"))
    if step is not None and step <= 0:
        raise AllocationError(tr("plan.step"))
    if len({o.crop for o in options}) != len(options):
        raise AllocationError(tr("plan.duplicate"))
    for o in options:
        if o.min_acres < 0 or (o.max_acres is not None and o.max_acres < 0):
            raise AllocationError(tr("plan.minmax_negative", crop=crop_name(o.crop)))
        if o.max_acres is not None and o.min_acres > o.max_acres + TOL:
            raise AllocationError(tr("plan.min_over_max", crop=crop_name(o.crop)))


def _solve(options, limits, upper, risk_aversion, step):
    """Build and solve one model. step=None gives the continuous (LP) version."""
    prob = pulp.LpProblem("crop_allocation", pulp.LpMaximize)
    acres, variables = {}, {}
    for i, o in enumerate(options):
        lo, hi = o.min_acres, upper[o.crop]
        if step is None:
            v = pulp.LpVariable(f"x{i}", lowBound=lo, upBound=hi)
            acres[o.crop] = v
        else:
            v = pulp.LpVariable(f"n{i}", lowBound=math.ceil(lo / step - TOL),
                                upBound=math.floor(hi / step + TOL), cat="Integer")
            acres[o.crop] = step * v
        variables[o.crop] = v
    margins = {o.crop: o.margin(o.blended_yield(risk_aversion)) for o in options}
    # the tiny acreage penalty stops break-even crops being planted for nothing
    prob += pulp.lpSum((margins[o.crop] - 1e-3) * acres[o.crop] for o in options)
    prob += pulp.lpSum(acres[o.crop] for o in options) <= limits["land"], "land"
    prob += pulp.lpSum(o.cost_pkr_per_acre * acres[o.crop] for o in options) <= limits["capital"], "capital"
    prob += pulp.lpSum(o.water_m3_per_acre * acres[o.crop] for o in options) <= limits["water"], "water"
    prob.solve(pulp.PULP_CBC_CMD(msg=False, timeLimit=20))
    return prob, acres, variables


def _infeasibility_reason(options, limits, upper, step) -> str:
    unit = step or 0.0
    mins = {o.crop: (math.ceil(o.min_acres / unit - TOL) * unit if unit else o.min_acres) for o in options}
    for o in options:
        if mins[o.crop] > upper[o.crop] + TOL:
            return tr("plan.min_above_allowed", crop=crop_name(o.crop), minimum=f"{o.min_acres:g}",
                      allowed=f"{upper[o.crop]:g}")
    need = dict(
        land=sum(mins.values()),
        capital=sum(o.cost_pkr_per_acre * mins[o.crop] for o in options),
        water=sum(o.water_m3_per_acre * mins[o.crop] for o in options),
    )
    short = [tr(f"plan.need_{k}", need=f"{need[k]:,.0f}", have=f"{limits[k]:,.0f}")
             for k in need if need[k] > limits[k] + TOL]
    return tr("plan.min_need", items=tr("plan.and").join(short)) if short else tr("plan.no_solution")


def optimise(
    options: list[CropOption],
    total_acres: float,
    capital_pkr: float,
    water_m3: float,
    risk_aversion: float = 0.0,
    max_crop_share: float = C.DEFAULT_MAX_CROP_SHARE,
    acre_step: float | None = C.ACRE_STEP,
) -> dict:
    _validate(options, total_acres, capital_pkr, water_m3, risk_aversion, max_crop_share, acre_step)
    notes = []
    share = max_crop_share
    if len(options) == 1 and share < 1:
        share = 1.0
        notes.append(tr("plan.one_crop"))
    limits = dict(land=total_acres, capital=capital_pkr, water=water_m3)
    upper, cap_kind = {}, {}
    for o in options:
        bounds = [("land", total_acres), ("diversity", share * total_acres)]
        if o.max_acres is not None:
            bounds.append(("crop_max", o.max_acres))
        # on ties the more specific rule explains the cap better
        kind, value = min(bounds, key=lambda b: (b[1], {"crop_max": 0, "diversity": 1, "land": 2}[b[0]]))
        upper[o.crop], cap_kind[o.crop] = value, kind

    prob, acres, _ = _solve(options, limits, upper, risk_aversion, acre_step)
    bounds_ok = all(
        (math.ceil(o.min_acres / acre_step - TOL) <= math.floor(upper[o.crop] / acre_step + TOL))
        if acre_step else o.min_acres <= upper[o.crop] + TOL for o in options)
    if not bounds_ok or pulp.LpStatus[prob.status] != "Optimal":
        return dict(status="infeasible", message=_infeasibility_reason(options, limits, upper, acre_step),
                    allocation=[], totals=None, constraints=[], risk_aversion=risk_aversion, notes=notes)

    solution = {c: max(0.0, round(float(pulp.value(e)), 4)) for c, e in acres.items()}

    # Shadow prices come from the continuous relaxation (integer programs have no duals).
    relaxed, _, rvars = _solve(options, limits, upper, risk_aversion, None)
    duals, reduced = {}, {}
    if pulp.LpStatus[relaxed.status] == "Optimal":
        duals = {name: float(c.pi or 0.0) for name, c in relaxed.constraints.items()}
        reduced = {c: float(v.dj or 0.0) for c, v in rvars.items()}
    else:
        log.warning("LP relaxation not optimal; shadow prices unavailable")

    rows, used = [], dict(land=0.0, capital=0.0, water=0.0)
    totals = dict(profit_low=0.0, profit_median=0.0, profit_high=0.0, expected_profit=0.0, revenue_median=0.0)
    for o in options:
        a = solution[o.crop]
        used["land"] += a
        used["capital"] += a * o.cost_pkr_per_acre
        used["water"] += a * o.water_m3_per_acre
        profit = dict(
            profit_low=a * o.margin(o.yield_low), profit_median=a * o.margin(o.yield_median),
            profit_high=a * o.margin(o.yield_high),
            expected_profit=a * o.margin(o.blended_yield(risk_aversion)),
            revenue_median=a * o.revenue_per_acre(o.yield_median))
        for k, v in profit.items():
            totals[k] += v
        rows.append(dict(
            crop=o.crop, acres=a, share=round(a / total_acres, 4),
            cost_pkr=round(a * o.cost_pkr_per_acre), water_m3=round(a * o.water_m3_per_acre, 1),
            **{k: round(v) for k, v in profit.items()},
            yield_t_ha=dict(low=round(o.yield_low, 3), median=round(o.yield_median, 3),
                            high=round(o.yield_high, 3)),
            margin_per_acre_pkr=round(o.margin(o.blended_yield(risk_aversion))),
            price_pkr_per_40kg=round(o.price_pkr_per_40kg, 1), price_source=o.price_source,
            yield_source=o.yield_source))

    constraints = _explain(options, solution, limits, used, upper, cap_kind, risk_aversion,
                           acre_step, duals, reduced, share)
    if used["land"] < total_acres - TOL:
        notes.append(tr("plan.unplanted", acres=f"{total_acres - used['land']:g}"))
    return dict(
        status="optimal", message="",
        allocation=sorted(rows, key=lambda r: (-r["acres"], r["crop"])),
        totals=dict(
            acres_used=round(used["land"], 4), acres_idle=round(total_acres - used["land"], 4),
            capital_used_pkr=round(used["capital"]), water_used_m3=round(used["water"], 1),
            **{f"{k}_pkr": round(v) for k, v in totals.items()},
        ),
        constraints=constraints, risk_aversion=risk_aversion, notes=notes,
        solver=dict(name="CBC (PuLP)", acre_step=acre_step, shadow_price_source="LP relaxation"),
    )


def _explain(options, solution, limits, used, upper, cap_kind, risk_aversion, step, duals, reduced, share):
    """Which limits stop the farmer earning more, plus their shadow prices.

    A shared resource is binding if one more step of some still-profitable crop,
    below its own cap, would break it.
    """
    unit = step if step else 1e-4
    expandable = [o for o in options
                  if o.margin(o.blended_yield(risk_aversion)) > 0
                  and solution[o.crop] + unit <= upper[o.crop] + TOL]
    needs = dict(land=lambda o: unit, capital=lambda o: unit * o.cost_pkr_per_acre,
                 water=lambda o: unit * o.water_m3_per_acre)
    out = []
    units = dict(land="acres", capital="PKR", water="m3")
    for name in ("land", "capital", "water"):
        slack = limits[name] - used[name]
        binding = slack <= TOL or any(needs[name](o) > slack + TOL for o in expandable)
        out.append(dict(name=name, kind=name, crop=None, limit=round(limits[name], 2),
                        used=round(used[name], 2), slack=round(max(slack, 0.0), 2), unit=units[name],
                        binding=bool(binding), shadow_price=round(duals[name], 6) if name in duals else None))
    for o in options:
        a, c = solution[o.crop], o.crop
        profitable = o.margin(o.blended_yield(risk_aversion)) > 0
        at_cap = upper[c] - a < (step or TOL) - TOL
        if profitable and at_cap and cap_kind[c] != "land":
            limit = share * limits["land"] if cap_kind[c] == "diversity" else o.max_acres
            out.append(dict(name=f"{cap_kind[c]}:{c}", kind=cap_kind[c], crop=c, limit=round(limit, 2),
                            used=a, slack=round(max(limit - a, 0.0), 2), unit="acres", binding=True,
                            shadow_price=round(max(reduced[c], 0.0), 2) if c in reduced else None))
        if o.min_acres > 0 and a - o.min_acres < (step or TOL) - TOL:
            out.append(dict(name=f"crop_min:{c}", kind="crop_min", crop=c, limit=o.min_acres, used=a,
                            slack=round(a - o.min_acres, 2), unit="acres", binding=True,
                            shadow_price=round(min(reduced[c], 0.0), 2) if c in reduced else None))
    return out
