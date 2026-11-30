"""Append real wholesale prices from AMIS to data/raw/mandi_prices.csv and write mandis.csv.

Source: Agriculture Marketing Information Service, Government of the Punjab (amis.pk),
"Prices by commodity" pages, which show one day's wholesale price per market in PKR per
100 kg. The "FQP" (fair average quality price) column is used and converted to 40 kg.

    python scripts/import_amis_prices.py                    # add today's prices
    python scripts/import_amis_prices.py --archive 2025-01-01
                                                            # also add dated copies kept by
                                                            # the Internet Archive
    python scripts/import_amis_prices.py --html-dir FOLDER  # parse saved pages (offline)

Run it daily to build up a price history. Rows already in the file are updated, never
duplicated. A price file that holds synthetic placeholder rows is replaced, not mixed.

Market locations come from data/external/amis_markets.csv (OpenStreetMap; see there).
Sugarcane is not imported: it is sold to sugar mills, not through these markets (the AMIS
"sugarcane" item is cut cane sold retail).
"""
from __future__ import annotations

import argparse
import html
import re
import sys
import time
from pathlib import Path

import pandas as pd
import requests

ROOT = Path(__file__).resolve().parents[1]
MARKETS_FILE = ROOT / "data" / "external" / "amis_markets.csv"
PAGE = "http://www.amis.pk/ViewPrices.aspx?searchType=0&commodityId={}"
ARCHIVE_INDEX = "https://web.archive.org/cdx/search/cdx"
# crop -> AMIS commodity ids (several ids are averaged)
COMMODITIES: dict[str, list[int]] = {
    "wheat": [1],
    "rice": [5],  # Paddy Basmati: what the farmer sells
    "cotton": [49],  # seed cotton (phutti)
    "maize": [17],
    "potato": [21],  # fresh potato
    "tomato": [26],
    "mango": [48, 56],  # Chounsa, Sindhri
}
HEADERS = {"User-Agent": "Mozilla/5.0 (compatible; price-import/1.0)"}
ROW = re.compile(r"<tr[^>]*>(.*?)</tr>", re.S | re.I)
MARKET_LINK = re.compile(r"searchType=1&(?:amp;)?commodityId=(\d+)", re.I)
CELL = re.compile(r"<td[^>]*>(.*?)</td>", re.S | re.I)
DATED = re.compile(r"Dated\s*:?\s*(\d{1,2})-(\d{1,2})-(\d{4})")
MAX_RATIO_TO_MEDIAN = 3.0  # a market quote further than this from the day's median is a typo


def text_of(fragment: str) -> str:
    return html.unescape(re.sub(r"<[^>]+>", " ", fragment)).replace("\xa0", " ").strip()


def parse_page(page: str) -> tuple[str, list[tuple[int, float]]]:
    """(ISO date, [(AMIS market id, PKR per 100 kg)]) from one commodity page."""
    found = DATED.search(text_of(re.sub(r"<script.*?</script>", "", page, flags=re.S | re.I)))
    if not found:
        raise ValueError("page has no 'Dated:' line")
    day, month, year = map(int, found.groups())
    date = f"{year:04d}-{month:02d}-{day:02d}"
    quotes = []
    for row in ROW.findall(page):
        link = MARKET_LINK.search(row)
        cells = [text_of(c) for c in CELL.findall(row)]
        if not link or len(cells) < 5:
            continue
        price = cells[4].replace(",", "")  # market, graph, min, max, FQP
        if re.fullmatch(r"\d+(\.\d+)?", price) and float(price) > 0:
            quotes.append((int(link.group(1)), float(price)))
    return date, quotes


def fetch(url: str, **kwargs) -> requests.Response:
    for attempt in range(3):
        try:
            response = requests.get(url, headers=HEADERS, timeout=120, **kwargs)
            response.raise_for_status()
            return response
        except requests.RequestException:
            if attempt == 2:
                raise
            time.sleep(5 * (attempt + 1))
    raise AssertionError("unreachable")


def pages_today(commodity: int):
    yield PAGE.format(commodity), fetch(PAGE.format(commodity)).text


def pages_archived(commodity: int, since: str):
    query = dict(url=PAGE.format(commodity).removeprefix("http://www."), fl="timestamp,original",
                 filter="statuscode:200", collapse="timestamp:8", output="text")
    query["from"] = since.replace("-", "")
    listing = fetch(ARCHIVE_INDEX, params=query).text.split()
    for stamp, original in zip(listing[::2], listing[1::2]):
        url = f"https://web.archive.org/web/{stamp}id_/{original}"
        try:
            yield url, fetch(url).text
        except requests.RequestException as exc:
            print(f"  archive copy skipped ({type(exc).__name__}): {url}")
        time.sleep(1)


