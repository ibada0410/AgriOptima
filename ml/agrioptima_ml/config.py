"""AgriOptima configuration: the single source of truth.

Paths, districts, crops, seasons, seeds, ML hyper-split settings and every
agronomic / economic assumption used by the engines live here.

Anything marked ASSUMPTION is a placeholder chosen for a working demo. It is NOT
a measured statistic. See docs/DECISIONS.md.
"""
from __future__ import annotations

import os
from dataclasses import dataclass
from pathlib import Path

SEED = 42

# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------


def default_root() -> Path:
    """Repository root. Override with AGRIOPTIMA_ROOT (used in Docker)."""
    env = os.environ.get("AGRIOPTIMA_ROOT")
    return Path(env).resolve() if env else Path(__file__).resolve().parents[2]


@dataclass(frozen=True)
class Paths:
    raw: Path
    processed: Path
    graph: Path
    artifacts: Path

    @property
    def plots(self) -> Path:
        return self.artifacts / "plots"

    @classmethod
    def from_root(cls, root: Path | str | None = None) -> Paths:
        root = Path(root).resolve() if root else default_root()
        data = Path(os.environ.get("AGRIOPTIMA_DATA_DIR") or root / "data")
        art = Path(os.environ.get("AGRIOPTIMA_ARTIFACTS_DIR") or root / "ml" / "artifacts")
        return cls(raw=data / "raw", processed=data / "processed", graph=data / "graph", artifacts=art)

    def ensure(self) -> Paths:
        for p in (self.raw, self.processed, self.graph, self.artifacts, self.plots):
            p.mkdir(parents=True, exist_ok=True)
        return self


# ---------------------------------------------------------------------------
# Geography
# ---------------------------------------------------------------------------

# District centroids (identical to notebooks 00 and 01).
DISTRICT_CENTROIDS: dict[str, tuple[float, float]] = {
    "Lahore": (31.5497, 74.3436),
    "Faisalabad": (31.4504, 73.1350),
    "Multan": (30.1575, 71.5249),
    "Rawalpindi": (33.5651, 73.0169),
    "Sargodha": (32.0836, 72.6711),
    "Gujranwala": (32.1877, 74.1945),
    "Bahawalpur": (29.3956, 71.6836),
    "Sahiwal": (30.6682, 73.1114),
    "Rahim Yar Khan": (28.4202, 70.2952),
    "Dera Ghazi Khan": (30.0489, 70.6455),
    "Jhang": (31.2681, 72.3181),
    "Okara": (30.8138, 73.4534),
    "Sialkot": (32.4945, 74.5229),
    "Bahawalnagar": (29.9984, 73.2536),
}
DISTRICTS: list[str] = list(DISTRICT_CENTROIDS)

# Rough Punjab bounding box (notebook 01).
BBOX = dict(lat=(28.0, 34.0), lon=(69.8, 75.6))

# ---------------------------------------------------------------------------
# Crops and seasons
# ---------------------------------------------------------------------------

# Growing-season windows (month numbers). prev=True -> season starts in the previous year.
SEASON_WINDOWS: dict[str, dict] = {
    "wheat": dict(start=11, end=4, prev=True),  # rabi: Nov -> Apr
    "rice": dict(start=6, end=10, prev=False),  # kharif: Jun -> Oct
    "cotton": dict(start=4, end=10, prev=False),  # Apr -> Oct
    "maize": dict(start=2, end=6, prev=False),  # spring maize: Feb -> Jun
    "sugarcane": dict(start=2, end=12, prev=False),  # Feb -> Dec
}
# Crops that have a trained yield model.
MODEL_CROPS: list[str] = list(SEASON_WINDOWS)
# Extra perishable crops used by the logistics engine (no yield model).
PERISHABLE_CROPS: list[str] = ["potato", "tomato", "mango"]
ALL_CROPS: list[str] = MODEL_CROPS + PERISHABLE_CROPS

