"""Version 1 routers."""
from fastapi import APIRouter, Depends

from ...core.ratelimit import rate_limit
from ...schemas.common import ErrorResponse
from . import auction, auth, farms, health, logistics, market, meta, plans, predict, soil

ERRORS = {code: {"model": ErrorResponse} for code in (422, 429, 503)}

router = APIRouter(prefix="/api/v1", dependencies=[Depends(rate_limit)], responses=ERRORS)
for module in (health, meta, soil, predict, logistics, market, auth, farms, plans, auction):
    router.include_router(module.router)
