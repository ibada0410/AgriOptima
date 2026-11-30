"""Saved planting plans."""
from fastapi import APIRouter, Response
from sqlalchemy import select

from agrioptima_ml.i18n import tr

from ...core.errors import NotFound
from ...models import Farm, SavedPlan
from ...schemas.users import PlanIn, PlanOut
from ..deps import CurrentUser, Db

router = APIRouter(prefix="/plans", tags=["plans"])


@router.get("", response_model=list[PlanOut], summary="My saved plans")
def list_plans(user: CurrentUser, db: Db):
    return list(db.scalars(select(SavedPlan).where(SavedPlan.user_id == user.id)
                           .order_by(SavedPlan.id.desc())))


@router.post("", response_model=PlanOut, status_code=201, summary="Save a plan")
def create_plan(body: PlanIn, user: CurrentUser, db: Db):
    if body.farm_id is not None:
        farm = db.get(Farm, body.farm_id)
        if farm is None or farm.user_id != user.id:
            raise NotFound(tr("farm.not_found"))
    plan = SavedPlan(user_id=user.id, **body.model_dump())
    db.add(plan)
    db.commit()
    return plan


@router.delete("/{plan_id}", status_code=204, summary="Delete a plan")
def delete_plan(plan_id: int, user: CurrentUser, db: Db):
    plan = db.get(SavedPlan, plan_id)
    if plan is None or plan.user_id != user.id:
        raise NotFound(tr("plan.not_found"))
    db.delete(plan)
    db.commit()
    return Response(status_code=204)
