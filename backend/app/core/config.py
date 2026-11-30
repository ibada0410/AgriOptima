"""Settings, read from environment variables (and an optional .env file)."""
from __future__ import annotations

import logging
import secrets
from functools import lru_cache
from pathlib import Path

from pydantic import Field, SecretStr
from pydantic_settings import BaseSettings, SettingsConfigDict

from agrioptima_ml import config as C

REPO_ROOT = C.default_root()
log = logging.getLogger("agrioptima.api")


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=REPO_ROOT / ".env", env_file_encoding="utf-8", extra="ignore")

    environment: str = "development"  # development | production
    database_url: str | None = None  # unset -> SQLite file in backend/
    agrioptima_root: Path = REPO_ROOT

    jwt_secret: SecretStr | None = None
    jwt_expire_minutes: int = 60 * 24 * 7

    # Comma separated list of allowed browser origins. Mobile apps do not use CORS.
    cors_origins: str = ""
    # Regex for local development origins (any port); ignored in production.
    cors_origin_regex: str = r"https?://(localhost|127\.0\.0\.1)(:\d+)?"

    rate_limit_per_minute: int = Field(0, ge=0)  # 0 disables rate limiting
    auto_migrate: bool = True  # run Alembic migrations at startup
    auto_seed: bool = True  # (re)load reference data when the CSV files change
    log_level: str = "INFO"

    @property
    def is_production(self) -> bool:
        return self.environment.lower() == "production"

    @property
    def db_url(self) -> str:
        if self.database_url:
            return self.database_url
        return f"sqlite:///{(self.agrioptima_root / 'backend' / 'agrioptima.db').as_posix()}"

    @property
    def cors_origin_list(self) -> list[str]:
        return [o.strip() for o in self.cors_origins.split(",") if o.strip()]

    @property
    def paths(self) -> C.Paths:
        return C.Paths.from_root(self.agrioptima_root)

    def resolve_jwt_secret(self) -> str:
        value = self.jwt_secret.get_secret_value() if self.jwt_secret else ""
        if self.is_production:
            if len(value) < 32:
                raise RuntimeError("JWT_SECRET must be set to at least 32 characters in production.")
            return value
        if value:
            return value
        log.warning("JWT_SECRET is not set: using a random development secret "
                    "(tokens stop working when the server restarts).")
        return secrets.token_urlsafe(48)


@lru_cache
def get_settings() -> Settings:
    return Settings()
