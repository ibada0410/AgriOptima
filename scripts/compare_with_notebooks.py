"""Compare pipeline outputs with the outputs of the original notebooks.

1. python scripts/run_notebooks.py . <folder>   (runs copies; they write <folder>/ml/artifacts)
2. python scripts/compare_with_notebooks.py <folder>
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]


def load(path: Path):
    return json.loads(path.read_text(encoding="utf-8"))


def compare_records(ref: list[dict], new: list[dict], keys: list[str]) -> dict[str, float]:
    a = pd.DataFrame(ref).set_index(keys).sort_index()
    b = pd.DataFrame(new).set_index(keys).sort_index()
    if list(a.index) != list(b.index):
        raise SystemExit(f"Row keys differ: {set(a.index) ^ set(b.index)}")
    cols = [c for c in a.columns if a[c].dtype.kind == "f"]
    return {c: float(np.abs(a[c] - b[c]).max()) for c in cols}


def main() -> int:
    ref_root = Path(sys.argv[1])
    ref, new = ref_root / "ml" / "artifacts", ROOT / "ml" / "artifacts"
    report = {}

    k0, k1 = load(ref / "metrics_kriging.json"), load(new / "metrics_kriging.json")
    report["kriging_best_variogram_equal"] = k0["best_variogram"] == k1["best_variogram"]
    report["kriging_max_abs_diff"] = compare_records(k0["results"], k1["results"], ["target", "method"])

    y0, y1 = load(ref / "metrics_yield.json"), load(new / "metrics_yield.json")
    report["yield_selected_models_equal"] = y0["selected_models"] == y1["selected_models"]
    report["yield_selected"] = dict(notebook=y0["selected_models"], pipeline=y1["selected_models"])
    report["yield_max_abs_diff"] = compare_records(y0["results"], y1["results"], ["crop", "model"])
    report["coverage_max_abs_diff"] = compare_records(
        y0["quantile_coverage"], y1["quantile_coverage"], ["crop"])

    for rel, keys in (("data/processed/season_features.csv", ["district", "crop", "year"]),
                      ("data/processed/district_soil.csv", ["district"]),
                      ("ml/artifacts/suitability_table.csv", ["district", "crop"])):
        a = pd.read_csv(ref_root / rel).set_index(keys).sort_index()
        b = pd.read_csv(ROOT / rel).set_index(keys).sort_index()[a.columns]
        num = a.select_dtypes("number").columns
        report[f"{Path(rel).name}_max_abs_diff"] = float(np.abs(a[num] - b[num]).max().max())

    (new / "notebook_comparison.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
