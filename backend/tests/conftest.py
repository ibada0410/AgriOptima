"""Test setup: a temporary copy of the data and artifacts, SQLite, and a synthetic road graph."""
from __future__ import annotations

import os
import secrets
import shutil
import sys
from functools import cache
from pathlib import Path

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, make_url, text

BACKEND = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(BACKEND))

from agrioptima_ml import config as C  # noqa: E402
from agrioptima_ml.logistics import graph as G  # noqa: E402
from agrioptima_ml.logistics.mandis import load_mandis  # noqa: E402
from app.core.config import Settings  # noqa: E402
from app.main import create_app  # noqa: E402

REPO = BACKEND.parent


@pytest.fixture(scope="session")
def root(tmp_path_factory) -> Path:
    source = C.Paths.from_root(REPO)
    needed = [source.artifacts / "kriging_models.joblib"]
    needed += [source.artifacts / f"yield_{c}.joblib" for c in C.MODEL_CROPS]
    if any(not p.exists() for p in needed):
        pytest.exit("Trained artifacts are missing. Run `make train` before the backend tests.", 1)
    tmp = tmp_path_factory.mktemp("agri")
    target = C.Paths.from_root(tmp).ensure()
    for src, dst in ((source.raw, target.raw), (source.processed, target.processed)):
        for f in src.glob("*.csv*"):
            shutil.copy(f, dst / f.name)
    for f in [*needed, source.artifacts / "suitability_table.csv", source.artifacts / "metrics_yield.json"]:
        shutil.copy(f, target.artifacts / f.name)
    # a small deterministic road graph keeps the tests fast and offline
    G.save_graph(G.build_synthetic_graph(load_mandis(target.raw)), target.graph / G.GRAPH_FILE)
    return tmp


# Set TEST_POSTGRES_URL (a server the tests may create databases on) to run the same tests
# against PostgreSQL + PostGIS instead of SQLite, e.g.
# postgresql+psycopg://user:password@db:5432/postgres
POSTGRES_ADMIN_URL = os.environ.get("TEST_POSTGRES_URL")


@cache
def database_url(db: Path) -> str:
    """One throw-away database per `db` path: a SQLite file, or a fresh PostgreSQL database."""
    if not POSTGRES_ADMIN_URL:
        return f"sqlite:///{db.as_posix()}"
    name = f"agri_test_{secrets.token_hex(6)}"
    engine = create_engine(POSTGRES_ADMIN_URL, isolation_level="AUTOCOMMIT")
    with engine.connect() as connection:
        connection.execute(text(f'CREATE DATABASE "{name}"'))
    engine.dispose()
    return make_url(POSTGRES_ADMIN_URL).set(database=name).render_as_string(hide_password=False)


def make_settings(root: Path, db: Path, **overrides) -> Settings:
    values = dict(agrioptima_root=root, database_url=database_url(db),
                  jwt_secret=secrets.token_urlsafe(48), rate_limit_per_minute=0, environment="test",
                  log_level="WARNING", auto_migrate=True, auto_seed=True)
    values.update(overrides)
    return Settings(_env_file=None, **values)


@pytest.fixture(scope="session")
def app(root, tmp_path_factory):
    return create_app(make_settings(root, tmp_path_factory.mktemp("db") / "test.db"))


@pytest.fixture(scope="session")
def client(app):
    with TestClient(app) as c:
        yield c


@pytest.fixture
def auth(client) -> dict[str, str]:
    """Headers for a freshly registered user."""
    body = {"username": f"farmer_{secrets.token_hex(4)}", "password": secrets.token_urlsafe(12)}
    response = client.post("/api/v1/auth/register", json=body)
    assert response.status_code == 201, response.text
    return {"Authorization": f"Bearer {response.json()['access_token']}"}


def assert_error(response, status: int, code: str | None = None) -> dict:
    assert response.status_code == status, response.text
    error = response.json()["error"]
    assert error["message"] and error["request_id"]
    if code:
        assert error["code"] == code
    return error
