from fastapi import APIRouter
from sqlalchemy import select

from ...models import Mandi, MandiPrice
from ...schemas.common import HealthResponse
from ..deps import Db, Registry

router = APIRouter(tags=["health"])


@router.get("/health", response_model=HealthResponse, summary="Service status, models and synthetic flags")
def health(db: Db, registry: Registry):
    database, flags = True, registry.synthetic_flags()
    try:
        flags["prices"] = db.scalar(select(MandiPrice.id).where(MandiPrice.is_synthetic).limit(1)) is not None
        flags["mandis"] = db.scalar(select(Mandi.id).where(Mandi.is_synthetic).limit(1)) is not None
    except Exception:
        database = False
    models = registry.info()
    missing = sorted(registry.errors)
    return dict(status="ok" if database and not missing else "degraded", api_version="1.0.0",
                database=database, models=models, missing=missing, synthetic=flags)
