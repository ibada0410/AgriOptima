"""Answer in the language the client asks for (`Accept-Language: ur` or `en`)."""
from __future__ import annotations

from agrioptima_ml.i18n import LANG, parse_accept_language


class LanguageMiddleware:
    """Plain ASGI middleware, so the context variable is visible to the endpoint's thread."""

    def __init__(self, app):
        self.app = app

    async def __call__(self, scope, receive, send):
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return
        header = dict(scope["headers"]).get(b"accept-language", b"").decode("latin-1")
        lang = parse_accept_language(header)

        async def send_with_language(message):
            if message["type"] == "http.response.start":
                message.setdefault("headers", [])
                message["headers"] = [*message["headers"], (b"content-language", lang.encode())]
            await send(message)

        token = LANG.set(lang)
        try:
            await self.app(scope, receive, send_with_language)
        finally:
            LANG.reset(token)
