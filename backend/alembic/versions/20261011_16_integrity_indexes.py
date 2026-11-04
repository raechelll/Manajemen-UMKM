"""targeted integrity and query indexes

Revision ID: 20261011_16
Revises: 20261010_15
"""

from alembic import op


revision = "20261011_16"
down_revision = "20261010_15"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute(
        """
        ALTER TABLE produk ADD CONSTRAINT chk_produk_toleransi_order
          CHECK (toleransi_iot_persen IS NULL OR batas_kritis_iot_persen IS NULL
                 OR batas_kritis_iot_persen > toleransi_iot_persen);

        CREATE INDEX idx_pembelian_status_tanggal
          ON pembelian(status,tanggal_pembelian DESC);
        CREATE INDEX idx_penjualan_status_tanggal
          ON penjualan(status,tanggal_penjualan DESC);
        CREATE INDEX idx_detail_pembelian_parent
          ON detail_pembelian(id_pembelian,id_produk);
        CREATE INDEX idx_detail_penjualan_parent
          ON detail_penjualan(id_penjualan,id_produk);
        CREATE INDEX idx_supplier_produk_product
          ON supplier_produk(id_produk,id_supplier);
        CREATE INDEX idx_sensor_device_product
          ON sensor(id_perangkat,id_produk) WHERE deleted_at IS NULL;
        CREATE INDEX idx_ambang_sensor_active
          ON ambang_sensor(id_sensor,berlaku_mulai DESC) WHERE deleted_at IS NULL;
        CREATE INDEX idx_hasil_prediksi_proses
          ON hasil_prediksi(id_proses_prediksi,id_produk,tanggal_prediksi);
        CREATE INDEX idx_restock_status
          ON rekomendasi_restok(status,tanggal_rekomendasi DESC);
        """
    )


def downgrade() -> None:
    op.execute(
        """
        DROP INDEX idx_restock_status;
        DROP INDEX idx_hasil_prediksi_proses;
        DROP INDEX idx_ambang_sensor_active;
        DROP INDEX idx_sensor_device_product;
        DROP INDEX idx_supplier_produk_product;
        DROP INDEX idx_detail_penjualan_parent;
        DROP INDEX idx_detail_pembelian_parent;
        DROP INDEX idx_penjualan_status_tanggal;
        DROP INDEX idx_pembelian_status_tanggal;
        ALTER TABLE produk DROP CONSTRAINT chk_produk_toleransi_order;
        """
    )
