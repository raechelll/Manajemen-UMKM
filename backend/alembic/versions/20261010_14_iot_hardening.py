"""IoT device and calibration hardening

Revision ID: 20261010_14
Revises: 20261009_13
"""

from alembic import op


revision = "20261010_14"
down_revision = "20261009_13"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute(
        """
        ALTER TABLE perangkat_iot
          ADD COLUMN firmware_version VARCHAR(30),
          ADD COLUMN alasan_boot VARCHAR(80),
          ADD COLUMN status_sensor JSONB NOT NULL DEFAULT '{}'::jsonb,
          ADD COLUMN heartbeat_terakhir TIMESTAMPTZ;

        ALTER TABLE sensor
          ADD COLUMN calibrated_at TIMESTAMPTZ,
          ADD COLUMN calibration_factor NUMERIC(20,8),
          ADD COLUMN calibration_reference VARCHAR(255),
          ADD COLUMN calibration_operator VARCHAR(120);

        ALTER TABLE pembacaan_sensor
          ADD COLUMN nilai_raw NUMERIC(20,4);
        """
    )


def downgrade() -> None:
    op.execute(
        """
        ALTER TABLE pembacaan_sensor DROP COLUMN nilai_raw;
        ALTER TABLE sensor
          DROP COLUMN calibration_operator,
          DROP COLUMN calibration_reference,
          DROP COLUMN calibration_factor,
          DROP COLUMN calibrated_at;
        ALTER TABLE perangkat_iot
          DROP COLUMN heartbeat_terakhir,
          DROP COLUMN status_sensor,
          DROP COLUMN alasan_boot,
          DROP COLUMN firmware_version;
        """
    )
