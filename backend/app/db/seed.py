"""Load reference data (districts, mandis, prices, soil points) from data/raw.

    python -m app.db.seed            # reload only if the CSV files changed
    python -m app.db.seed --force
"""
from __future__ import annotations

import argparse
import hashlib
import logging

import pandas as pd
from sqlalchemy import delete, insert, select
from sqlalchemy.orm import Session

from agrioptima_ml import config as C
from agrioptima_ml.logistics.mandis import load_mandis, load_prices
from agrioptima_ml.utils import synthetic_flag

from ..core.config import get_settings
from ..models import District, Mandi, MandiPrice, SeedState, SoilPoint
from .session import make_engine, make_session_factory, upgrade_database

log = logging.getLogger("agrioptima.api")
CHUNK = 5000


def _file_hash(path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()[:32] if path.exists() else "missing"


def _changed(session: Session, key: str, value: str) -> bool:
    row = session.get(SeedState, key)
    return row is None or row.value != value


def _remember(session: Session, key: str, value: str) -> None:
    session.merge(SeedState(key=key, value=value))


def seed_districts(session: Session) -> None:
    existing = {d.name: d for d in session.scalars(select(District))}
    for name, (lat, lon) in C.DISTRICT_CENTROIDS.items():
        row = existing.get(name) or District(name=name)
        row.name_ur, row.lat, row.lon = C.DISTRICT_LABELS_UR.get(name, ""), lat, lon
        session.add(row)


def seed_market(session: Session, paths: C.Paths, force: bool) -> bool:
    mfile, pfile = paths.raw / "mandis.csv", paths.raw / "mandi_prices.csv"
    if not (mfile.exists() and pfile.exists()):
        log.warning("Mandi files missing in %s; run `make train`.", paths.raw)
        return False
    digest = _file_hash(mfile) + _file_hash(pfile)
    digest = hashlib.sha256(digest.encode()).hexdigest()[:64]
    if not force and not _changed(session, "market", digest):
        return False
    mandis, prices = load_mandis(paths.raw), load_prices(paths.raw)
    session.execute(delete(MandiPrice))
    existing = {m.name: m for m in session.scalars(select(Mandi))}
    for row in mandis.itertuples():
        m = existing.pop(row.name, None) or Mandi(name=row.name)
        m.district, m.lat, m.lon = row.district, float(row.lat), float(row.lon)
        m.crops_accepted = row.crops_accepted
        m.coords_approximate, m.is_synthetic = bool(row.coords_approximate), bool(row.is_synthetic)
        session.add(m)
    for stale in existing.values():
        session.delete(stale)
    session.flush()
    ids = {m.name: m.id for m in session.scalars(select(Mandi))}
    unknown = set(prices.mandi) - set(ids)
    if unknown:
        log.warning("Ignoring prices for unknown mandis: %s", sorted(unknown))
    prices = prices[prices.mandi.isin(ids)].drop_duplicates(["mandi", "crop", "date"], keep="last")
    records = [
        dict(mandi_id=ids[r.mandi], crop=r.crop, date=r.date.date(),
             price_pkr_per_40kg=float(r.price_pkr_per_40kg), is_synthetic=bool(r.is_synthetic))
        for r in prices.itertuples()]
    for i in range(0, len(records), CHUNK):
        session.execute(insert(MandiPrice), records[i:i + CHUNK])
    _remember(session, "market", digest)
    log.info("Seeded %d mandis and %d prices", len(ids), len(records))
    return True


def seed_soil(session: Session, paths: C.Paths, force: bool) -> bool:
    path = paths.raw / "soil_points.csv"
    if not path.exists():
        return False
    digest = _file_hash(path)
    if not force and not _changed(session, "soil", digest):
        return False
    pts = pd.read_csv(path).dropna(subset=["lat", "lon", *C.SOIL_TARGETS])
    flag = synthetic_flag(pts)
    session.execute(delete(SoilPoint))
    session.execute(insert(SoilPoint), [
        dict(lat=float(r.lat), lon=float(r.lon), ph=float(r.ph), nitrogen_pct=float(r.nitrogen_pct),
             moisture_pct=float(r.moisture_pct), is_synthetic=flag) for r in pts.itertuples()])
    _remember(session, "soil", digest)
    log.info("Seeded %d soil points", len(pts))
    return True


def seed(session: Session, paths: C.Paths, force: bool = False) -> None:
    seed_districts(session)
    seed_market(session, paths, force)
    seed_soil(session, paths, force)
    session.commit()


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--force", action="store_true")
    args = ap.parse_args()
    logging.basicConfig(level="INFO", format="%(asctime)s %(levelname)s %(name)s: %(message)s")
    settings = get_settings()
    upgrade_database(settings.db_url)
    engine = make_engine(settings.db_url)
    with make_session_factory(engine)() as session:
        seed(session, settings.paths, args.force)
    engine.dispose()


if __name__ == "__main__":
    main()
