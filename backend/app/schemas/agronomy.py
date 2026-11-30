"""Soil, yield, suitability and allocation schemas."""
from __future__ import annotations

from datetime import date
from typing import Literal

from pydantic import BaseModel, Field, model_validator

from agrioptima_ml import config as C

from .common import Location, example

ModelCrop = Literal["wheat", "rice", "cotton", "maize", "sugarcane"]
Season = Literal["rabi", "kharif"]


class Place(BaseModel):
    """Either a district name or a lat/lon point."""

    district: str | None = Field(None, description="One of the 14 supported districts")
    lat: float | None = Field(None, ge=-90, le=90)
    lon: float | None = Field(None, ge=-180, le=180)

    @model_validator(mode="after")
    def _place(self):
        if (self.lat is None) != (self.lon is None):
            raise ValueError("lat and lon must be given together")
        if self.district is None and self.lat is None:
            raise ValueError("give a district or lat and lon")
        return self


# ---------- soil ----------


class SoilValue(BaseModel):
    model_config = example({"value": 8.21, "std": 0.11, "unit": "", "category": "slightly_alkaline",
                            "interpretation": "Slightly alkaline, which is common in Punjab."})
    value: float
    std: float = Field(description="Kriging standard deviation (uncertainty)")
    unit: str
    category: str = Field(description="Machine-readable class for localisation")
    interpretation: str


class SoilResponse(BaseModel):
    model_config = example({
        "lat": 31.42, "lon": 73.08, "nearest_district": "Faisalabad", "distance_to_district_km": 6.2,
        "values": {"ph": {"value": 8.3, "std": 0.09, "unit": "", "category": "slightly_alkaline",
                          "interpretation": "Slightly alkaline, which is common in Punjab."}},
        "outside_sampled_area": False, "nearest_sample_km": 18.4, "warnings": [],
        "synthetic": {"soil": True}, "model_version": "a1b2c3d4e5f6"}, protected_namespaces=())
    lat: float
    lon: float
    nearest_district: str
    distance_to_district_km: float
    values: dict[str, SoilValue]
    outside_sampled_area: bool
    nearest_sample_km: float
    warnings: list[str]
    synthetic: dict[str, bool]
    model_version: str


class GridCell(BaseModel):
    model_config = example({"lat": 31.0, "lon": 72.5, "ph": 8.2, "nitrogen_pct": 0.044, "moisture_pct": 19.5,
                            "ph_std": 0.12, "nitrogen_pct_std": 0.002, "moisture_pct_std": 1.0,
                            "inside_sampled_area": True, "pred_yield_t_ha": 3.1, "suitability_index": 1.04})
    lat: float
    lon: float
    ph: float
    nitrogen_pct: float
    moisture_pct: float
    ph_std: float
    nitrogen_pct_std: float
    moisture_pct_std: float
    inside_sampled_area: bool
    pred_yield_t_ha: float | None = None
    suitability_index: float | None = None


class SoilGridResponse(BaseModel):
    model_config = example({"crop": None, "res": 12, "bbox": {"lat": [28.0, 34.0], "lon": [69.8, 75.6]},
                            "lat_step": 0.5, "lon_step": 0.4833, "cells": [], "synthetic": {"soil": True}})
    crop: str | None
    res: int
    bbox: dict[str, list[float]]
    lat_step: float
    lon_step: float
    cells: list[GridCell]
    synthetic: dict[str, bool]


# ---------- yield ----------


class YieldRequest(Place):
    model_config = example({"crop": "wheat", "district": "Faisalabad", "year": 2023,
                            "weather_overrides": {"tmax_late": 36.0}})
    crop: ModelCrop
    year: int | None = Field(None, ge=2000, le=2100, description="Harvest year to forecast")
    climate_source: Literal["latest", "climatology"] = Field(
        "latest", description="Used when the requested year has no observed season")
    weather_overrides: dict[str, float] = Field(default_factory=dict, description="What-if climate values")

    @model_validator(mode="after")
    def _overrides(self):
        unknown = set(self.weather_overrides) - set(C.SEASON_FEATS)
        if unknown:
            raise ValueError(f"unknown weather_overrides {sorted(unknown)}; allowed: {C.SEASON_FEATS}")
        if any(not -1000 < v < 10000 for v in self.weather_overrides.values()):
            raise ValueError("weather_overrides values are out of range")
        return self


