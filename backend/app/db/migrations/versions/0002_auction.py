"""Digital mandi: auction listings, bids and the simulated escrow

Revision ID: 0002_auction
Revises: 0001_initial
"""
import sqlalchemy as sa
from alembic import op

revision = "0002_auction"
down_revision = "0001_initial"
branch_labels = None
depends_on = None


def _id() -> sa.Column:
    return sa.Column("id", sa.Integer(), primary_key=True)


def _user(name: str) -> sa.Column:
    return sa.Column(name, sa.Integer(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False)


def _time(name: str) -> sa.Column:
    return sa.Column(name, sa.DateTime(timezone=True), nullable=False)


def upgrade() -> None:
    op.create_table(
        "auction_listings", _id(), _user("seller_id"), sa.Column("crop", sa.String(40), nullable=False),
        sa.Column("quantity_kg", sa.Float(), nullable=False),
        sa.Column("reserve_pkr_per_40kg", sa.Float(), nullable=False),
        sa.Column("district", sa.String(80), nullable=False),
        sa.Column("note", sa.String(500), nullable=False),
        sa.Column("status", sa.String(20), nullable=False), _time("created_at"), _time("ends_at"),
        sa.CheckConstraint("quantity_kg > 0", name="ck_listing_quantity"),
        sa.CheckConstraint("reserve_pkr_per_40kg > 0", name="ck_listing_reserve"))
    op.create_index("ix_auction_listings_seller_id", "auction_listings", ["seller_id"])
    op.create_index("ix_auction_listings_status_crop", "auction_listings", ["status", "crop"])
    op.create_table(
        "auction_bids", _id(),
        sa.Column("listing_id", sa.Integer(), sa.ForeignKey("auction_listings.id", ondelete="CASCADE"),
                  nullable=False),
        _user("bidder_id"), sa.Column("price_pkr_per_40kg", sa.Float(), nullable=False), _time("created_at"),
        sa.CheckConstraint("price_pkr_per_40kg > 0", name="ck_bid_price"))
    op.create_index("ix_auction_bids_listing_id", "auction_bids", ["listing_id"])
    op.create_index("ix_auction_bids_bidder_id", "auction_bids", ["bidder_id"])
    op.create_table(
        "escrows", _id(),
        sa.Column("listing_id", sa.Integer(), sa.ForeignKey("auction_listings.id", ondelete="CASCADE"),
                  nullable=False, unique=True),
        _user("seller_id"), _user("buyer_id"), sa.Column("amount_pkr", sa.Float(), nullable=False),
        sa.Column("status", sa.String(20), nullable=False), _time("created_at"), _time("updated_at"))
    op.create_index("ix_escrows_seller_id", "escrows", ["seller_id"])
    op.create_index("ix_escrows_buyer_id", "escrows", ["buyer_id"])
    op.create_table(
        "escrow_events", _id(),
        sa.Column("escrow_id", sa.Integer(), sa.ForeignKey("escrows.id", ondelete="CASCADE"), nullable=False),
        _user("actor_id"), sa.Column("action", sa.String(20), nullable=False),
        sa.Column("from_status", sa.String(20), nullable=False),
        sa.Column("to_status", sa.String(20), nullable=False), _time("created_at"))
    op.create_index("ix_escrow_events_escrow_id", "escrow_events", ["escrow_id"])


def downgrade() -> None:
    for table in ("escrow_events", "escrows", "auction_bids", "auction_listings"):
        op.drop_table(table)
