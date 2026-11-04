"""Per-module deleted permissions for IoT and analytics

Revision ID: 20261009_13
Revises: 20261009_12
"""

from alembic import op


revision = "20261009_13"
down_revision = "20261009_12"
branch_labels = None
depends_on = None


PERMISSIONS = (
    ("iot.devices.deleted.read", "Lihat perangkat IoT dihapus", "IoT - Perangkat"),
    ("iot.devices.deleted.restore", "Pulihkan perangkat IoT", "IoT - Perangkat"),
    ("iot.devices.deleted.delete", "Hapus permanen perangkat IoT", "IoT - Perangkat"),
    ("iot.sensors.deleted.read", "Lihat sensor dihapus", "IoT - Sensor"),
    ("iot.sensors.deleted.restore", "Pulihkan sensor", "IoT - Sensor"),
    ("iot.sensors.deleted.delete", "Hapus permanen sensor", "IoT - Sensor"),
    ("iot.thresholds.deleted.read", "Lihat ambang sensor dihapus", "IoT - Ambang Sensor"),
    ("iot.thresholds.deleted.restore", "Pulihkan ambang sensor", "IoT - Ambang Sensor"),
    ("iot.thresholds.deleted.delete", "Hapus permanen ambang sensor", "IoT - Ambang Sensor"),
    ("analytics.models.deleted.read", "Lihat model prediksi dihapus", "Analitik - Model"),
    ("analytics.models.deleted.restore", "Pulihkan model prediksi", "Analitik - Model"),
    ("analytics.models.deleted.delete", "Hapus permanen model prediksi", "Analitik - Model"),
)


def upgrade() -> None:
    for code, name, group in PERMISSIONS:
        op.execute(
            f"""
            INSERT INTO permission (kode,nama,grup)
            VALUES ('{code}','{name}','{group}')
            ON CONFLICT (kode) DO NOTHING
            """
        )
        op.execute(
            f"""
            INSERT INTO role_permission (id_role,id_permission)
            SELECT r.id_role,p.id_permission
            FROM role r CROSS JOIN permission p
            WHERE r.nama_role IN ('SUPERADMIN','ADMIN') AND p.kode='{code}'
            ON CONFLICT DO NOTHING
            """
        )


def downgrade() -> None:
    codes = ",".join(f"'{code}'" for code, _, _ in PERMISSIONS)
    op.execute(f"DELETE FROM role_permission WHERE id_permission IN (SELECT id_permission FROM permission WHERE kode IN ({codes}))")
    op.execute(f"DELETE FROM permission WHERE kode IN ({codes})")
