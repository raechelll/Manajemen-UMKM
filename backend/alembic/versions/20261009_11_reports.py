"""reports read permission

Revision ID: 20261009_11
Revises: 20261009_10
"""

from alembic import op


revision = "20261009_11"
down_revision = "20261009_10"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute(
        """
        INSERT INTO permission (kode,nama,grup)
        VALUES ('reports.read','Lihat dan ekspor laporan','Laporan')
        ON CONFLICT (kode) DO NOTHING
        """
    )
    op.execute(
        """
        INSERT INTO role_permission (id_role,id_permission)
        SELECT r.id_role,p.id_permission
        FROM role r CROSS JOIN permission p
        WHERE r.nama_role IN ('SUPERADMIN','ADMIN','OWNER','DATA_ANALYST')
          AND p.kode='reports.read'
        ON CONFLICT DO NOTHING
        """
    )


def downgrade() -> None:
    op.execute(
        "DELETE FROM role_permission WHERE id_permission IN (SELECT id_permission FROM permission WHERE kode='reports.read')"
    )
    op.execute("DELETE FROM permission WHERE kode='reports.read'")
