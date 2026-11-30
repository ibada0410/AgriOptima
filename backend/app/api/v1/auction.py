"""Digital mandi auction and SIMULATED escrow. Every route needs a signed-in user."""
from typing import Annotated, Literal

from fastapi import APIRouter, Query

from agrioptima_ml.i18n import tr

from ...models import Escrow, Listing, User
from ...schemas.auction import BidIn, EscrowActionIn, EscrowOut, ListingIn, ListingOut
from ...schemas.common import ErrorResponse
from ...services.auction import AuctionService, allowed_actions, aware, public_name, role_of
from ..deps import CurrentUser, Db

router = APIRouter(tags=["digital mandi"],
                   responses={code: {"model": ErrorResponse} for code in (401, 403, 404, 409)})


def listing_out(service: AuctionService, listing: Listing, user: User) -> dict:
    mine = listing.seller_id == user.id
    party = listing.escrow is not None and role_of(listing.escrow, user) is not None
    bids = [dict(price_pkr_per_40kg=b.price_pkr_per_40kg, mine=b.bidder_id == user.id,
                 bidder=public_name(b.bidder) if mine or b.bidder_id == user.id else None,
                 created_at=aware(b.created_at)) for b in listing.bids]
    return dict(
        id=listing.id, crop=listing.crop, quantity_kg=listing.quantity_kg,
        reserve_pkr_per_40kg=listing.reserve_pkr_per_40kg, district=listing.district, note=listing.note,
        status=listing.status, seller=public_name(listing.seller), mine=mine,
        best_bid_pkr_per_40kg=listing.bids[0].price_pkr_per_40kg if listing.bids else None,
        minimum_next_bid_pkr_per_40kg=service.minimum_bid(listing), bid_count=len(bids), bids=bids,
        escrow_id=listing.escrow.id if party else None, ends_at=aware(listing.ends_at),
        created_at=aware(listing.created_at))


def escrow_out(escrow: Escrow, user: User) -> dict:
    role = role_of(escrow, user)
    other = escrow.seller if role == "buyer" else escrow.buyer
    return dict(
        id=escrow.id, listing_id=escrow.listing_id, crop=escrow.listing.crop,
        quantity_kg=escrow.listing.quantity_kg, amount_pkr=escrow.amount_pkr, status=escrow.status, role=role,
        counterparty=public_name(other), actions=allowed_actions(escrow, user),
        events=[dict(action=e.action, by="seller" if e.actor_id == escrow.seller_id else "buyer",
                     to_status=e.to_status, created_at=aware(e.created_at)) for e in escrow.events],
        simulated=True, notice=tr("escrow.notice"), updated_at=aware(escrow.updated_at))


@router.get("/auction/listings", response_model=list[ListingOut], summary="Browse listings")
def listings(user: CurrentUser, db: Db, crop: str | None = None,
             scope: Annotated[Literal["open", "selling", "bidding"], Query()] = "open"):
    service = AuctionService(db)
    return [listing_out(service, row, user) for row in service.browse(user, crop, scope)]


@router.post("/auction/listings", response_model=ListingOut, status_code=201, summary="Offer a lot for sale")
def create_listing(body: ListingIn, user: CurrentUser, db: Db):
    service = AuctionService(db)
    row = service.create(user, body.crop, body.quantity_kg, body.reserve_pkr_per_40kg, body.district,
                         body.note, body.duration_hours)
    return listing_out(service, row, user)


@router.get("/auction/listings/{listing_id}", response_model=ListingOut, summary="One listing and its bids")
def listing(listing_id: int, user: CurrentUser, db: Db):
    service = AuctionService(db)
    return listing_out(service, service.get(listing_id), user)


@router.post("/auction/listings/{listing_id}/bids", response_model=ListingOut, status_code=201,
             summary="Place a bid")
def place_bid(listing_id: int, body: BidIn, user: CurrentUser, db: Db):
    service = AuctionService(db)
    return listing_out(service, service.bid(listing_id, user, body.price_pkr_per_40kg), user)


@router.post("/auction/listings/{listing_id}/accept", response_model=ListingOut,
             summary="Seller accepts the best bid now")
def accept_bid(listing_id: int, user: CurrentUser, db: Db):
    service = AuctionService(db)
    return listing_out(service, service.accept(listing_id, user), user)


@router.post("/auction/listings/{listing_id}/cancel", response_model=ListingOut,
             summary="Seller withdraws a listing that has no bids")
def cancel_listing(listing_id: int, user: CurrentUser, db: Db):
    service = AuctionService(db)
    return listing_out(service, service.cancel(listing_id, user), user)


@router.get("/escrow", response_model=list[EscrowOut], summary="My deals (simulated escrow)")
def my_escrows(user: CurrentUser, db: Db):
    return [escrow_out(row, user) for row in AuctionService(db).my_escrows(user)]


@router.get("/escrow/{escrow_id}", response_model=EscrowOut, summary="One deal")
def escrow(escrow_id: int, user: CurrentUser, db: Db):
    return escrow_out(AuctionService(db).escrow(escrow_id, user), user)


@router.post("/escrow/{escrow_id}/actions", response_model=EscrowOut,
             summary="Record the next step of a deal (no money moves)")
def escrow_action(escrow_id: int, body: EscrowActionIn, user: CurrentUser, db: Db):
    return escrow_out(AuctionService(db).act(escrow_id, user, body.action), user)
