"""Run the whole training pipeline in order.

    python -m agrioptima_ml.pipeline --all
    python -m agrioptima_ml.pipeline --data --kriging --yield
"""
from __future__ import annotations

import argparse
import time

from . import config as C
from . import data_prep, kriging, model_card, yield_model
from .allocation import demo as allocation_demo
from .logistics import benchmark, graph, mandis
from .utils import log, setup_logging

STEPS = ["data", "kriging", "yield", "market", "graph", "benchmarks", "allocation"]


def run(steps: list[str], root=None, graph_source: str = "auto", rebuild_graph: bool = False,
        allow_synthetic: bool = True) -> None:
    paths = C.Paths.from_root(root).ensure()
    actions = {
        "data": lambda: data_prep.run(paths, allow_synthetic_weather=allow_synthetic,
                                      allow_synthetic_yields=allow_synthetic),
        "kriging": lambda: kriging.run(paths, allow_synthetic=allow_synthetic),
        "yield": lambda: yield_model.run(paths),
        "market": lambda: mandis.run(paths),
        "graph": lambda: graph.run(paths, source=graph_source, rebuild=rebuild_graph),
        "benchmarks": lambda: benchmark.run(paths),
        "allocation": lambda: allocation_demo.run(paths),
    }
    for step in STEPS:
        if step not in steps:
            continue
        started = time.perf_counter()
        log.info("=== step: %s ===", step)
        actions[step]()
        log.info("=== %s finished in %.1fs ===", step, time.perf_counter() - started)
    if (paths.artifacts / "metrics_yield.json").exists() and (paths.artifacts / "metrics_kriging.json").exists():
        model_card.write(paths)


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--all", action="store_true", help="run every step")
    for step in STEPS:
        ap.add_argument(f"--{step}", dest=f"do_{step}", action="store_true")
    ap.add_argument("--graph-source", choices=["auto", "osm", "synthetic"], default="auto")
    ap.add_argument("--rebuild-graph", action="store_true")
    ap.add_argument("--no-synthetic", action="store_true", help="fail instead of generating synthetic data")
    args = ap.parse_args()
    steps = STEPS if args.all else [s for s in STEPS if getattr(args, f"do_{s}")]
    if not steps:
        ap.error("choose --all or at least one step")
    setup_logging()
    run(steps, graph_source=args.graph_source, rebuild_graph=args.rebuild_graph,
        allow_synthetic=not args.no_synthetic)


if __name__ == "__main__":
    main()
