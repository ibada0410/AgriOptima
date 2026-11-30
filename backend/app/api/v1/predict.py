"""Yield prediction, crop suitability and allocation."""
from typing import Annotated

from fastapi import APIRouter, Query, Request

from agrioptima_ml.i18n import tr

from ...schemas.agronomy import AllocationRequest, AllocationResponse, SuitabilityResponse, YieldRequest, YieldResponse
from ...services import audit
from ...services.allocation import AllocationService
from ...services.routing import now_pkt
from ..deps import Db, Market, Yields

router = APIRouter()


@router.post("/yield/predict", response_model=YieldResponse, tags=["yield"],
             summary="Low / median / high yield with the top SHAP drivers")
def predict_yield(body: YieldRequest, request: Request, yields: Yields, db: Db):
    where = yields.resolve(body.district, body.lat, body.lon)
    out = yields.forecast(body.crop, where, body.year, body.climate_source, body.weather_overrides)
    audit.record(db, request.state.request_id, "yield/predict", body, out)
    return out


@router.get("/suitability", response_model=SuitabilityResponse, tags=["yield"],
            summary="Crops ranked by suitability index")
def suitability(request: Request, yields: Yields, db: Db,
                district: Annotated[str | None, Query(examples=["Faisalabad"])] = None,
                lat: Annotated[float | None, Query(ge=-90, le=90)] = None,
                lon: Annotated[float | None, Query(ge=-180, le=180)] = None):
    from ...core.errors import InvalidInput

    if (lat is None) != (lon is None) or (district is None and lat is None):
        raise InvalidInput(tr("input.district_or_point"))
    out = yields.suitability(yields.resolve(district, lat, lon))
    audit.record(db, request.state.request_id, "suitability", {"district": district, "lat": lat, "lon": lon}, out)
    return out


@router.post("/allocation/optimize", response_model=AllocationResponse, tags=["allocation"],
             summary="Best crop areas under land, money and water limits (MILP)")
def optimize(body: AllocationRequest, request: Request, yields: Yields, market: Market, db: Db):
    out = AllocationService(yields, market).optimise(body, now_pkt())
    audit.record(db, request.state.request_id, "allocation/optimize", body, out)
    return out
