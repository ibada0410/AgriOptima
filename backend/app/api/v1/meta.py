from fastapi import APIRouter
from sqlalchemy import select

from agrioptima_ml import config as C

from ...core.errors import ArtifactMissing
from ...models import District
from ...schemas.common import CropOut, DistrictOut, MandiOut, PresetOut
from ..deps import Db, Market

router = APIRouter(prefix="/meta", tags=["lookup"])


@router.get("/districts", response_model=list[DistrictOut], summary="Supported districts")
def districts(db: Db):
    rows = list(db.scalars(select(District).order_by(District.name)))
    if not rows:
        raise ArtifactMissing("districts", "database not seeded; run `make seed`")
    return rows


@router.get("/crops", response_model=list[CropOut], summary="Crops, seasons and assumed costs")
def crops():
    out = []
    for crop in C.ALL_CROPS:
        econ = C.CROP_ECONOMICS.get(crop, {})
        out.append(CropOut(
            crop=crop, label_en=C.CROP_LABELS[crop]["en"], label_ur=C.CROP_LABELS[crop]["ur"],
            season=C.CROP_SEASON.get(crop), has_yield_model=crop in C.MODEL_CROPS,
            perishable=C.PERISHABILITY[crop]["k_ref"] >= 0.0004,
            cost_pkr_per_acre=econ.get("cost_pkr_per_acre"), water_m3_per_acre=econ.get("water_m3_per_acre")))
    return out


@router.get("/mandis", response_model=list[MandiOut], summary="Wholesale markets")
def mandis(market: Market):
    return [MandiOut(name=m.name, district=m.district, lat=m.lat, lon=m.lon,
                     crops_accepted=m.crops_accepted.split(";"), coords_approximate=m.coords_approximate,
                     is_synthetic=m.is_synthetic) for m in market.mandis()]


@router.get("/presets", response_model=list[PresetOut], summary="Route weight presets")
def presets():
    return [PresetOut(name=n, weights=w) for n, w in C.WEIGHT_PRESETS.items()]
