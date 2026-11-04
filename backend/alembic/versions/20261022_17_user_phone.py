"""Add optional phone number to user profiles.

Revision ID: 20261022_17
Revises: 20261011_16
"""
from alembic import op
import sqlalchemy as sa

revision = "20261022_17"
down_revision = "20261011_16"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column("pengguna", sa.Column("telepon", sa.String(length=30), nullable=True))


def downgrade() -> None:
    op.drop_column("pengguna", "telepon")
