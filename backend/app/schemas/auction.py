"""Digital mandi (auction and simulated escrow) schemas."""
from __future__ import annotations

from datetime import datetime
from typing import Literal

from pydantic import BaseModel, Field, field_validator

from agrioptima_ml import config as C

from .common import example

EscrowAction = Literal["fund", "cancel", "deliver", "confirm", "dispute", "release", "refund"]


class ListingIn(BaseModel):
    model_config = example({"crop": "wheat", "quantity_kg": 4000, "reserve_pkr_per_40kg": 3800,
                            "district": "Faisalabad", "note": "Cleaned and bagged", "duration_hours": 48})
    crop: str
    quantity_kg: float = Field(gt=0, le=10_000_000, allow_inf_nan=False)
    reserve_pkr_per_40kg: float = Field(gt=0, le=10_000_000, allow_inf_nan=False)
    district: str = Field(min_length=1, max_length=80)
    note: str = Field("", max_length=500)
    duration_hours: int = Field(48, ge=1, le=336)

    @field_validator("crop")
    @classmethod
    def _crop(cls, v: str) -> str:
        v = v.lower().strip()
        if v not in C.ALL_CROPS:
            raise ValueError(f"unknown crop; choose from {C.ALL_CROPS}")
        return v

    @field_validator("district")
    @classmethod
    def _district(cls, v: str) -> str:
        match = next((d for d in C.DISTRICTS if d.lower() == v.strip().lower()), None)
        if match is None:
            raise ValueError(f"unknown district; choose from {C.DISTRICTS}")
        return match


class BidIn(BaseModel):
    model_config = example({"price_pkr_per_40kg": 3900})
    price_pkr_per_40kg: float = Field(gt=0, le=10_000_000, allow_inf_nan=False)


class BidOut(BaseModel):
    model_config = example({"price_pkr_per_40kg": 3900, "bidder": "You", "mine": True,
                            "created_at": "2026-11-29T05:00:00Z"})
    price_pkr_per_40kg: float
    bidder: str | None = Field(description="Shown to the seller and to the bidder only")
    mine: bool
    created_at: datetime


class EscrowEventOut(BaseModel):
    model_config = example({"action": "fund", "by": "buyer", "to_status": "funded",
                            "created_at": "2026-11-29T05:00:00Z"})
    action: str
    by: Literal["buyer", "seller"]
    to_status: str
    created_at: datetime


class EscrowOut(BaseModel):
    model_config = example({
        "id": 1, "listing_id": 1, "crop": "wheat", "quantity_kg": 4000, "amount_pkr": 390000,
        "status": "awaiting_payment", "role": "buyer", "counterparty": "Demo Farmer",
        "actions": ["fund", "cancel"], "events": [], "simulated": True,
        "notice": "Practice only: no money is held or moved.", "updated_at": "2026-11-29T05:00:00Z"})
    id: int
    listing_id: int
    crop: str
    quantity_kg: float
    amount_pkr: float
    status: str
    role: Literal["buyer", "seller"]
    counterparty: str
    actions: list[EscrowAction]
    events: list[EscrowEventOut]
    simulated: bool = True
    notice: str
    updated_at: datetime


class ListingOut(BaseModel):
    model_config = example({
        "id": 1, "crop": "wheat", "quantity_kg": 4000, "reserve_pkr_per_40kg": 3800, "district": "Faisalabad",
        "note": "", "status": "open", "seller": "Demo Farmer", "mine": False, "best_bid_pkr_per_40kg": 3900,
        "minimum_next_bid_pkr_per_40kg": 3910, "bid_count": 1, "bids": [], "escrow_id": None,
        "ends_at": "2026-12-01T05:00:00Z", "created_at": "2026-11-29T05:00:00Z"})
    id: int
    crop: str
    quantity_kg: float
    reserve_pkr_per_40kg: float
    district: str
    note: str
    status: Literal["open", "awarded", "expired", "cancelled"]
    seller: str
    mine: bool
    best_bid_pkr_per_40kg: float | None
    minimum_next_bid_pkr_per_40kg: float
    bid_count: int
    bids: list[BidOut]
    escrow_id: int | None = Field(description="Set for the seller and the winning buyer only")
    ends_at: datetime
    created_at: datetime


class EscrowActionIn(BaseModel):
    model_config = example({"action": "fund"})
    action: EscrowAction
