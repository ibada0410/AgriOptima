"""Build data/raw/yields.csv and vegetable_yields.csv from official Punjab district estimates.

Source: Crop Reporting Service, Agriculture Department, Government of the Punjab
(https://agripunjab.gov.pk/crs-crop-estimates). The PDFs used are kept in
data/external/crs/; SOURCES.md there lists the URL of each one.

    pip install -r scripts/requirements.txt
    python -I scripts/import_crs_yields.py                 # read data/external/crs
    python -I scripts/import_crs_yields.py --download      # fetch the PDFs again first

Conversions (all recorded in docs/DECISIONS.md):
* Published unit is maund per acre, but the maund CHANGES inside the series: up to fiscal
  year 2019-20 it is the traditional 37.3242 kg maund, from 2020-21 it is 40 kg. The
  import checks this for every year against the published area and production tables
  (area x yield x kg-per-maund = production) and stops if it does not hold.
  t/ha = maund_per_acre x kg_per_maund / 1000 x 2.4710538.
* Year = the calendar year of harvest for the season window in config.py: wheat of fiscal
  year 1990-91 is 1991; rice, cotton, maize and sugarcane of 1990-91 are 1990.
* Rice is published as clean Basmati rice. Farmers harvest and sell paddy, so it is
  converted with the Agriculture Policy Institute factor rice = 0.666 x paddy.
* Cotton is seed cotton (phutti), as published. Maize is autumn + spring combined.
"""
from __future__ import annotations

import argparse
import re
import shutil
import subprocess
import sys
from pathlib import Path
from statistics import median

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "ml"))

from agrioptima_ml import config as C  # noqa: E402

SOURCE_DIR = ROOT / "data" / "external" / "crs"
BASE_URL = "https://agripunjab.gov.pk/system/files/"
# file name -> (crop, published URL file name)
FILES = {
    "wheat_1991_2022.pdf": ("wheat", "WHEAT%20HISTORICAL.pdf"),
    "wheat_2022_2025.pdf": ("wheat", "Historical%20Data%20Wheat%20%28Districtwise%29%202022-25_0.pdf"),
    "rice_basmati_1985_2022.pdf": ("rice", "RICE.pdf"),
    "rice_basmati_2022_2025.pdf": ("rice", "Historical%20Data%20Rice%20Basmati%20%28Districtwise%29%202022-25.pdf"),
    "cotton_1990_2022.pdf": ("cotton", "COTTON.pdf"),
    "cotton_2022_2025.pdf": ("cotton", "Historical%20Data%20Cotton%20%28Districtwise%29%202022-25.pdf"),
    "maize_1990_2022.pdf": ("maize", "MAIZE_0.pdf"),
    "maize_2022_2025.pdf": ("maize", "Historical%20Data%20Maize%20%28Districtwise%29%202022-25.pdf"),
    "sugarcane_1990_2022.pdf": ("sugarcane", "SCANE.pdf"),
    "sugarcane_2022_2025.pdf": ("sugarcane", "Historical%20Data%20Sugarcane%20%28Districtwise%29%202022-25_0.pdf"),
    "potato_2022_2025.pdf": ("potato", "Historical%20Data%20Potato%20%28Districtwise%29%202022-25.pdf"),
    "tomato_2022_2025.pdf": ("tomato", "Historical%20Data%20Tomato%20%28Districtwise%29%202022-25_0.pdf"),
}
RICE_FROM_PADDY = 0.666  # API Wheat Policy Analysis 2023-24, Annex XVII "Conversion factors"
OLD_MAUND_KG = 37.3242  # 40 seers; used in the source up to fiscal year 2019-20
METRIC_MAUND_FROM = 2020  # first fiscal start year published in 40 kg maunds
# tonnes per unit of the published area x maund/acre x kg/maund, divided by production
PRODUCTION_TONNES = {"default": 1000.0, "tomato": 1.0}  # production unit: '000 t (tomato: t)
AREA_ACRES = {"default": 1000.0, "tomato": 1.0}  # area unit: '000 acres (tomato: acres)
ALIASES = {"dgkhan": "Dera Ghazi Khan", "rykhan": "Rahim Yar Khan"}  # "D.G.khan", "R.Y.Khan"
# Plausible published range (maund/acre). A value outside it means the table was misread.
PLAUSIBLE = {"wheat": (3, 70), "rice": (2, 45), "cotton": (0.5, 40), "maize": (3, 150),
             "sugarcane": (100, 1200), "potato": (30, 450), "tomato": (20, 450)}


