"""Digital mandi: sealed-price-visible ascending auction plus a SIMULATED escrow.

Rules
* A seller lists a lot with a lowest acceptable price (reserve) and an end time.
* Others bid while it is open. Each bid must be at least the reserve and at least
  MIN_INCREMENT above the current best. Sellers cannot bid on their own lot.
* The seller may accept the best bid early, or cancel while there are no bids.
* When the end time passes, the best bid wins; with no bids the listing expires. This is
  settled the next time anyone looks at the listing (no background job is needed).
* A won listing opens an escrow record. NO MONEY IS HELD OR MOVED: the record only tracks
  what each side says has happened. Real payments need a licensed provider.

Rows are locked (SELECT ... FOR UPDATE on PostgreSQL) before a state change, so two
requests cannot both win.
"""
from __future__ import annotations

from datetime import UTC, datetime, timedelta

from sqlalchemy import or_, select
from sqlalchemy.orm import Session

from agrioptima_ml.i18n import crop_name, tr

from ..core.errors import Conflict, Forbidden, InvalidInput, NotFound
from ..models import Bid, Escrow, EscrowEvent, Listing, User
from ..models.tables import utcnow

MIN_INCREMENT_PKR = 10.0
MIN_HOURS, MAX_HOURS = 1, 24 * 14
OPEN_LIMIT_PER_SELLER = 20

# status -> action -> (who may do it, new status)
ESCROW_RULES: dict[str, dict[str, tuple[tuple[str, ...], str]]] = {
    "awaiting_payment": {"fund": (("buyer",), "funded"), "cancel": (("buyer", "seller"), "cancelled")},
    "funded": {"deliver": (("seller",), "delivered"), "refund": (("seller",), "refunded"),
               "dispute": (("buyer", "seller"), "disputed")},
    "delivered": {"confirm": (("buyer",), "released"), "dispute": (("buyer", "seller"), "disputed")},
    # a dispute ends only when the side that would lose gives way
    "disputed": {"release": (("buyer",), "released"), "refund": (("seller",), "refunded")},
}


def aware(value: datetime) -> datetime:
    """SQLite returns stored UTC times without a zone."""
    return value if value.tzinfo else value.replace(tzinfo=UTC)


def public_name(user: User) -> str:
    """Never the username: it may be a phone number. An account without a name of its own
    (registration then copies the username into display_name) is shown by number."""
    name = user.display_name.strip()
    if not name or name.lower() == user.username.lower() or sum(c.isdigit() for c in name) >= 7:
        return f"#{user.id}"
    return name


def role_of(escrow: Escrow, user: User) -> str | None:
    return "seller" if user.id == escrow.seller_id else "buyer" if user.id == escrow.buyer_id else None


def allowed_actions(escrow: Escrow, user: User) -> list[str]:
    role = role_of(escrow, user)
    return [a for a, (who, _) in ESCROW_RULES.get(escrow.status, {}).items() if role in who]