def collect(sources) -> pd.DataFrame:
    """sources: iterable of (crop, commodity id, url, page html)."""
    rows = []
    for crop, commodity, url, page in sources:
        try:
            date, quotes = parse_page(page)
        except ValueError as exc:
            print(f"  skipped {url}: {exc}")
            continue
        rows += [(market, crop, commodity, date, price, url) for market, price in quotes]
        print(f"  {crop:7} id {commodity:3} {date}: {len(quotes)} markets")
    frame = pd.DataFrame(rows, columns=["amis_id", "crop", "commodity", "date", "per_100kg", "source"])
    if frame.empty:
        return frame
    frame = frame.drop_duplicates(["amis_id", "commodity", "date"], keep="last")
    median = frame.groupby(["crop", "date"]).per_100kg.transform("median")
    odd = (frame.per_100kg > median * MAX_RATIO_TO_MEDIAN) | (frame.per_100kg < median / MAX_RATIO_TO_MEDIAN)
    for row in frame[odd].itertuples():
        print(f"  left out an implausible quote: {row.crop} market {row.amis_id} {row.date} {row.per_100kg}")
    return frame[~odd]


def merge(new: pd.DataFrame, markets: pd.DataFrame, out: Path) -> tuple[pd.DataFrame, pd.DataFrame]:
    names = {int(m.amis_id): f"{m.town} Mandi" for m in markets.itertuples()}
    unknown = sorted(set(new.amis_id) - set(names))
    if unknown:
        print(f"  markets without a location (add them to {MARKETS_FILE.name}): {unknown}")
    new = new[new.amis_id.isin(names)]
    fresh = (new.assign(mandi=new.amis_id.map(names))
             .groupby(["mandi", "crop", "date"], as_index=False)
             .agg(per_100kg=("per_100kg", "mean"), source=("source", "last")))
    fresh["price_pkr_per_40kg"] = (fresh.per_100kg * 0.4).round(1)
    fresh["is_synthetic"] = False
    columns = ["mandi", "crop", "date", "price_pkr_per_40kg", "is_synthetic", "source"]
    prices = fresh[columns]
    target = out / "mandi_prices.csv"
    if target.exists():
        old = pd.read_csv(target)
        synthetic = old.is_synthetic.astype(str).str.lower().isin(["true", "1"]) if "is_synthetic" in old else None
        if synthetic is not None and not synthetic.any():
            prices = pd.concat([old.reindex(columns=columns), prices], ignore_index=True)
        else:
            print("  replacing the existing synthetic price file")
    prices = (prices.drop_duplicates(["mandi", "crop", "date"], keep="last")
              .sort_values(["mandi", "crop", "date"]).reset_index(drop=True))
    accepted = prices.groupby("mandi").crop.apply(lambda s: ";".join(sorted(set(s))))
    mandis = markets.assign(name=markets.town + " Mandi")
    mandis = mandis[mandis["name"].isin(accepted.index)].copy()
    mandis["crops_accepted"] = mandis["name"].map(accepted)
    mandis["is_synthetic"] = False
    mandis = mandis[["name", "lat", "lon", "district", "crops_accepted", "coords_approximate",
                     "is_synthetic", "location_source"]].sort_values("name")
    return prices, mandis


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--archive", metavar="SINCE", help="also read Internet Archive copies since this date")
    ap.add_argument("--html-dir", type=Path, help="parse saved pages named <commodity id>*.html instead")
    ap.add_argument("--out", type=Path, default=ROOT / "data" / "raw")
    args = ap.parse_args()

    def sources():
        for crop, ids in COMMODITIES.items():
            for commodity in ids:
                if args.html_dir:
                    for f in sorted(args.html_dir.glob(f"{commodity}[_.]*html")):
                        yield crop, commodity, f.name, f.read_text(encoding="utf-8", errors="replace")
                    continue
                if args.archive:
                    for url, page in pages_archived(commodity, args.archive):
                        yield crop, commodity, url, page
                for url, page in pages_today(commodity):
                    yield crop, commodity, url, page

    new = collect(sources())
    if new.empty:
        print("No prices found; nothing was changed.")
        return 1
    prices, mandis = merge(new, pd.read_csv(MARKETS_FILE), args.out)
    args.out.mkdir(parents=True, exist_ok=True)
    prices.to_csv(args.out / "mandi_prices.csv", index=False, lineterminator="\n")
    mandis.to_csv(args.out / "mandis.csv", index=False, lineterminator="\n")
    summary = prices.groupby("crop").agg(rows=("date", "size"), markets=("mandi", "nunique"),
                                         first=("date", "min"), last=("date", "max"),
                                         median_pkr_40kg=("price_pkr_per_40kg", "median"))
    print(summary.to_string())
    print(f"{len(mandis)} markets, {len(prices)} price rows")
    return 0


if __name__ == "__main__":
    sys.exit(main())
