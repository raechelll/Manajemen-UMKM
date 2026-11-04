"""store browser location on activity logs"""

from alembic import op
import sqlalchemy as sa


revision = "20261005_04"
down_revision = "20261005_03"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column("log_aktivitas", sa.Column("latitude", sa.Numeric(9, 6), nullable=True))
    op.add_column("log_aktivitas", sa.Column("longitude", sa.Numeric(9, 6), nullable=True))


def downgrade() -> None:
    op.drop_column("log_aktivitas", "longitude")
    op.drop_column("log_aktivitas", "latitude")
