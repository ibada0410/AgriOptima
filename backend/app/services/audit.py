"""prediction_log writer: inputs, outputs and model version, for auditability."""
from __future__ import annotations

import logging

from fastapi.encoders import jsonable_encoder
from sqlalchemy.orm import Session

from ..models import PredictionLog

log = logging.getLogger("agrioptima.api")


def _compact(value):
    """Route geometries are large and reproducible: keep only their size."""
    if isinstance(value, dict):
        if value.get("type") == "LineString" and "coordinates" in value:
            return {"type": "LineString", "points": len(value["coordinates"])}
        return {k: _compact(v) for k, v in value.items()}
    if isinstance(value, list):
        return [_compact(v) for v in value]
    return value


def record(session: Session, request_id: str, endpoint: str, inputs, outputs: dict) -> None:
    try:
        session.add(PredictionLog(
            request_id=request_id, endpoint=endpoint, model_version=str(outputs.get("model_version", ""))[:160],
            inputs=jsonable_encoder(inputs), outputs=_compact(jsonable_encoder(outputs))))
        session.commit()
    except Exception:  # logging must never break the prediction itself
        session.rollback()
        log.exception("Could not write prediction_log for %s", endpoint)
