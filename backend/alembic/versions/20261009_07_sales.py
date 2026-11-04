"""sales workflow permissions and document sequence"""

from alembic import op
import sqlalchemy as sa


revision = "20261009_07"
down_revision = "20261006_06"
branch_labels = None
depends_on = None


SALES_PERMISSIONS = (
    ("sales.create", "Buat penjualan"),
    ("sales.update", "Ubah penjualan draft"),
    ("sales.complete", "Selesaikan penjualan dan keluarkan stok"),
    ("sales.cancel", "Batalkan penjualan"),
)


def upgrade() -> None:
    op.execute("CREATE SEQUENCE IF NOT EXISTS sale_number_seq START WITH 1")
    inspector = sa.inspect(op.get_bind())
    sale_columns = {column["name"] for column in inspector.get_columns("penjualan")}
    if "catatan" not in sale_columns:
        op.add_column("penjualan", sa.Column("catatan", sa.Text()))

    for code, name in SALES_PERMISSIONS:
        op.execute(
            sa.text(
                """
                INSERT INTO permission (kode,nama,grup)
                VALUES (:code,:name,'Transaksi')
                ON CONFLICT (kode) DO NOTHING
                """
            ).bindparams(code=code, name=name)
        )

    op.execute(
        """
        INSERT INTO role_permission (id_role,id_permission)
        SELECT r.id_role,p.id_permission
        FROM role r CROSS JOIN permission p
        WHERE r.nama_role IN ('SUPERADMIN','ADMIN')
          AND p.kode IN ('sales.create','sales.update','sales.complete','sales.cancel')
        ON CONFLICT DO NOTHING
        """
    )
    op.execute(
        """
        INSERT INTO role_permission (id_role,id_permission)
        SELECT r.id_role,p.id_permission
        FROM role r CROSS JOIN permission p
        WHERE r.nama_role='OWNER'
          AND p.kode IN ('sales.create','sales.update','sales.complete','sales.cancel')
        ON CONFLICT DO NOTHING
        """
    )


def downgrade() -> None:
    op.execute(
        """
        DELETE FROM role_permission
        WHERE id_permission IN (
          SELECT id_permission FROM permission
          WHERE kode IN ('sales.create','sales.update','sales.complete','sales.cancel')
        )
        """
    )
    op.execute(
        "DELETE FROM permission WHERE kode IN ('sales.create','sales.update','sales.complete','sales.cancel')"
    )
    inspector = sa.inspect(op.get_bind())
    sale_columns = {column["name"] for column in inspector.get_columns("penjualan")}
    if "catatan" in sale_columns:
        op.drop_column("penjualan", "catatan")
    op.execute("DROP SEQUENCE IF EXISTS sale_number_seq")
