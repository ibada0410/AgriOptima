"""Initial schema (+ PostGIS point columns on PostgreSQL)

Revision ID: 0001_initial
Revises:
"""
import sqlalchemy as sa
from alembic import op

revision = "0001_initial"
down_revision = None
branch_labels = None
depends_on = None

GEO_TABLES = ("districts", "mandis", "soil_points", "farms")


def _id() -> sa.Column:
    return sa.Column("id", sa.Integer(), primary_key=True)


def _latlon() -> list[sa.Column]:
    return [sa.Column("lat", sa.Float(), nullable=False), sa.Column("lon", sa.Float(), nullable=False)]


def _created() -> sa.Column:
    return sa.Column("created_at", sa.DateTime(timezone=True), nullable=False)


def upgrade() -> None:
    op.create_table(
        "districts", _id(), sa.Column("name", sa.String(80), nullable=False, unique=True),
        sa.Column("name_ur", sa.String(80), nullable=False), *_latlon())
    op.create_table(
        "mandis", _id(), sa.Column("name", sa.String(160), nullable=False, unique=True),
        sa.Column("district", sa.String(80), nullable=False), *_latlon(),
        sa.Column("crops_accepted", sa.String(255), nullable=False),
        sa.Column("coords_approximate", sa.Boolean(), nullable=False),
        sa.Column("is_synthetic", sa.Boolean(), nullable=False))
    op.create_index("ix_mandis_district", "mandis", ["district"])
    op.create_table(
        "mandi_prices", _id(),
        sa.Column("mandi_id", sa.Integer(), sa.ForeignKey("mandis.id", ondelete="CASCADE"), nullable=False),
        sa.Column("crop", sa.String(40), nullable=False), sa.Column("date", sa.Date(), nullable=False),
        sa.Column("price_pkr_per_40kg", sa.Float(), nullable=False),
        sa.Column("is_synthetic", sa.Boolean(), nullable=False),
        sa.UniqueConstraint("mandi_id", "crop", "date", name="uq_price_mandi_crop_date"))
    op.create_index("ix_price_crop_date", "mandi_prices", ["crop", "date"])
    op.create_table(
        "soil_points", _id(), *_latlon(), sa.Column("ph", sa.Float(), nullable=False),
        sa.Column("nitrogen_pct", sa.Float(), nullable=False),
        sa.Column("moisture_pct", sa.Float(), nullable=False),
        sa.Column("is_synthetic", sa.Boolean(), nullable=False))
    op.create_table(
        "users", _id(), sa.Column("username", sa.String(80), nullable=False, unique=True),
        sa.Column("password_hash", sa.String(100), nullable=False),
        sa.Column("display_name", sa.String(120), nullable=False), _created())
    op.create_table(
        "farms", _id(),
        sa.Column("user_id", sa.Integer(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("name", sa.String(120), nullable=False), *_latlon(),
        sa.Column("acreage", sa.Float(), nullable=False), _created())
    op.create_index("ix_farms_user_id", "farms", ["user_id"])
    op.create_table(
        "saved_plans", _id(),
        sa.Column("user_id", sa.Integer(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("farm_id", sa.Integer(), sa.ForeignKey("farms.id", ondelete="SET NULL"), nullable=True),
        sa.Column("title", sa.String(160), nullable=False), sa.Column("payload", sa.JSON(), nullable=False),
        _created())
    op.create_index("ix_saved_plans_user_id", "saved_plans", ["user_id"])
    op.create_table(
        "prediction_log", _id(), _created(), sa.Column("request_id", sa.String(32), nullable=False),
        sa.Column("endpoint", sa.String(80), nullable=False),
        sa.Column("model_version", sa.String(160), nullable=False),
        sa.Column("inputs", sa.JSON(), nullable=False), sa.Column("outputs", sa.JSON(), nullable=False))
    op.create_index("ix_prediction_log_created_at", "prediction_log", ["created_at"])
    op.create_index("ix_prediction_log_endpoint", "prediction_log", ["endpoint"])
    op.create_table("seed_state", sa.Column("key", sa.String(80), primary_key=True),
                    sa.Column("value", sa.String(80), nullable=False))

    if op.get_context().dialect.name == "postgresql":
        op.execute("CREATE EXTENSION IF NOT EXISTS postgis")
        for table in GEO_TABLES:
            op.execute(
                f"ALTER TABLE {table} ADD COLUMN geom geometry(Point, 4326) "
                "GENERATED ALWAYS AS (ST_SetSRID(ST_MakePoint(lon, lat), 4326)) STORED")
            op.execute(f"CREATE INDEX ix_{table}_geom ON {table} USING GIST (geom)")


def downgrade() -> None:
    for table in ("seed_state", "prediction_log", "saved_plans", "farms", "users", "soil_points",
                  "mandi_prices", "mandis", "districts"):
        op.drop_table(table)
