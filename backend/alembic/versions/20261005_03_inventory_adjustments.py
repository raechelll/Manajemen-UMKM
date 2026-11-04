"""inventory adjustments and traceable stock movement references"""

from alembic import op
import sqlalchemy as sa

revision = "20261005_03"
down_revision = "20261005_02"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("CREATE SEQUENCE IF NOT EXISTS adjustment_number_seq START WITH 1")
    op.create_table(
        "penyesuaian_stok",
        sa.Column("id_penyesuaian", sa.Integer(), primary_key=True),
        sa.Column("nomor_penyesuaian", sa.String(50), nullable=False, unique=True),
        sa.Column("id_produk", sa.Integer(), sa.ForeignKey("produk.id_produk"), nullable=False),
        sa.Column("id_gudang", sa.Integer(), sa.ForeignKey("gudang.id_gudang"), nullable=False),
        sa.Column("id_pengguna", sa.Integer(), sa.ForeignKey("pengguna.id_pengguna"), nullable=False),
        sa.Column("jenis_penyesuaian", sa.String(30), nullable=False),
        sa.Column("jumlah", sa.Numeric(15, 2), nullable=False),
        sa.Column("alasan", sa.String(80), nullable=False),
        sa.Column("catatan", sa.Text()),
        sa.Column("dibuat_pada", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.CheckConstraint("jenis_penyesuaian IN ('PENYESUAIAN_MASUK','PENYESUAIAN_KELUAR')", name="chk_penyesuaian_jenis"),
        sa.CheckConstraint("jumlah > 0", name="chk_penyesuaian_jumlah"),
    )
    op.create_index("ix_penyesuaian_produk_gudang", "penyesuaian_stok", ["id_produk", "id_gudang"])
    op.create_index("ix_penyesuaian_waktu", "penyesuaian_stok", ["dibuat_pada"])
    op.add_column("pergerakan_stok", sa.Column("id_detail_penerimaan", sa.Integer(), nullable=True))
    op.add_column("pergerakan_stok", sa.Column("id_penyesuaian", sa.Integer(), nullable=True))
    op.create_foreign_key("fk_pergerakan_detail_penerimaan", "pergerakan_stok", "detail_penerimaan_barang", ["id_detail_penerimaan"], ["id_detail_penerimaan"])
    op.create_foreign_key("fk_pergerakan_penyesuaian", "pergerakan_stok", "penyesuaian_stok", ["id_penyesuaian"], ["id_penyesuaian"])
    op.drop_constraint("chk_pergerakan_referensi", "pergerakan_stok", type_="check")
    op.create_check_constraint("chk_pergerakan_referensi", "pergerakan_stok", "num_nonnulls(id_detail_pembelian,id_detail_penjualan,id_penyesuaian) <= 1")


def downgrade() -> None:
    op.drop_constraint("chk_pergerakan_referensi", "pergerakan_stok", type_="check")
    op.create_check_constraint("chk_pergerakan_referensi", "pergerakan_stok", "NOT (id_detail_pembelian IS NOT NULL AND id_detail_penjualan IS NOT NULL)")
    op.drop_column("pergerakan_stok", "id_penyesuaian")
    op.drop_column("pergerakan_stok", "id_detail_penerimaan")
    op.drop_table("penyesuaian_stok")
    op.execute("DROP SEQUENCE IF EXISTS adjustment_number_seq")
