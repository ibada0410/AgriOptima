"""Password hashing and JWT handling."""
from __future__ import annotations

from datetime import UTC, datetime, timedelta

import bcrypt
import jwt

from agrioptima_ml.i18n import tr

from .errors import Unauthorized

ALGORITHM = "HS256"
MAX_PASSWORD_BYTES = 72  # bcrypt limit


def hash_password(password: str) -> str:
    return bcrypt.hashpw(password.encode()[:MAX_PASSWORD_BYTES], bcrypt.gensalt()).decode()


def verify_password(password: str, hashed: str) -> bool:
    return bcrypt.checkpw(password.encode()[:MAX_PASSWORD_BYTES], hashed.encode())


def create_token(user_id: int, secret: str, minutes: int) -> str:
    now = datetime.now(UTC)
    payload = {"sub": str(user_id), "iat": now, "exp": now + timedelta(minutes=minutes)}
    return jwt.encode(payload, secret, algorithm=ALGORITHM)


def decode_token(token: str, secret: str) -> int:
    try:
        payload = jwt.decode(token, secret, algorithms=[ALGORITHM], options={"require": ["exp", "sub"]})
        return int(payload["sub"])
    except (jwt.PyJWTError, ValueError) as exc:
        raise Unauthorized(tr("auth.session_expired"),
                           headers={"WWW-Authenticate": "Bearer"}) from exc