class Band(BaseModel):
    model_config = example({"low": 2.8, "median": 3.2, "high": 3.6})
    low: float
    median: float
    high: float


class Driver(BaseModel):
    model_config = example({"feature": "tmax_late", "label": "late-season heat", "unit": "°C", "value": 34.1,
                            "contribution_t_ha": -0.2, "text": "Late-season heat lowered yield by 0.20 t/ha"})
    feature: str
    label: str
    unit: str
    value: float
    contribution_t_ha: float
    text: str


class FeatureSource(BaseModel):
    model_config = example({"climate": "latest observed season (2022) for Faisalabad",
                            "soil": "kriging at the district centroid",
                            "lags": "Faisalabad yield history up to 2022"})
    climate: str
    soil: str
    lags: str


class YieldResponse(BaseModel):
    model_config = example({
        "crop": "wheat", "district": "Faisalabad", "year": 2023, "unit": "t/ha", "low": 2.9, "median": 3.3,
        "high": 3.7, "point": 3.28, "point_model": "xgboost",
        "maund_per_acre": {"low": 29.3, "median": 33.4, "high": 37.4}, "point_maund_per_acre": 33.2,
        "drivers": [{"feature": "lag3_mean", "label": "recent 3-year district yield", "unit": "t/ha",
                     "value": 3.2, "contribution_t_ha": 0.21,
                     "text": "Recent 3-year district yield raised yield by 0.21 t/ha"}],
        "base_value": 3.0, "features": {"tmean": 18.1},
        "feature_source": {"climate": "latest observed season (2022)", "soil": "kriging at district centroid",
                           "lags": "district history to 2022"},
        "overrides_applied": {}, "warnings": [], "interval": "calibrated 80% band",
        "synthetic": {"weather": True, "yields": True, "soil": True}, "model_version": "3f9a0c21b7de"},
        protected_namespaces=())
    crop: str
    district: str
    year: int
    unit: str = "t/ha"
    low: float
    median: float
    high: float
    point: float
    point_model: str
    maund_per_acre: Band
    point_maund_per_acre: float
    drivers: list[Driver]
    base_value: float
    features: dict[str, float]
    feature_source: FeatureSource
    overrides_applied: dict[str, float]
    warnings: list[str]
    interval: str
    synthetic: dict[str, bool]
    model_version: str


class CropSuitability(BaseModel):
    model_config = example({"crop": "wheat", "rank": 1, "suitability_index": 1.08, "rating": "good",
                            "season": "rabi", "yield_t_ha": {"low": 2.9, "median": 3.3, "high": 3.7},
                            "maund_per_acre": {"low": 29.3, "median": 33.4, "high": 37.4}})
    crop: str
    rank: int
    suitability_index: float
    rating: Literal["good", "typical", "weak"]
    season: str
    yield_t_ha: Band
    maund_per_acre: Band


class SuitabilityResponse(BaseModel):
    model_config = example({
        "district": "Faisalabad", "lat": None, "lon": None, "crops": [], "warnings": [],
        "definition": "Predicted median yield for recent test seasons divided by the crop's training mean.",
        "forecast_year": 2023, "synthetic": {"weather": True, "yields": True, "soil": True},
        "model_version": "wheat:3f9a0c21b7de"}, protected_namespaces=())
    district: str
    lat: float | None
    lon: float | None
    crops: list[CropSuitability]
    definition: str
    forecast_year: int
    warnings: list[str]
    synthetic: dict[str, bool]
    model_version: str


# ---------- allocation ----------


