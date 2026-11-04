"""configurable IoT stock comparison tolerances

Revision ID: 20261009_10
Revises: 20261009_09
"""

from alembic import op
import sqlalchemy as sa


revision = "20261009_10"
down_revision = "20261009_09"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column("produk", sa.Column("toleransi_iot_persen", sa.Numeric(6, 2), nullable=True))
    op.add_column("produk", sa.Column("batas_kritis_iot_persen", sa.Numeric(6, 2), nullable=True))
    op.create_check_constraint(
        "chk_produk_toleransi_iot",
        "produk",
        "toleransi_iot_persen IS NULL OR (toleransi_iot_persen > 0 AND toleransi_iot_persen <= 100)",
    )
    op.create_check_constraint(
        "chk_produk_kritis_iot",
        "produk",
        "batas_kritis_iot_persen IS NULL OR (batas_kritis_iot_persen > 0 AND batas_kritis_iot_persen <= 100)",
    )
    op.execute("""
        INSERT INTO pengaturan_sistem (kunci,nilai)
        VALUES ('iot_stock_tolerance_percent','5'),('iot_stock_critical_percent','10')
        ON CONFLICT (kunci) DO NOTHING
    """)


def downgrade() -> None:
    op.execute("DELETE FROM pengaturan_sistem WHERE kunci IN ('iot_stock_tolerance_percent','iot_stock_critical_percent')")
    op.drop_constraint("chk_produk_kritis_iot", "produk", type_="check")
    op.drop_constraint("chk_produk_toleransi_iot", "produk", type_="check")
    op.drop_column("produk", "batas_kritis_iot_persen")
    op.drop_column("produk", "toleransi_iot_persen")
