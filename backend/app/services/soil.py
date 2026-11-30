"""Kriged soil values with uncertainty and plain-language interpretation.

The class thresholds are simple rules of thumb (ASSUMPTION), not laboratory advice.
"""
from __future__ import annotations

from functools import lru_cache

import numpy as np
from scipy.spatial import Delaunay

from agrioptima_ml import config as C
from agrioptima_ml.i18n import tr
from agrioptima_ml.kriging import interpolate, interpolate_points, sampled_area_check
from agrioptima_ml.logistics.perishability import nearest_district

from ..core.errors import InvalidInput
from .model_registry import ModelRegistry

MAX_DISTRICT_KM = 200.0

# (upper bound, category); the sentence for a category is "soil.<target>.<category>" in i18n
CLASSES = {
    "ph": [(6.5, "acidic"), (7.5, "neutral"), (8.5, "slightly_alkaline"), (99, "strongly_alkaline")],
    "nitrogen_pct": [(0.04, "low"), (0.07, "medium"), (99, "high")],
    "moisture_pct": [(15, "dry"), (22, "moderate"), (999, "moist")],
}
UNITS = {"ph": "", "nitrogen_pct": "%", "moisture_pct": "%"}


def classify(target: str, value: float) -> tuple[str, str]:
    category = next((name for upper, name in CLASSES[target] if value < upper), CLASSES[target][-1][1])
    return category, tr(f"soil.{target}.{category}")


def locate(lat: float, lon: float) -> tuple[str, float]:
    district, km = nearest_district(lat, lon)
    if km > MAX_DISTRICT_KM:
        raise InvalidInput(tr("soil.too_far", km=f"{km:.0f}"))
    return district, km


class SoilService:
    def __init__(self, registry: ModelRegistry):
        self.registry = registry
        self._grid = lru_cache(maxsize=32)(self._compute_grid)

    def at(self, lat: float, lon: float) -> dict:
        bundle = self.registry.require("kriging")
        district, km = locate(lat, lon)
        values = {}
        for target, v in interpolate(bundle, lat, lon).items():
            category, text = classify(target, v["value"])
            values[target] = dict(value=round(v["value"], 4), std=round(v["std"], 4), unit=UNITS[target],
                                  category=category, interpretation=text)
        area = sampled_area_check(bundle, lat, lon)
        warnings = []
        if area["outside_sampled_area"]:
            warnings.append(tr("soil.outside"))
        return dict(lat=lat, lon=lon, nearest_district=district, distance_to_district_km=round(km, 2),
                    values=values, outside_sampled_area=area["outside_sampled_area"],
                    nearest_sample_km=round(area["nearest_sample_km"], 2), warnings=warnings,
                    synthetic={"soil": bool(bundle["synthetic"])}, model_version=bundle["model_version"])

    def grid(self, res: int) -> dict:
        return self._grid(res)

    def _compute_grid(self, res: int) -> dict:
        """Cell-centre values on a res x res grid over the Punjab bounding box (cached)."""
        bundle = self.registry.require("kriging")
        (la0, la1), (lo0, lo1) = C.BBOX["lat"], C.BBOX["lon"]
        lat_step, lon_step = (la1 - la0) / res, (lo1 - lo0) / res
        lats = la0 + lat_step * (np.arange(res) + 0.5)
        lons = lo0 + lon_step * (np.arange(res) + 0.5)
        glat, glon = (a.ravel() for a in np.meshgrid(lats, lons, indexing="ij"))
        frame = interpolate_points(bundle, glat, glon)
        hull = Delaunay(np.asarray(bundle["sample_points"], dtype=float))
        frame["lat"], frame["lon"] = glat, glon
        frame["inside_sampled_area"] = hull.find_simplex(np.c_[glat, glon]) >= 0
        return dict(res=res, lat_step=lat_step, lon_step=lon_step, frame=frame,
                    synthetic=bool(bundle["synthetic"]))
