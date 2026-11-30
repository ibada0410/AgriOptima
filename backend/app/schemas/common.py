"""Shared schema pieces and meta endpoints."""
from __future__ import annotations

from typing import Any

from pydantic import BaseModel, ConfigDict, Field


def example(value: dict, **extra) -> ConfigDict:
    """Model config that publishes an OpenAPI example."""
    return ConfigDict(json_schema_extra={"examples": [value]}, **extra)


class Location(BaseModel):
    model_config = example({"lat": 31.418, "lon": 73.079})
    lat: float = Field(ge=-90, le=90)
    lon: float = Field(ge=-180, le=180)


class ErrorBody(BaseModel):
    model_config = example({"code": "validation_error", "message": "crop: Field required",
                            "details": [{"field": "crop", "message": "Field required"}],
                            "request_id": "9f2c1a7b3d4e"})
    code: str
    message: str
    details: Any = None
    request_id: str | None = None


class ErrorResponse(BaseModel):
    model_config = example({"error": {"code": "not_found", "message": "Farm not found.", "details": None,
                                      "request_id": "9f2c1a7b3d4e"}})
    error: ErrorBody


class ModelInfo(BaseModel):
    model_config = example({"name": "yield:wheat", "loaded": True, "version": "3f9a0c21b7de",
                            "detail": "xgboost"})
    name: str
    loaded: bool
    version: str | None = None
    detail: str | None = None


class HealthResponse(BaseModel):
    model_config = example({
        "status": "ok", "api_version": "1.0.0", "database": True,
        "models": [{"name": "kriging", "loaded": True, "version": "a1b2c3d4e5f6", "detail": "70 samples"}],
        "missing": [], "synthetic": {"weather": True, "yields": True, "soil": True, "prices": True,
                                     "mandis": True, "road_graph": False, "road_roughness": True}})
    status: str
    api_version: str
    database: bool
    models: list[ModelInfo]
    missing: list[str]
    synthetic: dict[str, bool]


class DistrictOut(BaseModel):
    model_config = example({"name": "Faisalabad", "name_ur": "فیصل آباد", "lat": 31.4504, "lon": 73.135},
                           from_attributes=True)
    name: str
    name_ur: str
    lat: float
    lon: float


class CropOut(BaseModel):
    model_config = example({"crop": "wheat", "label_en": "Wheat", "label_ur": "گندم", "season": "rabi",
                            "has_yield_model": True, "perishable": False, "cost_pkr_per_acre": 60000,
                            "water_m3_per_acre": 2225.8})
    crop: str
    label_en: str
    label_ur: str
    season: str | None
    has_yield_model: bool
    perishable: bool
    cost_pkr_per_acre: float | None = None
    water_m3_per_acre: float | None = None


class MandiOut(BaseModel):
    model_config = example({"name": "Ghalla Mandi Faisalabad", "district": "Faisalabad", "lat": 31.418,
                            "lon": 73.08, "crops_accepted": ["wheat", "rice"], "coords_approximate": True,
                            "is_synthetic": True})
    name: str
    district: str
    lat: float
    lon: float
    crops_accepted: list[str]
    coords_approximate: bool
    is_synthetic: bool


class Weights(BaseModel):
    model_config = example({"alpha": 1.0, "beta": 30.0, "gamma": 0.5, "delta": 10.0})
    alpha: float = Field(ge=0, le=1e6, description="Weight per km")
    beta: float = Field(ge=0, le=1e6, description="Weight per hour")
    gamma: float = Field(ge=0, le=1e6, description="Weight per rough-km (length × roughness)")
    delta: float = Field(ge=0, le=1e6, description="Weight per percent of produce value lost")


class PresetOut(BaseModel):
    model_config = example({"name": "freshest", "weights": {"alpha": 0, "beta": 0.001, "gamma": 0, "delta": 1}})
    name: str
    weights: Weights
