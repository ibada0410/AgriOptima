"""Request logging middleware. Bodies and credentials are never logged."""
from __future__ import annotations

import logging
import time
import uuid

from fastapi import Request
from starlette.middleware.base import BaseHTTPMiddleware

from .errors import envelope

log = logging.getLogger("agrioptima.api")


def setup_logging(level: str) -> None:
    logging.basicConfig(level=level.upper(), format="%(asctime)s %(levelname)s %(name)s: %(message)s")


class RequestLogMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request: Request, call_next):
        request.state.request_id = uuid.uuid4().hex[:12]
        started = time.perf_counter()
        try:
            response = await call_next(request)
        except Exception:  # unexpected failure: log it, never leak internals
            log.exception("%s %s failed [%s]", request.method, request.url.path, request.state.request_id)
            response = envelope(request, 500, "internal_error", "Something went wrong on the server.")
        elapsed = 1000 * (time.perf_counter() - started)
        response.headers["X-Request-ID"] = request.state.request_id
        log.info("%s %s -> %d in %.1f ms [%s]", request.method, request.url.path, response.status_code,
                 elapsed, request.state.request_id)
        return response
