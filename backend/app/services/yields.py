"""Builds the full feature vector at prediction time and runs the yield models."""
from __future__ import annotations

from dataclasses import dataclass

import numpy as np
import pandas as pd

from agrioptima_ml import config as C
from agrioptima_ml.explain import top_drivers, tree_or_linear_shap
from agrioptima_ml.i18n import crop_heading, crop_name, district_name, feature_label, join, tr
from agrioptima_ml.kriging import interpolate
from agrioptima_ml.yield_model import forecast_band

from ..core.errors import ArtifactMissing, InvalidInput
from .model_registry import ModelRegistry
from .soil import locate

COVERAGE_TOLERANCE = 0.05  # warn when the tested range holds this much less often than its target


@dataclass
class Where:
    district: str
    lat: float | None
    lon: float | None


class YieldService:
    def __init__(self, registry: ModelRegistry):
        self.registry = registry

    # ---------- inputs ----------

    def resolve(self, district: str | None, lat: float | None, lon: float | None) -> Where:
        if district is not None:
            match = next((d for d in C.DISTRICTS if d.lower() == district.strip().lower()), None)
            if match is None:
                raise InvalidInput(tr("yield.unknown_district", district=district,
                                      supported=join([district_name(d) for d in C.DISTRICTS])))
            district = match
        if lat is not None:
            nearest, _ = locate(lat, lon)
            district = district or nearest
        return Where(district, lat, lon)

    def soil_features(self, where: Where) -> tuple[dict, str]:
        if where.lat is not None:
            bundle = self.registry.require("kriging")
            values = interpolate(bundle, where.lat, where.lon)
            return {k: values[k]["value"] for k in C.SOIL_FEATS}, tr("yield.soil_point")
        soil = self.registry.require("district_soil")
        return ({k: float(soil.loc[where.district, k]) for k in C.SOIL_FEATS},
                tr("yield.soil_district", district=district_name(where.district)))

    def climate_features(self, district: str, crop: str, year: int, source: str) -> tuple[dict, str]:
        feat = self.registry.require("season_features")
        rows = feat[(feat.district == district) & (feat.crop == crop)].sort_values("year")
        if rows.empty:
            raise ArtifactMissing("season_features", f"no seasons for {district}/{crop}")
        exact = rows[rows.year == year]
        if not exact.empty:
            row, text = exact.iloc[0], tr("yield.climate_observed", year=year, district=district_name(district))
        elif source == "climatology":
            row = rows[C.SEASON_FEATS].mean()
            text = tr("yield.climate_average", n=len(rows), first=int(rows.year.min()),
                      last=int(rows.year.max()), district=district_name(district))
        else:
            row = rows.iloc[-1]
            text = tr("yield.climate_latest", year=int(row.year), district=district_name(district))
        return {k: float(row[k]) for k in C.SEASON_FEATS}, text

    def lag_features(self, district: str, crop: str, year: int) -> tuple[dict, str, list[str]]:
        history = self.registry.require("yields")
        h = history[(history.district == district) & (history.crop == crop) & (history.year < year)]
        h = h.sort_values("year")
        if len(h) < 2:
            raise InvalidInput(tr("yield.not_enough_history", crop=crop_name(crop),
                                  district=district_name(district), year=year))
        latest = int(h.year.iloc[-1])
        recent = h.tail(3)
        warnings = []
        if latest < year - 1:
            warnings.append(tr("yield.stale", latest=latest, previous=year - 1))
        return (dict(lag1=float(h.yield_t_ha.iloc[-1]), lag3_mean=float(recent.yield_t_ha.mean())),
                tr("yield.lags", district=district_name(district), year=latest), warnings)

    def default_year(self, district: str, crop: str) -> int:
        history = self.registry.require("yields")
        h = history[(history.district == district) & (history.crop == crop)]
        if h.empty:
            raise InvalidInput(tr("yield.no_history", crop=crop_name(crop), district=district_name(district)))
        return int(h.year.max()) + 1

    # ---------- predictions ----------

    def band(self, artifact: dict, X: pd.DataFrame):
        return forecast_band(artifact, X)

    def forecast(self, crop: str, where: Where, year: int | None = None, climate_source: str = "latest",
                 overrides: dict[str, float] | None = None, explain: bool = True) -> dict:
        artifact = self.registry.require(f"yield:{crop}")
        overrides = overrides or {}
        year = year or self.default_year(where.district, crop)
        climate, climate_text = self.climate_features(where.district, crop, year, climate_source)
        soil, soil_text = self.soil_features(where)
        lags, lag_text, warnings = self.lag_features(where.district, crop, year)
        if overrides:
            climate.update(overrides)
            climate_text = tr("yield.climate_overrides", text=climate_text,
                              names=join([feature_label(k) for k in sorted(overrides)]))
        features = {**climate, **soil, **lags}
        X = pd.DataFrame([features])[artifact["features"]]
        lo, md, hi = self.band(artifact, X)
        point = float(artifact["model"].predict(X)[0])
        if where.lat is not None:
            bundle = self.registry.require("kriging")
            from agrioptima_ml.kriging import sampled_area_check

            if sampled_area_check(bundle, where.lat, where.lon)["outside_sampled_area"]:
                warnings.append(tr("yield.soil_outside"))
        warnings += self.accuracy_warnings(crop)
        drivers, base = [], 0.0
        if explain:
            drivers = top_drivers(artifact, X)
            base = tree_or_linear_shap(artifact, X)[1]
        low, median, high = float(lo[0]), float(md[0]), float(hi[0])
        return dict(
            crop=crop, district=where.district, year=year, unit="t/ha",
            low=round(low, 4), median=round(median, 4), high=round(high, 4), point=round(point, 4),
            point_model=artifact["model_name"],
            maund_per_acre={k: round(C.t_ha_to_maund_acre(v), 3)
                            for k, v in (("low", low), ("median", median), ("high", high))},
            point_maund_per_acre=round(C.t_ha_to_maund_acre(point), 3),
            drivers=drivers, base_value=round(base, 4),
            features={k: round(float(v), 6) for k, v in features.items()},
            feature_source=dict(climate=climate_text, soil=soil_text, lags=lag_text),
            overrides_applied=overrides, warnings=warnings,
            interval=tr("yield.interval", percent=f"{C.TARGET_COVERAGE * 100:.0f}"),
            synthetic=dict(artifact["synthetic"]), model_version=artifact["model_version"],
        )

    def accuracy_warnings(self, crop: str) -> list[str]:
        """Say so when the saved test results show a forecast is weak (never re-tests)."""
        metrics = self.registry.get("yield_metrics")
        if not metrics:
            return []
        out = []
        scores = {r["model"]: r for r in metrics["results"] if r["crop"] == crop}
        chosen = scores.get(metrics["selected_models"].get(crop))
        last_year = scores.get("persistence_lag1")
        if chosen and last_year and chosen["rmse"] > last_year["rmse"]:
            out.append(tr("yield.weaker_than_last_year", crop=crop_heading(crop)))
        coverage = next((c["coverage_calibrated"] for c in metrics["quantile_coverage"] if c["crop"] == crop), None)
        if coverage is not None and coverage < C.TARGET_COVERAGE - COVERAGE_TOLERANCE:
            out.append(tr("yield.narrow_range", crop=crop_heading(crop), percent=f"{coverage * 100:.0f}",
                          target=f"{C.TARGET_COVERAGE * 100:.0f}"))
        return out

    def suitability_index(self, crop: str, district: str, soil: dict | None = None) -> float:
        """Same definition as suitability_table.csv; soil may be replaced by point values."""
        artifact = self.registry.require(f"yield:{crop}")
        table = self.registry.require("modelling_table")
        rows = table[(table.crop == crop) & (table.district == district) & (table.year > C.VAL_END)]
        if rows.empty:
            raise InvalidInput(tr("yield.no_recent", crop=crop_name(crop), district=district_name(district)))
        X = rows[artifact["features"]].copy()
        for key, value in (soil or {}).items():
            X[key] = value
        _, md, _ = self.band(artifact, X)
        return float(np.mean(md) / artifact["crop_train_mean"])

    def suitability(self, where: Where) -> dict:
        crops = self.registry.available_crops()
        if not crops:
            self.registry.require("yield:wheat")
        soil = self.soil_features(where)[0] if where.lat is not None else None
        rows, warnings, flags, versions, year = [], [], {}, [], 0
        for crop in crops:
            try:
                forecast = self.forecast(crop, where, explain=False)
                index = self.suitability_index(crop, where.district, soil)
            except InvalidInput as exc:
                warnings.append(exc.message)
                continue
            for k, v in forecast["synthetic"].items():
                flags[k] = flags.get(k, False) or v
            warnings += [w for w in forecast["warnings"] if w not in warnings]
            versions.append(f"{crop}:{forecast['model_version']}")
            year = max(year, forecast["year"])
            rows.append(dict(
                crop=crop, suitability_index=round(index, 3),
                rating="good" if index >= 1.05 else "typical" if index >= 0.97 else "weak",
                season=C.CROP_SEASON[crop],
                yield_t_ha={k: forecast[k] for k in ("low", "median", "high")},
                maund_per_acre=forecast["maund_per_acre"]))
        if not rows:
            raise InvalidInput(tr("yield.no_crop_assessed"))
        rows.sort(key=lambda r: (-r["suitability_index"], r["crop"]))
        for rank, row in enumerate(rows, 1):
            row["rank"] = rank
        return dict(district=where.district, lat=where.lat, lon=where.lon, crops=rows,
                    definition=tr("yield.suitability_definition"), forecast_year=year, warnings=warnings,
                    synthetic=flags, model_version=",".join(versions))

    def grid_predictions(self, crop: str, frame: pd.DataFrame) -> tuple[np.ndarray, np.ndarray, dict]:
        """Median yield and suitability for many soil points (climate/lags from nearest district)."""
        artifact = self.registry.require(f"yield:{crop}")
        base = {}
        for district in C.DISTRICTS:
            try:
                year = self.default_year(district, crop)
                climate, _ = self.climate_features(district, crop, year, "latest")
                lags, _, _ = self.lag_features(district, crop, year)
            except InvalidInput:  # this district has no records for the crop
                continue
            base[district] = {**climate, **lags}
        if not base:
            raise InvalidInput(tr("yield.no_history_anywhere", crop=crop_name(crop)))
        names = list(base)
        centroids = np.array([C.DISTRICT_CENTROIDS[d] for d in names])
        dlat = frame.lat.values[:, None] - centroids[:, 0]
        dlon = (frame.lon.values[:, None] - centroids[:, 1]) * np.cos(np.radians(31.0))
        nearest = np.argmin(dlat**2 + dlon**2, axis=1)
        X = pd.DataFrame([base[names[i]] for i in nearest])
        for key in C.SOIL_FEATS:
            X[key] = frame[key].values
        _, md, _ = self.band(artifact, X)
        return md, md / artifact["crop_train_mean"], artifact["synthetic"]
