"""AgriOptima API application factory.

    uvicorn app.main:app --reload          (from the backend/ folder)
"""
from __future__ import annotations

import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .api.v1 import router as v1_router
from .core.config import Settings, get_settings
from .core.errors import register_error_handlers
from .core.language import LanguageMiddleware
from .core.logging import RequestLogMiddleware, setup_logging
from .core.ratelimit import RateLimiter
from .db.seed import seed
from .db.session import make_engine, make_session_factory, upgrade_database
from .services.model_registry import ModelRegistry
from .services.soil import SoilService
from .services.yields import YieldService

log = logging.getLogger("agrioptima.api")

DESCRIPTION = """
Decision support for farmers in Punjab, Pakistan: soil (kriging), yield forecasts, crop
allocation (MILP) and perishable-produce routing.

**Data warning:** every prediction payload carries a `synthetic` object. While any flag is
true the numbers are demonstrations, not real-world advice.
"""


def create_app(settings: Settings | None = None) -> FastAPI:
    settings = settings or get_settings()
    setup_logging(settings.log_level)

    @asynccontextmanager
    async def lifespan(app: FastAPI):
        app.state.jwt_secret = settings.resolve_jwt_secret()
        if settings.auto_migrate:
            upgrade_database(settings.db_url)
        engine = make_engine(settings.db_url)
        app.state.session_factory = make_session_factory(engine)
        if settings.auto_seed:
            try:
                with app.state.session_factory() as session:
                    seed(session, settings.paths)
            except Exception:  # bad data files must not stop the API from starting
                log.exception("Seeding failed; run `make seed` after fixing the data files")
        # artifacts are loaded exactly once
        registry = ModelRegistry(settings.paths).load()
        app.state.registry = registry
        app.state.soil_service = SoilService(registry)
        app.state.yield_service = YieldService(registry)
        yield
        engine.dispose()

    app = FastAPI(title="AgriOptima API", version="1.0.0", description=DESCRIPTION, lifespan=lifespan)
    app.state.settings = settings
    app.state.rate_limiter = RateLimiter(settings.rate_limit_per_minute)
    register_error_handlers(app)
    app.add_middleware(LanguageMiddleware)
    app.add_middleware(RequestLogMiddleware)
    # added last = outermost, so error responses also carry CORS headers
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origin_list,
        allow_origin_regex=None if settings.is_production else settings.cors_origin_regex,
        allow_methods=["GET", "POST", "PUT", "DELETE", "OPTIONS"],
        allow_headers=["Authorization", "Content-Type", "Accept-Language"],
        expose_headers=["X-Request-ID"],
    )
    app.include_router(v1_router)
    return app


app = create_app()
