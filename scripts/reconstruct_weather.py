"""Rebuild data/raw/weather_daily.csv.gz when it is missing.

The original synthetic weather file was not supplied with the project. Notebook
00's synthetic generator (seed 42, district order, values rounded to 2 decimals)
reproduces the supplied data/processed/season_features.csv exactly, so this
script regenerates the file and refuses to write it unless that check passes.

    python scripts/reconstruct_weather.py [--reference path/to/season_features.csv]
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "ml"))

from agrioptima_ml import config as C  # noqa: E402
from agrioptima_ml import data_prep as D  # noqa: E402
from agrioptima_ml.utils import write_csv  # noqa: E402


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--reference", default=str(ROOT / "data" / "processed" / "season_features.csv"))
    ap.add_argument("--force", action="store_true", help="overwrite an existing weather file")
    args = ap.parse_args()
    paths = C.Paths.from_root(ROOT).ensure()
    target = paths.raw / "weather_daily.csv.gz"
    if target.exists() and not args.force:
        print(f"{target} already exists; use --force to overwrite.")
        return 0

    rng = np.random.default_rng(C.SEED)
    weather = {
        d: D.synth_weather(lat, lon, C.START_YEAR - 1, C.END_YEAR, rng).round(2)
        for d, (lat, lon) in C.DISTRICT_CENTROIDS.items()
    }
    ref = pd.read_csv(args.reference)
    feat = D.build_season_features(weather, C.END_YEAR)
    merged = feat.merge(ref, on=["district", "crop", "year"], suffixes=("", "_ref"))
    worst = max(float(np.abs(merged[c] - merged[f"{c}_ref"]).max()) for c in C.SEASON_FEATS)
    if len(merged) != len(ref) or worst > 1e-8:
        print(f"Reconstruction does NOT match the reference (rows {len(merged)}/{len(ref)}, diff {worst}).")
        return 1
    daily = pd.concat(weather, names=["district"]).reset_index()
    write_csv(daily.assign(is_synthetic=True), target)
    print(f"Wrote {target} ({len(daily)} rows); max feature difference vs reference = {worst:.2e}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