CROP_LABELS: dict[str, dict[str, str]] = {
    "wheat": {"en": "Wheat", "ur": "گندم"},
    "rice": {"en": "Rice (paddy)", "ur": "دھان"},
    "cotton": {"en": "Cotton (phutti)", "ur": "کپاس (پھٹی)"},
    "maize": {"en": "Maize", "ur": "مکئی"},
    "sugarcane": {"en": "Sugarcane", "ur": "گنا"},
    "potato": {"en": "Potato", "ur": "آلو"},
    "tomato": {"en": "Tomato", "ur": "ٹماٹر"},
    "mango": {"en": "Mango", "ur": "آم"},
}

DISTRICT_LABELS_UR: dict[str, str] = {
    "Lahore": "لاہور",
    "Faisalabad": "فیصل آباد",
    "Multan": "ملتان",
    "Rawalpindi": "راولپنڈی",
    "Sargodha": "سرگودھا",
    "Gujranwala": "گوجرانوالہ",
    "Bahawalpur": "بہاولپور",
    "Sahiwal": "ساہیوال",
    "Rahim Yar Khan": "رحیم یار خان",
    "Dera Ghazi Khan": "ڈیرہ غازی خان",
    "Jhang": "جھنگ",
    "Okara": "اوکاڑہ",
    "Sialkot": "سیالکوٹ",
    "Bahawalnagar": "بہاولنگر",
}

# ---------------------------------------------------------------------------
# Data preparation (notebook 00)
# ---------------------------------------------------------------------------

START_YEAR = 2003  # first year that gets yield rows
END_YEAR = 2022  # default last year (extended automatically if newer data is dropped in)
WEATHER_COLS = ["tmean", "tmax", "tmin", "rain", "solar"]

# Synthetic-yield generator parameters (placeholder data only).
SYNTH_BASE_YIELD = {"wheat": 2.9, "rice": 2.4, "cotton": 0.7, "maize": 4.8, "sugarcane": 58.0}
SYNTH_SENSITIVITY = {  # heat, late-heat, rain, solar
    "wheat": (1.0, 1.5, 0.4, 0.3),
    "rice": (0.8, 0.2, 0.9, 0.4),
    "cotton": (1.2, 0.4, 0.5, 0.4),
    "maize": (1.1, 0.5, 0.6, 0.5),
    "sugarcane": (0.6, 0.1, 0.7, 0.3),
}

# ---------------------------------------------------------------------------
# Kriging (notebook 01)
# ---------------------------------------------------------------------------

SOIL_TARGETS = ["ph", "nitrogen_pct", "moisture_pct"]
SOIL_LABELS = {"ph": "Soil pH", "nitrogen_pct": "Total nitrogen (%)", "moisture_pct": "Soil moisture (%)"}
VARIOGRAMS = ["spherical", "exponential", "gaussian"]

# ---------------------------------------------------------------------------
# Yield model (notebook 02)
# ---------------------------------------------------------------------------

TRAIN_END = 2015
VAL_END = 2018  # test = years > VAL_END
R2_TARGET = 0.82  # from the proposal
TARGET_COVERAGE = 0.80
# XGBoost's histogram sums depend on the thread count, so it is pinned (8 reproduces the
# reference notebook run). LightGBM runs in deterministic single-thread mode.
XGB_THREADS = 8
QUANTILE_ALPHAS = {"low": 0.1, "median": 0.5, "high": 0.9}
# The notebook compares only ridge / XGBoost / LightGBM and builds its band from LightGBM
# quantile models. On the real yields, the plain history forecasts ("same as last year",
# "average of the last three years") were more accurate on the VALIDATION years for several
# crops, so they are also candidates, and the band is a conformal band around the chosen
# forecast (see docs/DECISIONS.md, "Forecast upgrade"). AGRIOPTIMA_NOTEBOOK_MODE=1 restores
# the notebook's candidate set and band, e.g. to rerun the notebook comparison.
NOTEBOOK_MODE = os.environ.get("AGRIOPTIMA_NOTEBOOK_MODE", "0") == "1"
HISTORY_CANDIDATES = {"history_last_year": "lag1", "history_3yr_mean": "lag3_mean"}

