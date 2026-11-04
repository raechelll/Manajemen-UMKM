"""IoT hardware readiness settings

Revision ID: 20261009_12
Revises: 20261009_11
"""

from alembic import op


revision = "20261009_12"
down_revision = "20261009_11"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute(
        """
        INSERT INTO pengaturan_sistem (kunci,nilai)
        VALUES ('iot_device_offline_minutes','5')
        ON CONFLICT (kunci) DO NOTHING
        """
    )


def downgrade() -> None:
    op.execute("DELETE FROM pengaturan_sistem WHERE kunci='iot_device_offline_minutes'")
