"""Mark the existing demo accounts.

Revision ID: 20261105_18
Revises: 20261022_17
"""
from alembic import op
import sqlalchemy as sa

revision = "20261105_18"
down_revision = "20261022_17"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column("pengguna", sa.Column("is_demo", sa.Boolean(), server_default=sa.false(), nullable=False))
    op.execute("""
        UPDATE pengguna SET is_demo = true
        WHERE email IN (
            'admin@iotumkm.local', 'staff@iotumkm.local', 'owner@iotumkm.local',
            'purchasing@iotumkm.local', 'gudang@iotumkm.local', 'analyst@iotumkm.local'
        )
    """)


def downgrade() -> None:
    op.drop_column("pengguna", "is_demo")
