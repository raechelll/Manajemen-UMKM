"""resource-specific soft delete foundation"""

from alembic import op
import sqlalchemy as sa


revision = "20261005_05"
down_revision = "20261005_04"
branch_labels = None
depends_on = None

TABLES = (
    "produk", "kategori_produk", "satuan", "supplier", "gudang", "pelanggan",
    "pengguna", "perangkat_iot", "sensor", "ambang_sensor", "model_prediksi",
)

UNIQUE_CONSTRAINTS = (
    ("pengguna", "pengguna_email_key", "email"),
    ("kategori_produk", "kategori_produk_nama_kategori_key", "nama_kategori"),
    ("produk", "produk_kode_produk_key", "kode_produk"),
    ("perangkat_iot", "perangkat_iot_kode_perangkat_key", "kode_perangkat"),
    ("sensor", "sensor_kode_sensor_key", "kode_sensor"),
)


def upgrade() -> None:
    for table in TABLES:
        op.add_column(table, sa.Column("deleted_at", sa.DateTime(timezone=True), nullable=True))
        op.add_column(table, sa.Column("deleted_by", sa.Integer(), nullable=True))
        op.create_foreign_key(f"fk_{table}_deleted_by", table, "pengguna", ["deleted_by"], ["id_pengguna"], ondelete="SET NULL")
        op.create_index(f"ix_{table}_deleted_at", table, ["deleted_at"])
    for table, constraint, column in UNIQUE_CONSTRAINTS:
        op.drop_constraint(constraint, table, type_="unique")
        op.create_index(f"uq_{table}_{column}_active", table, [column], unique=True, postgresql_where=sa.text("deleted_at IS NULL"))


def downgrade() -> None:
    for table, constraint, column in reversed(UNIQUE_CONSTRAINTS):
        op.drop_index(f"uq_{table}_{column}_active", table_name=table)
        op.create_unique_constraint(constraint, table, [column])
    for table in reversed(TABLES):
        op.drop_index(f"ix_{table}_deleted_at", table_name=table)
        op.drop_constraint(f"fk_{table}_deleted_by", table, type_="foreignkey")
        op.drop_column(table, "deleted_by")
        op.drop_column(table, "deleted_at")
