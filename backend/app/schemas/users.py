"""Auth, farm and saved-plan schemas."""
from __future__ import annotations

import json
from datetime import datetime

from pydantic import BaseModel, Field, field_validator

from .common import example


class RegisterRequest(BaseModel):
    model_config = example({"username": "demo_farmer", "password": "<choose-a-password>",
                            "display_name": "Demo Farmer"})
    username: str = Field(min_length=3, max_length=80, pattern=r"^[A-Za-z0-9_.+\-@]+$",
                          description="Letters, digits or a phone number such as +923001234567")
    password: str = Field(min_length=8, max_length=72)
    display_name: str = Field("", max_length=120)


class LoginRequest(BaseModel):
    model_config = example({"username": "demo_farmer", "password": "<your-password>"})
    username: str = Field(min_length=1, max_length=80)
    password: str = Field(min_length=1, max_length=200)


class UserOut(BaseModel):
    model_config = example({"id": 1, "username": "demo_farmer", "display_name": "Demo Farmer"},
                           from_attributes=True)
    id: int
    username: str
    display_name: str


class TokenResponse(BaseModel):
    model_config = example({"access_token": "<jwt>", "token_type": "bearer", "expires_in_minutes": 10080,
                            "user": {"id": 1, "username": "demo_farmer", "display_name": "Demo Farmer"}})
    access_token: str
    token_type: str = "bearer"
    expires_in_minutes: int
    user: UserOut


class FarmIn(BaseModel):
    model_config = example({"name": "Home field", "lat": 31.40, "lon": 73.20, "acreage": 12.5})
    name: str = Field(min_length=1, max_length=120)
    lat: float = Field(ge=-90, le=90)
    lon: float = Field(ge=-180, le=180)
    acreage: float = Field(gt=0, le=100000)

    @field_validator("name")
    @classmethod
    def _strip(cls, v: str) -> str:
        if not v.strip():
            raise ValueError("name must not be blank")
        return v.strip()


class FarmOut(BaseModel):
    model_config = example({"id": 1, "name": "Home field", "lat": 31.4, "lon": 73.2, "acreage": 12.5,
                            "nearest_district": "Faisalabad", "created_at": "2026-11-29T05:00:00Z"})
    id: int
    name: str
    lat: float
    lon: float
    acreage: float
    nearest_district: str
    created_at: datetime


class PlanIn(BaseModel):
    model_config = example({"title": "Kharif 2027", "farm_id": 1, "payload": {"status": "optimal"}})
    title: str = Field(min_length=1, max_length=160)
    farm_id: int | None = None
    payload: dict

    @field_validator("payload")
    @classmethod
    def _size(cls, v: dict) -> dict:
        if len(json.dumps(v)) > 100_000:
            raise ValueError("payload is too large (100 kB max)")
        return v


class PlanOut(BaseModel):
    model_config = example({"id": 1, "title": "Kharif 2027", "farm_id": 1, "payload": {},
                            "created_at": "2026-11-29T05:00:00Z"}, from_attributes=True)
    id: int
    title: str
    farm_id: int | None
    payload: dict
    created_at: datetime