SEASON_FEATS = [
    "tmean", "tmax", "tmin", "dtr", "rain_total", "rain_days", "solar",
    "hot_days35", "hot_days40", "tmax_late", "rain_late", "tmin_early",
]
SOIL_FEATS = list(SOIL_TARGETS)
LAG_FEATS = ["lag1", "lag3_mean"]
FEATURES = SEASON_FEATS + SOIL_FEATS + LAG_FEATS

# Human-readable feature names (used for SHAP explanations).
FEATURE_LABELS: dict[str, dict[str, str]] = {
    "tmean": {"label": "average season temperature", "unit": "°C"},
    "tmax": {"label": "average daytime high", "unit": "°C"},
    "tmin": {"label": "average night-time low", "unit": "°C"},
    "dtr": {"label": "day-night temperature swing", "unit": "°C"},
    "rain_total": {"label": "season rainfall", "unit": "mm"},
    "rain_days": {"label": "number of rainy days", "unit": "days"},
    "solar": {"label": "sunshine (solar radiation)", "unit": "MJ/m²/day"},
    "hot_days35": {"label": "days hotter than 35°C", "unit": "days"},
    "hot_days40": {"label": "days hotter than 40°C", "unit": "days"},
    "tmax_late": {"label": "late-season heat", "unit": "°C"},
    "rain_late": {"label": "late-season rain", "unit": "mm"},
    "tmin_early": {"label": "early-season night temperature", "unit": "°C"},
    "ph": {"label": "soil pH", "unit": ""},
    "nitrogen_pct": {"label": "soil nitrogen", "unit": "%"},
    "moisture_pct": {"label": "soil moisture", "unit": "%"},
    "lag1": {"label": "last year's district yield", "unit": "t/ha"},
    "lag3_mean": {"label": "recent 3-year district yield", "unit": "t/ha"},
}

# ---------------------------------------------------------------------------
# Units
# ---------------------------------------------------------------------------

ACRES_PER_HECTARE = 2.4710538
HECTARES_PER_ACRE = 1.0 / ACRES_PER_HECTARE
MAUND_KG = 40.0


def t_ha_to_maund_acre(t_ha: float) -> float:
    return t_ha * 1000.0 * HECTARES_PER_ACRE / MAUND_KG


# ---------------------------------------------------------------------------
# Perishability model (logistics). ALL RATES ARE ASSUMPTIONS.
#
#   hazard per hour on a road segment:
#       k(T, rough) = k_ref * q10 ** ((T - T_REF) / 10) * (1 + damage * rough)
#   value lost after a trip:  1 - exp(-sum_over_segments(k * hours))
#
# k_ref is the fraction-per-hour decay at T_REF on a perfectly smooth road.
# ---------------------------------------------------------------------------

T_REF_C = 25.0
PERISHABILITY: dict[str, dict[str, float]] = {
    "wheat": dict(k_ref=0.00001, q10=2.0, damage=0.0),
    "rice": dict(k_ref=0.00001, q10=2.0, damage=0.0),
    "cotton": dict(k_ref=0.00001, q10=2.0, damage=0.0),
    "maize": dict(k_ref=0.00005, q10=2.0, damage=0.0),
    "sugarcane": dict(k_ref=0.0020, q10=2.0, damage=0.1),  # sucrose loss after harvest
    "potato": dict(k_ref=0.0005, q10=2.0, damage=0.5),
    "tomato": dict(k_ref=0.0060, q10=2.5, damage=1.5),
    "mango": dict(k_ref=0.0040, q10=2.5, damage=1.2),
}

# ---------------------------------------------------------------------------
# Logistics. Speeds, roughness and vehicle costs are ASSUMPTIONS.
# ---------------------------------------------------------------------------

