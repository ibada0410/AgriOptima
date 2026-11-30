from typing import Annotated

from fastapi import APIRouter, Query

from ...schemas.logistics import PricesResponse
from ..deps import Market

router = APIRouter(prefix="/market", tags=["market"])


@router.get("/prices", response_model=PricesResponse, summary="Mandi price history")
def prices(market: Market,
           crop: Annotated[str, Query(examples=["wheat"])],
           mandi: Annotated[str | None, Query(description="Mandi name (default: all)")] = None,
           days: Annotated[int, Query(ge=7, le=1500)] = 180):
    return market.history(crop, mandi, days)
