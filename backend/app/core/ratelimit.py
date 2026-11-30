"""Fixed-window, in-memory rate limiter.

Disabled by default (RATE_LIMIT_PER_MINUTE=0). For several API instances replace the
store with a shared one (for example Redis); the dependency interface stays the same.
"""
from __future__ import annotations

import threading
import time

from fastapi import Request

from agrioptima_ml.i18n import tr

from .errors import RateLimited


class RateLimiter:
    def __init__(self, per_minute: int):
        self.per_minute = per_minute
        self._hits: dict[tuple[str, int], int] = {}
        self._lock = threading.Lock()

    def check(self, key: str) -> None:
        if self.per_minute <= 0:
            return
        window = int(time.time() // 60)
        with self._lock:
            if len(self._hits) > 10_000:
                self._hits = {k: v for k, v in self._hits.items() if k[1] == window}
            count = self._hits.get((key, window), 0) + 1
            self._hits[key, window] = count
        if count > self.per_minute:
            retry = 60 - int(time.time() % 60)
            raise RateLimited(tr("general.rate_limited"), headers={"Retry-After": str(retry)})


def rate_limit(request: Request) -> None:
    client = request.client.host if request.client else "unknown"
    request.app.state.rate_limiter.check(client)
