from typing import Annotated

from fastapi import APIRouter, Query

from agrioptima_ml import config as C

from ...schemas.agronomy import ModelCrop, SoilGridResponse, SoilResponse
from ..deps import Soil, Yields

router = APIRouter(prefix="/soil", tags=["soil"])


@router.get("", response_model=SoilResponse, summary="Kriged soil values at a point")
def soil_at(soil: Soil,
            lat: Annotated[float, Query(ge=-90, le=90, examples=[31.42])],
            lon: Annotated[float, Query(ge=-180, le=180, examples=[73.08])]):
    return soil.at(lat, lon)


@router.get("/grid", response_model=SoilGridResponse, response_model_exclude_none=False,
            summary="Coarse grid for the map heat layer (cached)")
def soil_grid(soil: Soil, yields: Yields,
              crop: Annotated[ModelCrop | None, Query(description="Add predicted yield for this crop")] = None,
              res: Annotated[int, Query(ge=4, le=40, description="Cells per side")] = 16):
    grid = soil.grid(res)
    frame = grid["frame"].copy()
    synthetic = {"soil": grid["synthetic"]}
    if crop:
        median, index, flags = yields.grid_predictions(crop, frame)
        frame["pred_yield_t_ha"], frame["suitability_index"] = median.round(4), index.round(4)
        synthetic = {k: bool(v) or synthetic.get(k, False) for k, v in flags.items()}
    return dict(crop=crop, res=res, bbox={k: list(v) for k, v in C.BBOX.items()},
                lat_step=grid["lat_step"], lon_step=grid["lon_step"],
                cells=frame.round(5).to_dict(orient="records"), synthetic=synthetic)
