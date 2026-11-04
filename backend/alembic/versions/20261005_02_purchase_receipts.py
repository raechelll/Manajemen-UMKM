"""purchase receipts and concurrency-safe document numbers"""

from alembic import op
import sqlalchemy as sa

revision = "20261005_02"
down_revision = "20261005_01"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("CREATE SEQUENCE IF NOT EXISTS purchase_number_seq START WITH 1")
    op.execute("CREATE SEQUENCE IF NOT EXISTS receipt_number_seq START WITH 1")
    op.create_table(
        "penerimaan_barang",
        sa.Column("id_penerimaan", sa.Integer(), primary_key=True),
        sa.Column("id_pembelian", sa.Integer(), sa.ForeignKey("pembelian.id_pembelian"), nullable=False),
        sa.Column("id_pengguna", sa.Integer(), sa.ForeignKey("pengguna.id_pengguna"), nullable=False),
        sa.Column("nomor_penerimaan", sa.String(50), nullable=False, unique=True),
        sa.Column("tanggal_penerimaan", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.Column("catatan", sa.Text()),
    )
    op.create_index("ix_penerimaan_pembelian", "penerimaan_barang", ["id_pembelian"])
    op.create_index("ix_penerimaan_tanggal", "penerimaan_barang", ["tanggal_penerimaan"])
    op.create_table(
        "detail_penerimaan_barang",
        sa.Column("id_detail_penerimaan", sa.Integer(), primary_key=True),
        sa.Column("id_penerimaan", sa.Integer(), sa.ForeignKey("penerimaan_barang.id_penerimaan", ondelete="CASCADE"), nullable=False),
        sa.Column("id_detail_pembelian", sa.Integer(), sa.ForeignKey("detail_pembelian.id_detail_pembelian"), nullable=False),
        sa.Column("jumlah_diterima", sa.Numeric(15, 2), nullable=False),
        sa.CheckConstraint("jumlah_diterima > 0", name="chk_detail_penerimaan_jumlah"),
        sa.UniqueConstraint("id_penerimaan", "id_detail_pembelian", name="uq_penerimaan_detail_pembelian"),
    )
    op.create_index("ix_detail_penerimaan_pembelian", "detail_penerimaan_barang", ["id_detail_pembelian"])


def downgrade() -> None:
    op.drop_table("detail_penerimaan_barang")
    op.drop_table("penerimaan_barang")
    op.execute("DROP SEQUENCE IF EXISTS receipt_number_seq")
    op.execute("DROP SEQUENCE IF EXISTS purchase_number_seq")