def key(name: str) -> str:
    return re.sub(r"[^a-z]", "", name.lower())


DISTRICT_KEYS = {**{key(d): d for d in C.DISTRICTS}, **ALIASES}


def maund_kg(fiscal_start_year: int) -> float:
    return C.MAUND_KG if fiscal_start_year >= METRIC_MAUND_FROM else OLD_MAUND_KG


def to_t_ha(maund_per_acre: float, fiscal_start_year: int) -> float:
    return maund_per_acre * maund_kg(fiscal_start_year) / 1000.0 * C.ACRES_PER_HECTARE


def download(folder: Path) -> None:
    curl = shutil.which("curl")
    if curl is None:
        raise SystemExit("curl is needed for --download")
    folder.mkdir(parents=True, exist_ok=True)
    for name, (_, remote) in FILES.items():
        # curl, not urllib: the server sends an incomplete certificate chain that the system
        # certificate store can complete. Verification stays on.
        subprocess.run([curl, "-sSfL", "-m", "180", "-o", str(folder / name), BASE_URL + remote], check=True)
        print("downloaded", name)


def parse_number(cell: str | None) -> float | None:
    text = (cell or "").replace(",", "").strip()
    try:
        value = float(text)
    except ValueError:
        return None
    return value if value > 0 else None


def page_kind(heading: str) -> str:
    if "yield" in heading or "maund" in heading:
        return "yield"
    return "production" if "production" in heading else "area"


def district_tables(path: Path) -> dict[str, dict[tuple[str, int], float]]:
    """{"area" | "yield" | "production": {(district, fiscal_start_year): value}}."""
    import pdfplumber

    out: dict[str, dict[tuple[str, int], float]] = {"area": {}, "yield": {}, "production": {}}
    listed: set[str | None] = set()
    with pdfplumber.open(path) as pdf:
        for page in pdf.pages:
            heading = " ".join((page.extract_text() or "").split("\n")[:3]).lower()
            rows = out[page_kind(heading)]
            for table in page.extract_tables():
                if not table or not table[0] or "district" not in (table[0][0] or "").lower():
                    continue  # division summaries are skipped
                listed.update(DISTRICT_KEYS.get(key((row[0] or "").replace("\n", ""))) for row in table[1:])
                years = []
                for cell in table[0][1:]:
                    found = re.match(r"\s*(\d{4})", (cell or "").replace("\n", ""))
                    years.append(int(found.group(1)) if found else None)
                # one source header prints "2001-01" where 2000-01 is meant: years are consecutive
                known = [y for y in years if y is not None]
                if known and any(b - a != 1 for a, b in zip(known, known[1:])):
                    years = [years[0] + i if y is not None else None for i, y in enumerate(years)]
                for row in table[1:]:
                    district = DISTRICT_KEYS.get(key((row[0] or "").replace("\n", "")))
                    if district is None:
                        continue
                    for year, cell in zip(years, row[1:]):
                        value = parse_number(cell)
                        if year is None or value is None:
                            continue
                        if (district, year) in rows and rows[(district, year)] != value:
                            raise ValueError(f"{path.name}: two different values for {district} {year}")
                        rows[(district, year)] = value
    if not out["yield"]:
        raise ValueError(f"{path.name}: no district yield table found")
    unmatched = sorted(set(C.DISTRICTS) - listed)
    if unmatched:  # every file lists every district, so this means a spelling we do not know
        raise ValueError(f"{path.name}: no row recognised for {unmatched}; add the spelling to ALIASES")
    return out


