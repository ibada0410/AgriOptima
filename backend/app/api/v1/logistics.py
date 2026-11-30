from fastapi import APIRouter, Request

from ...schemas.logistics import RecommendRequest, RecommendResponse, RouteRequest, RouteResponse
from ...services import audit
from ...services.routing import RoutingService
from ..deps import Db, Market, Registry

router = APIRouter(prefix="/logistics", tags=["logistics"])


@router.post("/route", response_model=RouteResponse, summary="Route with Dijkstra, A* or Pareto search")
def route(body: RouteRequest, request: Request, registry: Registry, market: Market, db: Db):
    out = RoutingService(registry, market).route(body)
    audit.record(db, request.state.request_id, "logistics/route", body, out)
    return out


@router.post("/recommend-mandi", response_model=RecommendResponse,
             summary="Top mandis by expected net revenue, with routes")
def recommend(body: RecommendRequest, request: Request, registry: Registry, market: Market, db: Db):
    out = RoutingService(registry, market).recommend(body)
    audit.record(db, request.state.request_id, "logistics/recommend-mandi", body, out)
    return out