class AllocationRequest(Place):
    model_config = example({"district": "Faisalabad", "season": "kharif", "total_acres": 12,
                            "capital_pkr": 900000, "water_m3": 40000, "risk_aversion": 0.3,
                            "max_crop_share": 0.6, "acre_step": 0.5, "min_acres": {"maize": 1},
                            "max_acres": {"sugarcane": 3}, "include_vegetables": False})
    season: Season
    total_acres: float = Field(gt=0, le=10000)
    capital_pkr: float = Field(ge=0, le=1e12)
    water_m3: float = Field(ge=0, le=1e12)
    risk_aversion: float = Field(0.0, ge=0, le=1, description="0 = expected (median) profit, 1 = low-yield profit")
    max_crop_share: float = Field(C.DEFAULT_MAX_CROP_SHARE, gt=0, le=1)
    acre_step: float | None = Field(C.ACRE_STEP, gt=0, le=100, description="null = continuous acres")
    min_acres: dict[str, float] = Field(default_factory=dict)
    max_acres: dict[str, float] = Field(default_factory=dict)
    include_vegetables: bool = Field(False, description="Add potato/tomato using ASSUMED yields")
    plan_date: date | None = Field(None, description="Price reference date (default today)")

    @model_validator(mode="after")
    def _crops(self):
        for name in ("min_acres", "max_acres"):
            values = getattr(self, name)
            unknown = set(values) - set(C.CROP_SEASON)
            if unknown:
                raise ValueError(f"{name}: unknown crop(s) {sorted(unknown)}")
            if any(v < 0 for v in values.values()):
                raise ValueError(f"{name} must be non-negative")
        return self


class AllocationRow(BaseModel):
    model_config = example({"crop": "cotton", "acres": 7.0, "share": 0.58, "cost_pkr": 595000,
                            "water_m3": 28328.0, "revenue_median": 990000, "expected_profit": 350000,
                            "profit_low": 120000, "profit_median": 395000, "profit_high": 610000,
                            "margin_per_acre_pkr": 50000, "yield_t_ha": {"low": 0.6, "median": 0.7, "high": 0.8},
                            "price_pkr_per_40kg": 21000, "price_source": "mean of Faisalabad mandis",
                            "yield_source": "model"})
    crop: str
    acres: float
    share: float
    cost_pkr: float
    water_m3: float
    revenue_median: float
    expected_profit: float
    profit_low: float
    profit_median: float
    profit_high: float
    margin_per_acre_pkr: float
    yield_t_ha: Band
    price_pkr_per_40kg: float
    price_source: str
    yield_source: str


class AllocationTotals(BaseModel):
    model_config = example({"acres_used": 12, "acres_idle": 0, "capital_used_pkr": 890000,
                            "water_used_m3": 38000, "expected_profit_pkr": 520000, "profit_low_pkr": 210000,
                            "profit_median_pkr": 610000, "profit_high_pkr": 980000, "revenue_median_pkr": 1500000})
    acres_used: float
    acres_idle: float
    capital_used_pkr: float
    water_used_m3: float
    expected_profit_pkr: float
    profit_low_pkr: float
    profit_median_pkr: float
    profit_high_pkr: float
    revenue_median_pkr: float


class ConstraintOut(BaseModel):
    model_config = example({"name": "capital", "kind": "capital", "crop": None, "limit": 900000,
                            "used": 890000, "slack": 10000, "unit": "PKR", "binding": True,
                            "shadow_price": 0.42})
    name: str
    kind: str
    crop: str | None
    limit: float
    used: float
    slack: float
    unit: str
    binding: bool
    shadow_price: float | None = Field(description="Extra profit (PKR) per extra unit, from the LP relaxation")


class AllocationResponse(BaseModel):
    model_config = example({"status": "optimal", "message": "", "season": "kharif", "district": "Faisalabad",
                            "allocation": [], "totals": None, "constraints": [], "risk_aversion": 0.3,
                            "notes": [], "assumptions": ["Costs, water use and prices are assumptions."],
                            "synthetic": {"weather": True, "yields": True, "soil": True, "prices": True},
                            "model_version": "rice:aa11,cotton:bb22"}, protected_namespaces=())
    status: Literal["optimal", "infeasible"]
    message: str
    season: str
    district: str
    allocation: list[AllocationRow]
    totals: AllocationTotals | None
    constraints: list[ConstraintOut]
    risk_aversion: float
    notes: list[str]
    assumptions: list[str]
    synthetic: dict[str, bool]
    model_version: str


__all__ = [n for n in dir() if n[0].isupper()] + ["Location"]