# Moving speed of a loaded mini-truck by road class (ASSUMPTION). A numeric OpenStreetMap
# maxspeed tag lowers it to 80% of that limit. For scale: legal heavy-vehicle limits are
# higher (motorway 110, highway about 90 km/h, news reports of June 2026), while average
# journey speeds of Pakistani long-haul trucks INCLUDING rest stops are only 20-25 km/h
# (World Bank; FCDO/High Volume Transport study).
ROAD_SPEED_KMH = {"motorway": 80.0, "trunk": 60.0, "primary": 50.0, "secondary": 40.0, "local": 25.0}
# Roughness in [0, 1]. No public per-road roughness measurements exist for Punjab, so the
# value comes from OpenStreetMap tags where mappers recorded them (smoothness, then an
# unpaved surface) and otherwise from the road class. The numeric scale is an ASSUMPTION.
ROAD_ROUGHNESS_RANGE = {  # untagged roads use the midpoint; the synthetic graph draws from the range
    "motorway": (0.00, 0.15),
    "trunk": (0.05, 0.40),
    "primary": (0.10, 0.60),
    "secondary": (0.25, 0.85),
    "local": (0.40, 1.00),
}
SMOOTHNESS_ROUGHNESS = {  # OpenStreetMap key smoothness=*
    "excellent": 0.05, "good": 0.20, "intermediate": 0.40, "medium": 0.40, "poor": 0.65, "bad": 0.65,
    "rough": 0.70, "very_bad": 0.80, "horrible": 0.95, "very_horrible": 0.95, "impassable": 0.95,
}
UNPAVED_ROUGHNESS = 0.85  # surface=unpaved/gravel/dirt/... is at least this rough
ACCESS_ROAD = dict(speed_kmh=25.0, roughness=0.6, winding=1.3)  # farm gate -> nearest road node

TRANSPORT = dict(
    truck_capacity_kg=3000.0,  # small mini-truck
    rate_pkr_per_km=120.0,  # per truck, running cost
    rough_surcharge=0.30,  # +30% per km at roughness 1.0
    handling_pkr_per_40kg=25.0,  # loading + unloading
    min_trip_pkr=1500.0,
)

# Edge cost = alpha*km + beta*hours + gamma*rough_km + delta*decay_percent
WEIGHT_PRESETS: dict[str, dict[str, float]] = {
    "balanced": dict(alpha=1.0, beta=30.0, gamma=0.5, delta=10.0),
    "fastest": dict(alpha=0.0, beta=1.0, gamma=0.0, delta=0.0),
    "cheapest": dict(alpha=1.0, beta=0.0, gamma=0.3, delta=0.0),
    "gentlest": dict(alpha=0.05, beta=0.0, gamma=1.0, delta=0.0),
    "freshest": dict(alpha=0.0, beta=0.001, gamma=0.0, delta=1.0),
}

PARETO_LIMITS = dict(max_labels_per_node=12, max_total_labels=150_000, max_routes=8)

# ---------------------------------------------------------------------------
# Allocation economics.
#
# water_m3_per_acre = seasonal crop water need (mm) x 4.0469 m3 per mm per acre.
# Water-need ranges: FAO, "Irrigation Water Management: Irrigation Water Needs",
# Training Manual No. 3, Table 5 "Approximate values of seasonal crop water needs"
# (https://www.fao.org/4/s2022e/s2022e02.htm). Midpoints are used ("wheat" is the
# barley/oats/wheat row). FAO calls the table a guide and prefers local data. These are
# CROP water needs, not delivered canal water (losses and paddy percolation excluded).
#
# Costs: Crop Reporting Service, Agriculture Department, Punjab, "Weighted Average Cost of
# Production" 2023-24 (per acre, delivered to the mandi/mill gate). Table "Cost of
# Production / Indicative Price of Crops 2001-02 to 2023-24" and the per-crop sheets,
# https://crs-agripunjab.punjab.gov.pk/system/files/ (read through the Internet Archive).
# The planner uses the cost WITHOUT land rent, because an owner pays none; a tenant
# should add it. Land rent comes from the same crop sheet (potato: ASSUMPTION, the
# 2023-24 rabi rent of the wheat sheet, as only a 2022-23 potato sheet is available).
#
# Prices: the planner uses recent AMIS mandi prices (data/raw/mandi_prices.csv). The
# reference prices below are only a fallback when the price file has none for a crop:
# the crop price used in the same 2023-24 cost sheets; sugarcane (sold to mills, not in
# AMIS) is the Rs 460 provincial grower average reported for the 2025-26 season
# (Profit by Pakistan Today, 12 Feb 2026; a news figure, not an official notification).
#
# Basis: rice is PADDY (farmers sell paddy), cotton is seed cotton (phutti), matching
# data/raw/yields.csv.
# ---------------------------------------------------------------------------

