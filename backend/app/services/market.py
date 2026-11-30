"""Mandi and price queries."""
from __future__ import annotations

from datetime import date, timedelta

import pandas as pd
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from agrioptima_ml import config as C
from agrioptima_ml.i18n import crop_name, join, tr

from ..core.errors import ArtifactMissing, InvalidInput, NotFound
from ..models import Mandi, MandiPrice

MANDI_COLUMNS = ["name", "district", "lat", "lon", "crops_accepted", "coords_approximate", "is_synthetic"]
PRICE_COLUMNS = ["mandi", "crop", "date", "price_pkr_per_40kg", "is_synthetic"]


class MarketService:
    def __init__(self, session: Session):
        self.session = session

    def mandis(self) -> list[Mandi]:
        rows = list(self.session.scalars(select(Mandi).order_by(Mandi.name)))
        if not rows:
            raise ArtifactMissing("mandis", "the database has no mandis; run `make train` then `make seed`")
        return rows

    def mandi(self, name: str) -> Mandi:
        row = self.session.scalar(select(Mandi).where(func.lower(Mandi.name) == name.strip().lower()))
        if row is None:
            raise NotFound(tr("market.no_mandi", name=name))
        return row

    def mandi_frame(self) -> pd.DataFrame:
        return pd.DataFrame([[getattr(m, c) for c in MANDI_COLUMNS] for m in self.mandis()],
                            columns=MANDI_COLUMNS)

    def price_frame(self, crop: str, until: date, since: date | None = None) -> pd.DataFrame:
        query = (select(Mandi.name, MandiPrice.crop, MandiPrice.date, MandiPrice.price_pkr_per_40kg,
                        MandiPrice.is_synthetic)
                 .join(Mandi).where(MandiPrice.crop == crop, MandiPrice.date <= until))
        if since:
            query = query.where(MandiPrice.date >= since)
        frame = pd.DataFrame(self.session.execute(query).all(), columns=PRICE_COLUMNS)
        frame["date"] = pd.to_datetime(frame["date"])
        return frame

    def history(self, crop: str, mandi_name: str | None, days: int) -> dict:
        crop = crop.lower().strip()
        if crop not in C.ALL_CROPS:
            raise InvalidInput(tr("market.unknown_crop", crop=crop,
                                  choices=join([crop_name(c) for c in C.ALL_CROPS])))
        mandi = self.mandi(mandi_name) if mandi_name else None
        newest = select(func.max(MandiPrice.date)).where(MandiPrice.crop == crop)
        if mandi:
            newest = newest.where(MandiPrice.mandi_id == mandi.id)
        last = self.session.scalar(newest)
        empty = dict(crop=crop, unit="PKR per 40 kg", days=days, series=[], latest=[],
                     synthetic={"prices": False})
        if last is None:
            self.mandis()  # distinguishes "not seeded" from "no prices for this crop"
            return empty
        query = (select(Mandi.name, Mandi.district, MandiPrice.date, MandiPrice.price_pkr_per_40kg,
                        MandiPrice.is_synthetic)
                 .join(Mandi).where(MandiPrice.crop == crop, MandiPrice.date > last - timedelta(days=days))
                 .order_by(Mandi.name, MandiPrice.date))
        if mandi:
            query = query.where(Mandi.id == mandi.id)
        series: dict[str, dict] = {}
        synthetic = False
        for name, district, day, price, flag in self.session.execute(query):
            series.setdefault(name, dict(mandi=name, district=district, points=[]))["points"].append(
                dict(date=day, price_pkr_per_40kg=price))
            synthetic |= flag
        latest = [dict(mandi=s["mandi"], district=s["district"], **s["points"][-1]) for s in series.values()]
        latest.sort(key=lambda r: (-r["price_pkr_per_40kg"], r["mandi"]))
        return {**empty, "series": list(series.values()), "latest": latest, "synthetic": {"prices": synthetic}}
