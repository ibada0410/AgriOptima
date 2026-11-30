from __future__ import annotations

import shutil
from pathlib import Path

import pytest

from agrioptima_ml import config as C

REPO = Path(__file__).resolve().parents[2]


@pytest.fixture(scope="session")
def repo_paths() -> C.Paths:
    return C.Paths.from_root(REPO)


@pytest.fixture
def sandbox(tmp_path: Path) -> C.Paths:
    """Empty data/artifact tree with copies of the fixed SYNTHETIC inputs (data/synthetic),
    so these tests behave the same whatever real files are in data/raw."""
    paths = C.Paths.from_root(tmp_path).ensure()
    source = REPO / "data" / "synthetic"
    for name in ("weather_daily.csv.gz", "yields.csv", "soil_points.csv"):
        shutil.copy(source / name, paths.raw / name)
    return paths