M3_PER_MM_ACRE = 4.0468564
WATER_NEED_MM = {
    "wheat": 550, "rice": 575, "cotton": 1000, "maize": 650,
    "sugarcane": 2000, "potato": 600, "tomato": 600,
}
COST_YEAR = "2023-24"
# Crops whose planning price is the cost-sheet price, not today's mandi quote (see economics.py).
SEASONAL_PRICE_CROPS = ("potato", "tomato")
# crop: (total cost per acre at mandi gate, land rent inside that total)
COST_WITH_RENT_PKR_PER_ACRE: dict[str, tuple[int, int]] = {
    "wheat": (104_292, 35_000),
    "rice": (108_969, 25_000),  # Basmati paddy
    "cotton": (116_930, 25_000),
    "maize": (118_139, 25_000),  # hybrid maize
    "sugarcane": (221_813, 70_000),
    "potato": (261_819, 35_000),  # rent assumed, see above
    "tomato": (224_164, 40_000),
}
REFERENCE_PRICE_PKR_PER_40KG: dict[str, int] = {
    "wheat": 4_100, "rice": 4_678, "cotton": 8_500, "maize": 2_659,
    "sugarcane": 460, "potato": 1_278, "tomato": 1_452,
    "mango": 5_000,  # ASSUMPTION: no official reference; only used to synthesise demo files
}
CROP_ECONOMICS: dict[str, dict[str, float]] = {
    crop: dict(price_pkr_per_40kg=price) for crop, price in REFERENCE_PRICE_PKR_PER_40KG.items()
}
for _crop, (_total, _rent) in COST_WITH_RENT_PKR_PER_ACRE.items():
    CROP_ECONOMICS[_crop].update(cost_pkr_per_acre=_total - _rent, land_rent_pkr_per_acre=_rent)
for _crop, _mm in WATER_NEED_MM.items():
    CROP_ECONOMICS[_crop]["water_m3_per_acre"] = round(_mm * M3_PER_MM_ACRE, 1)

# Cropping season used by the allocation optimiser (ASSUMPTION; sugarcane is annual and
# listed with kharif, maize follows the spring/kharif window used for the yield model).
SEASONS = ["rabi", "kharif"]
CROP_SEASON = {
    "wheat": "rabi", "potato": "rabi", "tomato": "rabi",
    "rice": "kharif", "cotton": "kharif", "maize": "kharif", "sugarcane": "kharif",
}
# Optional vegetables for the optimiser. No yield model exists for them: the band comes
# from the official district yields in data/raw/vegetable_yields.csv. Only when that file
# is missing are these ASSUMED bands used, and the response then says so.
ASSUMED_YIELD_BANDS_T_HA = {
    "potato": dict(low=18.0, median=24.0, high=29.0),
    "tomato": dict(low=9.0, median=14.0, high=19.0),
}
PRICE_MAX_AGE_DAYS = 35  # market ranking ignores quotes this much older than the newest one
DEFAULT_MAX_CROP_SHARE = 0.60  # diversity rule: no single crop above this share of land
ACRE_STEP = 0.5
