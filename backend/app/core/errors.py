"""One error envelope for every failure:

{"error": {"code": "...", "message": "...", "details": ..., "request_id": "..."}}
"""
from __future__ import annotations

import logging

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException as StarletteHTTPException

from agrioptima_ml.allocation.milp import AllocationError
from agrioptima_ml.i18n import language, tr
from agrioptima_ml.logistics.routing import RoutingError

log = logging.getLogger("agrioptima.api")


class AppError(Exception):
    status_code = 400
    code = "bad_request"

    def __init__(self, message: str, details=None, headers: dict | None = None):
        super().__init__(message)
        self.message, self.details, self.headers = message, details, headers


class NotFound(AppError):
    status_code, code = 404, "not_found"


class Unauthorized(AppError):
    status_code, code = 401, "unauthorized"


class Forbidden(AppError):
    status_code, code = 403, "forbidden"


class Conflict(AppError):
    status_code, code = 409, "conflict"


class InvalidInput(AppError):
    status_code, code = 422, "invalid_input"


class RateLimited(AppError):
    status_code, code = 429, "rate_limited"


class ArtifactMissing(AppError):
    """A trained model or data file is not available."""

    status_code, code = 503, "artifact_missing"

    def __init__(self, name: str, reason: str = ""):
        super().__init__(tr("general.not_ready", name=name), details={"artifact": name, "reason": reason})


def envelope(request: Request, status: int, code: str, message: str, details=None, headers=None) -> JSONResponse:
    body = {"error": {"code": code, "message": message, "details": details,
                      "request_id": getattr(request.state, "request_id", None)}}
    return JSONResponse(body, status_code=status, headers=headers)


def register_error_handlers(app: FastAPI) -> None:
    @app.exception_handler(AppError)
    async def app_error(request: Request, exc: AppError):
        return envelope(request, exc.status_code, exc.code, exc.message, exc.details, exc.headers)

    @app.exception_handler(RoutingError)
    @app.exception_handler(AllocationError)
    async def domain_error(request: Request, exc: ValueError):
        return envelope(request, 422, "invalid_input", str(exc))

    @app.exception_handler(RequestValidationError)
    async def validation_error(request: Request, exc: RequestValidationError):
        details = [{"field": ".".join(str(p) for p in e["loc"][1:]) or str(e["loc"][0]), "message": e["msg"]}
                   for e in exc.errors()]
        if language() == "en":
            message = "; ".join(f"{d['field']}: {d['message']}" for d in details[:3])
        else:  # the library's own explanations are English only; name the fields instead
            message = tr("input.invalid", fields="، ".join(d["field"] for d in details[:3]))
        return envelope(request, 422, "validation_error", message, details)

    @app.exception_handler(StarletteHTTPException)
    async def http_error(request: Request, exc: StarletteHTTPException):
        code = {404: "not_found", 405: "method_not_allowed", 401: "unauthorized"}.get(exc.status_code, "http_error")
        detail = str(exc.detail)
        if language() != "en" and code in ("not_found", "method_not_allowed"):
            detail = tr(f"general.{code}")
        return envelope(request, exc.status_code, code, detail, headers=exc.headers)
