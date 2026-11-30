"""Small shared helpers."""
from __future__ import annotations

import hashlib
import json
import logging
from importlib.metadata import PackageNotFoundError, version
from pathlib import Path
from typing import Any

import numpy as np
import pandas as pd

log = logging.getLogger("agrioptima")

EARTH_RADIUS_KM = 6371.0
_TRUE = {"true", "1", "yes", "y", "t"}
_FALSE = {"false", "0", "no", "n", "f"}


def haversine_km(lat1, lon1, lat2, lon2):
    """Great-circle distance in km. Works on scalars and numpy arrays."""
    p1, p2 = np.radians(lat1), np.radians(lat2)
    a = (
        np.sin((p2 - p1) / 2) ** 2
        + np.cos(p1) * np.cos(p2) * np.sin(np.radians(np.asarray(lon2) - lon1) / 2) ** 2
    )
    return 2 * EARTH_RADIUS_KM * np.arcsin(np.sqrt(a))


def parse_flag(value: Any, missing: bool = True) -> bool:
    """Parse a synthetic flag. Unrecognised or blank values count as `missing`.

    The default is True: when we cannot tell, we never claim data is real.
    """
    if value is None or (isinstance(value, float) and np.isnan(value)):
        return missing
    if isinstance(value, (bool, np.bool_)):
        return bool(value)
    text = str(value).strip().lower()
    if text in _TRUE or text == "1.0":
        return True
    if text in _FALSE or text == "0.0":
        return False
    return missing


def synthetic_flag(df: pd.DataFrame, column: str = "is_synthetic") -> bool:
    """True if any row is synthetic. A file without the column is treated as real
    (that is the documented format for real data files)."""
    if column not in df.columns:
        return False
    return any(parse_flag(v) for v in df[column].unique())


def write_json(path: Path, payload: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def write_csv(df: pd.DataFrame, path: Path) -> None:
    """Deterministic CSV writer (fixed gzip mtime and unix newlines)."""
    path.parent.mkdir(parents=True, exist_ok=True)
    compression: Any = {"method": "gzip", "mtime": 0} if path.suffix == ".gz" else None
    df.to_csv(path, index=False, compression=compression, lineterminator="\n")


def frame_hash(df: pd.DataFrame, extra: str = "") -> str:
    h = hashlib.sha256()
    h.update(df.round(10).to_csv(index=False, lineterminator="\n").encode())
    h.update(extra.encode())
    return h.hexdigest()[:12]


def library_versions(*names: str) -> dict[str, str]:
    out = {}
    for n in names:
        try:
            out[n] = version(n)
        except PackageNotFoundError:
            out[n] = "unknown"
    return out


def setup_logging(level: int = logging.INFO) -> None:
    logging.basicConfig(level=level, format="%(asctime)s %(levelname)s %(name)s: %(message)s")
