"""Saved farms (each user sees only their own)."""
from fastapi import APIRouter, Response
from sqlalchemy import select

from agrioptima_ml.i18n import tr
from agrioptima_ml.logistics.perishability import nearest_district

from ...core.errors import NotFound
from ...models import Farm
from ...schemas.users import FarmIn, FarmOut
from ...services.soil import locate
from ..deps import CurrentUser, Db

router = APIRouter(prefix="/farms", tags=["farms"])


def _out(farm: Farm) -> FarmOut:
    return FarmOut(id=farm.id, name=farm.name, lat=farm.lat, lon=farm.lon, acreage=farm.acreage,
                   nearest_district=nearest_district(farm.lat, farm.lon)[0], created_at=farm.created_at)


def _own(db: Db, user, farm_id: int) -> Farm:
    farm = db.get(Farm, farm_id)
    if farm is None or farm.user_id != user.id:
        raise NotFound(tr("farm.not_found"))
    return farm


@router.get("", response_model=list[FarmOut], summary="My farms")
def list_farms(user: CurrentUser, db: Db):
    rows = db.scalars(select(Farm).where(Farm.user_id == user.id).order_by(Farm.id))
    return [_out(f) for f in rows]


@router.post("", response_model=FarmOut, status_code=201, summary="Save a farm")
def create_farm(body: FarmIn, user: CurrentUser, db: Db):
    locate(body.lat, body.lon)  # rejects points far outside Punjab
    farm = Farm(user_id=user.id, **body.model_dump())
    db.add(farm)
    db.commit()
    return _out(farm)


@router.get("/{farm_id}", response_model=FarmOut, summary="One farm")
def get_farm(farm_id: int, user: CurrentUser, db: Db):
    return _out(_own(db, user, farm_id))


@router.put("/{farm_id}", response_model=FarmOut, summary="Update a farm")
def update_farm(farm_id: int, body: FarmIn, user: CurrentUser, db: Db):
    farm = _own(db, user, farm_id)
    locate(body.lat, body.lon)
    for key, value in body.model_dump().items():
        setattr(farm, key, value)
    db.commit()
    return _out(farm)


@router.delete("/{farm_id}", status_code=204, summary="Delete a farm")
def delete_farm(farm_id: int, user: CurrentUser, db: Db):
    db.delete(_own(db, user, farm_id))
    db.commit()
    return Response(status_code=204)
