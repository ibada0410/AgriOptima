"""Loads every trained artifact once at startup.

A missing or broken artifact is recorded, not fatal: endpoints that need it answer
503 with instructions, everything else keeps working.
"""
from __future__ import annotations

import json
import logging
from collections.abc import Callable
from typing import Any

import joblib
import pandas as pd

from agrioptima_ml import config as C
from agrioptima_ml.allocation.economics import load_vegetable_yields
from agrioptima_ml.logistics.graph import GRAPH_FILE, load_network
from agrioptima_ml.utils import synthetic_flag
from agrioptima_ml.yield_model import build_table

from ..core.errors import ArtifactMissing

log = logging.getLogger("agrioptima.api")


class ModelRegistry:
    def __init__(self, paths: C.Paths):
        self.paths = paths
        self._items: dict[str, Any] = {}
        self.errors: dict[str, str] = {}

    def _load(self, name: str, loader: Callable[[], Any]) -> None:
        try:
            self._items[name] = loader()
        except Exception as exc:
            self.errors[name] = f"{type(exc).__name__}: {exc}"
            log.error("Could not load '%s': %s. Run `make train`.", name, self.errors[name])

    def load(self) -> ModelRegistry:
        p = self.paths
        self._items.clear()
        self.errors.clear()
        self._load("kriging", lambda: joblib.load(p.artifacts / "kriging_models.joblib"))
        for crop in C.MODEL_CROPS:
            self._load(f"yield:{crop}", lambda c=crop: joblib.load(p.artifacts / f"yield_{c}.joblib"))
        self._load("season_features", lambda: pd.read_csv(p.processed / "season_features.csv"))
        self._load("yields", lambda: pd.read_csv(p.processed / "yields.csv"))
        self._load("district_soil",
                   lambda: pd.read_csv(p.processed / "district_soil.csv").set_index("district"))
        self._load("modelling_table", lambda: build_table(p)[0])
        self._load("climatology", lambda: pd.read_csv(p.processed / "climatology_monthly.csv"))
        self._load("road_graph", lambda: load_network(p.graph / GRAPH_FILE))
        # optional: test results, used to warn farmers when a forecast is weak
        if (p.artifacts / "metrics_yield.json").exists():
            self._load("yield_metrics",
                       lambda: json.loads((p.artifacts / "metrics_yield.json").read_text(encoding="utf-8")))
        # optional: without it the planner falls back to labelled assumed vegetable yields
        if (p.raw / "vegetable_yields.csv").exists():
            self._load("vegetable_yields", lambda: load_vegetable_yields(p.raw / "vegetable_yields.csv"))
        log.info("Model registry: %d loaded, %d missing", len(self._items), len(self.errors))
        return self

    def require(self, name: str) -> Any:
        if name not in self._items:
            raise ArtifactMissing(name, self.errors.get(name, "not loaded"))
        return self._items[name]

    def get(self, name: str) -> Any | None:
        return self._items.get(name)

    def available_crops(self) -> list[str]:
        return [c for c in C.MODEL_CROPS if f"yield:{c}" in self._items]

    def info(self) -> list[dict]:
        out = []
        for name, item in self._items.items():
            version, detail = None, None
            if name == "kriging":
                version, detail = item.get("model_version"), f"{len(item['sample_points'])} samples"
            elif name.startswith("yield:"):
                version, detail = item.get("model_version"), item["model_name"]
            elif name == "road_graph":
                version, detail = f"road:{item.n_nodes}-{item.n_edges}", item.source
            elif isinstance(item, pd.DataFrame):
                detail = f"{len(item)} rows"
            out.append(dict(name=name, loaded=True, version=version, detail=detail))
        out += [dict(name=n, loaded=False, version=None, detail=reason) for n, reason in self.errors.items()]
        return out

    def synthetic_flags(self) -> dict[str, bool]:
        """Conservative union over everything that is loaded."""
        flags: dict[str, bool] = {}
        for name, item in self._items.items():
            if name.startswith("yield:"):
                for key, value in item["synthetic"].items():
                    flags[key] = flags.get(key, False) or bool(value)
        if "kriging" in self._items:
            flags["soil"] = flags.get("soil", False) or bool(self._items["kriging"]["synthetic"])
        if "yields" in self._items:
            flags["yields"] = flags.get("yields", False) or synthetic_flag(self._items["yields"])
        if "climatology" in self._items:
            flags["weather"] = flags.get("weather", False) or synthetic_flag(self._items["climatology"])
        if "road_graph" in self._items:
            net = self._items["road_graph"]
            flags["road_graph"], flags["road_roughness"] = net.synthetic, net.roughness_synthetic
        return flags
