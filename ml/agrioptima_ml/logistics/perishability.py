"""Per-crop value-decay model (assumed rates, see config.PERISHABILITY).

hazard per hour: k(T, roughness) = k_ref * q10^((T - 25)/10) * (1 + damage * roughness)
value lost:      1 - exp(-sum(k * hours))
The hazard is additive over road segments, so it can be used directly as an edge cost.
"""
from __future__ import annotations

import math
from datetime import datetime

import pandas as pd

from .. import config as C
from ..utils import haversine_km


def hazard_per_hour(crop: str, temp_c: float, roughness: float = 0.0) -> float:
    p = C.PERISHABILITY[crop]
    return p["k_ref"] * p["q10"] ** ((temp_c - C.T_REF_C) / 10.0) * (1.0 + p["damage"] * roughness)


def loss_fraction(hazard: float) -> float:
    return -math.expm1(-hazard)


def loss_after(crop: str, hours: float, temp_c: float, roughness: float = 0.0) -> float:
    return loss_fraction(hazard_per_hour(crop, temp_c, roughness) * hours)


def nearest_district(lat: float, lon: float) -> tuple[str, float]:
    best = min(C.DISTRICT_CENTROIDS.items(), key=lambda kv: haversine_km(lat, lon, *kv[1]))
    return best[0], float(haversine_km(lat, lon, *best[1]))


def diurnal_temperature(tmin: float, tmax: float, hour: float) -> float:
    """Sinusoidal day curve peaking at 15:00 (and lowest at 03:00)."""
    mean, amp = (tmax + tmin) / 2.0, (tmax - tmin) / 2.0
    return mean + amp * math.cos(2 * math.pi * (hour - 15.0) / 24.0)


def ambient_temperature(climatology: pd.DataFrame, lat: float, lon: float, when: datetime) -> float:
    """Typical temperature at the nearest district for that month and hour."""
    district, _ = nearest_district(lat, lon)
    row = climatology[(climatology.district == district) & (climatology.month == when.month)]
    if row.empty:
        return C.T_REF_C
    return diurnal_temperature(float(row.tmin.iloc[0]), float(row.tmax.iloc[0]),
                               when.hour + when.minute / 60.0)
