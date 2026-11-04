"""predictive analytics evaluation metadata

Revision ID: 20261009_09
Revises: 20261009_08
"""

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql


revision = "20261009_09"
down_revision = "20261009_08"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column("proses_prediksi", sa.Column("id_produk", sa.Integer(), nullable=True))
    op.add_column(
        "proses_prediksi",
        sa.Column("metrik_evaluasi", postgresql.JSONB(), nullable=True),
    )
    op.add_column(
        "proses_prediksi",
        sa.Column("status", sa.String(20), nullable=False, server_default="SELESAI"),
    )
    op.add_column("proses_prediksi", sa.Column("pesan", sa.Text(), nullable=True))
    op.create_foreign_key(
        "fk_proses_prediksi_produk",
        "proses_prediksi",
        "produk",
        ["id_produk"],
        ["id_produk"],
    )
    op.create_check_constraint(
        "chk_model_algoritma",
        "model_prediksi",
        "algoritma IN ('LINEAR_REGRESSION','RANDOM_FOREST','ARIMA')",
    )
    op.create_check_constraint(
        "chk_proses_status",
        "proses_prediksi",
        "status IN ('SELESAI','GAGAL')",
    )


def downgrade() -> None:
    op.drop_constraint("chk_proses_status", "proses_prediksi", type_="check")
    op.drop_constraint("chk_model_algoritma", "model_prediksi", type_="check")
    op.drop_constraint("fk_proses_prediksi_produk", "proses_prediksi", type_="foreignkey")
    op.drop_column("proses_prediksi", "pesan")
    op.drop_column("proses_prediksi", "status")
    op.drop_column("proses_prediksi", "metrik_evaluasi")
    op.drop_column("proses_prediksi", "id_produk")