def check_units(name: str, crop: str, tables: dict) -> None:
    """area x yield x kg-per-maund must equal production, year by year (not for cotton,
    whose production is published as ginned bales)."""
    if crop == "cotton":
        return
    acres = AREA_ACRES.get(crop, AREA_ACRES["default"])
    tonnes = PRODUCTION_TONNES.get(crop, PRODUCTION_TONNES["default"])
    by_year: dict[int, list[float]] = {}
    for key_, value in tables["yield"].items():
        area, produced = tables["area"].get(key_), tables["production"].get(key_)
        if area and produced and produced >= 5:  # tiny entries are too rounded to test
            computed = area * acres * value * maund_kg(key_[1]) / 1000.0
            by_year.setdefault(key_[1], []).append(computed / (produced * tonnes))
    if not by_year:
        raise ValueError(f"{name}: cannot check units (no area and production rows)")
    wrong = {y: round(median(r), 3) for y, r in sorted(by_year.items()) if abs(median(r) - 1) > 0.025}
    if wrong:
        raise ValueError(f"{name}: area x yield does not match production for {wrong}; check the maund")
    print(f"checked {name}: area x yield = production for {len(by_year)} years")


def build(folder: Path) -> tuple[pd.DataFrame, pd.DataFrame]:
    frames = []
    for name, (crop, _) in FILES.items():
        path = folder / name
        if not path.exists():
            raise SystemExit(f"{path} is missing; run with --download")
        tables = district_tables(path)
        check_units(name, crop, tables)
        frame = pd.DataFrame([(d, y, v) for (d, y), v in sorted(tables["yield"].items())],
                             columns=["district", "fiscal_start_year", "maund_per_acre"])
        frame = frame.assign(crop=crop, source_file=name)
        low, high = PLAUSIBLE[crop]
        odd = frame[(frame.maund_per_acre < low) | (frame.maund_per_acre > high)]
        for row in odd.itertuples():
            print(f"WARNING {name}: implausible {crop} yield {row.maund_per_acre} maund/acre for "
                  f"{row.district} {row.fiscal_start_year}; left out")
        frames.append(frame.drop(odd.index))
    data = pd.concat(frames, ignore_index=True)
    dup = data.duplicated(["district", "crop", "fiscal_start_year"])
    if dup.any():
        raise ValueError(f"{int(dup.sum())} years appear in two source files")
    data["year"] = data.fiscal_start_year + (data.crop == "wheat").astype(int)
    t_ha = pd.Series([to_t_ha(r.maund_per_acre, r.fiscal_start_year) for r in data.itertuples()],
                     index=data.index)
    data["yield_t_ha"] = t_ha.where(data.crop != "rice", t_ha / RICE_FROM_PADDY).round(4)
    data["is_synthetic"] = False
    columns = ["district", "year", "crop", "yield_t_ha", "is_synthetic", "source_file"]
    data = data.sort_values(["crop", "district", "year"])[columns]
    model = data[data.crop.isin(C.MODEL_CROPS)]
    vegetables = data[~data.crop.isin(C.MODEL_CROPS)]
    return model, vegetables


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--download", action="store_true", help="fetch the PDFs from the department website")
    ap.add_argument("--source", type=Path, default=SOURCE_DIR)
    ap.add_argument("--out", type=Path, default=ROOT / "data" / "raw")
    args = ap.parse_args()
    if args.download:
        download(args.source)
    model, vegetables = build(args.source)
    args.out.mkdir(parents=True, exist_ok=True)
    model.to_csv(args.out / "yields.csv", index=False, lineterminator="\n")
    vegetables.to_csv(args.out / "vegetable_yields.csv", index=False, lineterminator="\n")
    for frame in (model, vegetables):
        summary = frame.groupby("crop").agg(rows=("year", "size"), first=("year", "min"), last=("year", "max"),
                                            districts=("district", "nunique"), median_t_ha=("yield_t_ha", "median"))
        print(summary.round(3).to_string())


if __name__ == "__main__":
    main()
