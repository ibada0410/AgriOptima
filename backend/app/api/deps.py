"""FastAPI dependencies."""
from __future__ import annotations

from collections.abc import Iterator
from typing import Annotated

from fastapi import Depends, Request
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.orm import Session

from agrioptima_ml.i18n import tr

from ..core.errors import Unauthorized
from ..core.security import decode_token
from ..models import User
from ..services.market import MarketService
from ..services.model_registry import ModelRegistry
from ..services.soil import SoilService
from ..services.yields import YieldService

bearer = HTTPBearer(auto_error=False, description="JWT from /auth/login")


def get_db(request: Request) -> Iterator[Session]:
    with request.app.state.session_factory() as session:
        yield session


def get_registry(request: Request) -> ModelRegistry:
    return request.app.state.registry


def get_soil(request: Request) -> SoilService:
    return request.app.state.soil_service


def get_yields(request: Request) -> YieldService:
    return request.app.state.yield_service


Db = Annotated[Session, Depends(get_db)]
Registry = Annotated[ModelRegistry, Depends(get_registry)]
Soil = Annotated[SoilService, Depends(get_soil)]
Yields = Annotated[YieldService, Depends(get_yields)]


def get_market(db: Db) -> MarketService:
    return MarketService(db)


Market = Annotated[MarketService, Depends(get_market)]


def current_user(request: Request, db: Db,
                 credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(bearer)]) -> User:
    challenge = {"WWW-Authenticate": "Bearer"}
    if credentials is None:
        raise Unauthorized(tr("auth.login_required"), headers=challenge)
    user_id = decode_token(credentials.credentials, request.app.state.jwt_secret)
    user = db.get(User, user_id)
    if user is None:
        raise Unauthorized(tr("auth.account_gone"), headers=challenge)
    return user


CurrentUser = Annotated[User, Depends(current_user)]