class AuctionService:
    def __init__(self, session: Session, now=utcnow):
        self.session, self.now = session, now

    # ---------- listings ----------

    def _locked(self, listing_id: int) -> Listing:
        row = self.session.scalar(select(Listing).where(Listing.id == listing_id).with_for_update()
                                  .execution_options(populate_existing=True))
        if row is None:
            raise NotFound(tr("auction.not_found"))
        return row

    def _settle(self, listing: Listing) -> bool:
        """Close an open listing whose time has passed. True when it changed."""
        if listing.status != "open" or aware(listing.ends_at) > self.now():
            return False
        if listing.bids:
            self._award(listing, listing.bids[0])
        else:
            listing.status = "expired"
        return True

    def _award(self, listing: Listing, bid: Bid) -> None:
        listing.status = "awarded"
        amount = round(bid.price_pkr_per_40kg * listing.quantity_kg / 40.0, 2)
        listing.escrow = Escrow(seller_id=listing.seller_id, buyer_id=bid.bidder_id, amount_pkr=amount,
                                status="awaiting_payment", created_at=self.now(), updated_at=self.now())

    def settle_due(self) -> None:
        due = self.session.scalars(select(Listing.id).where(Listing.status == "open",
                                                            Listing.ends_at <= self.now())).all()
        for listing_id in due:
            self._settle(self._locked(listing_id))
        if due:
            self.session.commit()

    def get(self, listing_id: int) -> Listing:
        listing = self._locked(listing_id)
        self._settle(listing)
        self.session.commit()
        return listing

    def browse(self, user: User, crop: str | None, scope: str) -> list[Listing]:
        """scope: 'open' (everyone's open lots), 'selling' (mine), 'bidding' (I bid on)."""
        self.settle_due()
        query = select(Listing)
        if scope == "selling":
            query = query.where(Listing.seller_id == user.id)
        elif scope == "bidding":
            query = query.where(Listing.id.in_(select(Bid.listing_id).where(Bid.bidder_id == user.id)))
        else:
            query = query.where(Listing.status == "open")
        if crop:
            query = query.where(Listing.crop == crop)
        order = Listing.ends_at.asc() if scope == "open" else Listing.id.desc()
        return list(self.session.scalars(query.order_by(order).limit(100)))

    def create(self, seller: User, crop: str, quantity_kg: float, reserve: float, district: str, note: str,
               hours: int) -> Listing:
        open_now = self.session.scalars(select(Listing.id).where(
            Listing.seller_id == seller.id, Listing.status == "open", Listing.ends_at > self.now())).all()
        if len(open_now) >= OPEN_LIMIT_PER_SELLER:
            raise Conflict(tr("auction.too_many", limit=OPEN_LIMIT_PER_SELLER))
        listing = Listing(seller_id=seller.id, crop=crop, quantity_kg=quantity_kg, reserve_pkr_per_40kg=reserve,
                          district=district, note=note.strip(), status="open", created_at=self.now(),
                          ends_at=self.now() + timedelta(hours=hours))
        self.session.add(listing)
        self.session.commit()
        return listing

    def minimum_bid(self, listing: Listing) -> float:
        if not listing.bids:
            return listing.reserve_pkr_per_40kg
        return listing.bids[0].price_pkr_per_40kg + MIN_INCREMENT_PKR

    def bid(self, listing_id: int, bidder: User, price: float) -> Listing:
        listing = self._locked(listing_id)
        if self._settle(listing):
            self.session.commit()
        if listing.status != "open":
            raise Conflict(tr("auction.closed"))
        if listing.seller_id == bidder.id:
            raise Forbidden(tr("auction.own_listing"))
        minimum = self.minimum_bid(listing)
        if price < minimum - 1e-9:
            raise InvalidInput(tr("auction.bid_too_low", minimum=f"{minimum:,.0f}",
                                  crop=crop_name(listing.crop)))
        listing.bids.insert(0, Bid(bidder_id=bidder.id, price_pkr_per_40kg=price, created_at=self.now()))
        self.session.commit()
        self.session.refresh(listing)
        return listing

    def accept(self, listing_id: int, seller: User) -> Listing:
        listing = self._own_open(listing_id, seller)
        if not listing.bids:
            raise Conflict(tr("auction.no_bids"))
        self._award(listing, listing.bids[0])
        self.session.commit()
        return listing

    def cancel(self, listing_id: int, seller: User) -> Listing:
        listing = self._own_open(listing_id, seller)
        if listing.bids:
            raise Conflict(tr("auction.has_bids"))
        listing.status = "cancelled"
        self.session.commit()
        return listing

    def _own_open(self, listing_id: int, seller: User) -> Listing:
        listing = self._locked(listing_id)
        if listing.seller_id != seller.id:
            raise Forbidden(tr("auction.not_seller"))
        if self._settle(listing):
            self.session.commit()
        if listing.status != "open":
            raise Conflict(tr("auction.closed"))
        return listing

    # ---------- escrow (simulated) ----------

    def my_escrows(self, user: User) -> list[Escrow]:
        self.settle_due()
        return list(self.session.scalars(select(Escrow).where(
            or_(Escrow.seller_id == user.id, Escrow.buyer_id == user.id)).order_by(Escrow.id.desc()).limit(100)))

    def escrow(self, escrow_id: int, user: User, lock: bool = False) -> Escrow:
        query = select(Escrow).where(Escrow.id == escrow_id)
        if lock:
            query = query.with_for_update().execution_options(populate_existing=True)
        row = self.session.scalar(query)
        if row is None or role_of(row, user) is None:  # strangers learn nothing, not even existence
            raise NotFound(tr("escrow.not_found"))
        return row

    def act(self, escrow_id: int, user: User, action: str) -> Escrow:
        row = self.escrow(escrow_id, user, lock=True)
        rule = ESCROW_RULES.get(row.status, {}).get(action)
        if rule is None:
            raise Conflict(tr("escrow.wrong_state"))
        who, new_status = rule
        if role_of(row, user) not in who:
            raise Forbidden(tr("escrow.not_your_turn"))
        row.events.append(EscrowEvent(actor_id=user.id, action=action, from_status=row.status,
                                      to_status=new_status, created_at=self.now()))
        row.status, row.updated_at = new_status, self.now()
        self.session.commit()
        return row
