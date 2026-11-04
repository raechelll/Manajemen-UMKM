"""complete base supply-chain schema for clean installations

Revision ID: 20261005_00
Revises: none

The project originally started from an imported database, so the first
Alembic revision only added administration tables.  This revision makes the
historical chain self-contained without changing an already-upgraded database:
databases currently at a descendant revision treat this as an applied ancestor.
"""

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql


revision = "20261005_00"
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "role",
        sa.Column("id_role", sa.Integer(), primary_key=True),
        sa.Column("nama_role", sa.String(50), nullable=False, unique=True),
        sa.Column("deskripsi", sa.String(255)),
    )
    op.create_table(
        "pengguna",
        sa.Column("id_pengguna", sa.Integer(), primary_key=True),
        sa.Column("id_role", sa.Integer(), sa.ForeignKey("role.id_role"), nullable=False),
        sa.Column("nama", sa.String(120), nullable=False),
        sa.Column("email", sa.String(160), nullable=False),
        sa.Column("password_hash", sa.String(255), nullable=False),
        sa.Column("is_aktif", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.Column("terakhir_login", sa.DateTime(timezone=True)),
        sa.Column("dibuat_pada", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.Column("diperbarui_pada", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.UniqueConstraint("email", name="pengguna_email_key"),
    )
    op.create_table(
        "kategori_produk",
        sa.Column("id_kategori", sa.Integer(), primary_key=True),
        sa.Column("nama_kategori", sa.String(100), nullable=False),
        sa.UniqueConstraint("nama_kategori", name="kategori_produk_nama_kategori_key"),
    )
    op.create_table(
        "satuan",
        sa.Column("id_satuan", sa.Integer(), primary_key=True),
        sa.Column("nama_satuan", sa.String(50), nullable=False),
        sa.Column("simbol", sa.String(20)),
    )
    op.create_table(
        "supplier",
        sa.Column("id_supplier", sa.Integer(), primary_key=True),
        sa.Column("nama_supplier", sa.String(150), nullable=False),
        sa.Column("telepon", sa.String(30)),
        sa.Column("email", sa.String(100)),
        sa.Column("alamat", sa.Text()),
    )
    op.create_table(
        "gudang",
        sa.Column("id_gudang", sa.Integer(), primary_key=True),
        sa.Column("nama_gudang", sa.String(100), nullable=False),
        sa.Column("alamat", sa.Text()),
        sa.Column("keterangan", sa.Text()),
    )
    op.create_table(
        "pelanggan",
        sa.Column("id_pelanggan", sa.Integer(), primary_key=True),
        sa.Column("nama_pelanggan", sa.String(150), nullable=False),
        sa.Column("telepon", sa.String(30)),
        sa.Column("email", sa.String(100)),
        sa.Column("alamat", sa.Text()),
    )
    op.create_table(
        "produk",
        sa.Column("id_produk", sa.Integer(), primary_key=True),
        sa.Column("id_kategori", sa.Integer(), sa.ForeignKey("kategori_produk.id_kategori"), nullable=False),
        sa.Column("id_satuan", sa.Integer(), sa.ForeignKey("satuan.id_satuan"), nullable=False),
        sa.Column("kode_produk", sa.String(30), nullable=False),
        sa.Column("nama_produk", sa.String(150), nullable=False),
        sa.Column("jenis_produk", sa.String(20), nullable=False),
        sa.Column("stok_minimum", sa.Numeric(15, 2), nullable=False, server_default="0"),
        sa.Column("is_aktif", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.CheckConstraint("jenis_produk IN ('BAHAN_BAKU','BARANG_JADI','KEMASAN')", name="chk_produk_jenis"),
        sa.CheckConstraint("stok_minimum >= 0", name="chk_produk_stok_minimum"),
        sa.UniqueConstraint("kode_produk", name="produk_kode_produk_key"),
    )
    op.create_table(
        "supplier_produk",
        sa.Column("id_supplier_produk", sa.Integer(), primary_key=True),
        sa.Column("id_supplier", sa.Integer(), sa.ForeignKey("supplier.id_supplier"), nullable=False),
        sa.Column("id_produk", sa.Integer(), sa.ForeignKey("produk.id_produk"), nullable=False),
        sa.Column("harga_beli", sa.Numeric(15, 2)),
        sa.Column("lead_time_hari", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("is_supplier_utama", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.CheckConstraint("harga_beli IS NULL OR harga_beli >= 0", name="chk_supplier_produk_harga"),
        sa.CheckConstraint("lead_time_hari >= 0", name="chk_supplier_produk_lead_time"),
        sa.UniqueConstraint("id_supplier", "id_produk", name="uq_supplier_produk"),
    )
    op.create_table(
        "pembelian",
        sa.Column("id_pembelian", sa.Integer(), primary_key=True),
        sa.Column("id_supplier", sa.Integer(), sa.ForeignKey("supplier.id_supplier"), nullable=False),
        sa.Column("id_gudang", sa.Integer(), sa.ForeignKey("gudang.id_gudang"), nullable=False),
        sa.Column("id_pengguna", sa.Integer(), sa.ForeignKey("pengguna.id_pengguna"), nullable=False),
        sa.Column("nomor_pembelian", sa.String(50), nullable=False, unique=True),
        sa.Column("tanggal_pembelian", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.Column("status", sa.String(20), nullable=False, server_default="DRAFT"),
        sa.Column("catatan", sa.Text()),
        sa.CheckConstraint("status IN ('DRAFT','DIPESAN','DITERIMA','DIBATALKAN')", name="chk_pembelian_status"),
    )
    op.create_table(
        "detail_pembelian",
        sa.Column("id_detail_pembelian", sa.Integer(), primary_key=True),
        sa.Column("id_pembelian", sa.Integer(), sa.ForeignKey("pembelian.id_pembelian", ondelete="CASCADE"), nullable=False),
        sa.Column("id_produk", sa.Integer(), sa.ForeignKey("produk.id_produk"), nullable=False),
        sa.Column("jumlah", sa.Numeric(15, 2), nullable=False),
        sa.Column("harga_satuan", sa.Numeric(15, 2), nullable=False),
        sa.CheckConstraint("jumlah > 0", name="chk_detail_pembelian_jumlah"),
        sa.CheckConstraint("harga_satuan >= 0", name="chk_detail_pembelian_harga"),
    )
    op.create_table(
        "penjualan",
        sa.Column("id_penjualan", sa.Integer(), primary_key=True),
        sa.Column("id_pelanggan", sa.Integer(), sa.ForeignKey("pelanggan.id_pelanggan")),
        sa.Column("id_gudang", sa.Integer(), sa.ForeignKey("gudang.id_gudang"), nullable=False),
        sa.Column("id_pengguna", sa.Integer(), sa.ForeignKey("pengguna.id_pengguna"), nullable=False),
        sa.Column("nomor_penjualan", sa.String(50), nullable=False, unique=True),
        sa.Column("tanggal_penjualan", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.Column("status", sa.String(20), nullable=False, server_default="DRAFT"),
        sa.CheckConstraint("status IN ('DRAFT','SELESAI','DIBATALKAN')", name="chk_penjualan_status"),
    )
    op.create_table(
        "detail_penjualan",
        sa.Column("id_detail_penjualan", sa.Integer(), primary_key=True),
        sa.Column("id_penjualan", sa.Integer(), sa.ForeignKey("penjualan.id_penjualan", ondelete="CASCADE"), nullable=False),
        sa.Column("id_produk", sa.Integer(), sa.ForeignKey("produk.id_produk"), nullable=False),
        sa.Column("jumlah", sa.Numeric(15, 2), nullable=False),
        sa.Column("harga_satuan", sa.Numeric(15, 2), nullable=False),
        sa.CheckConstraint("jumlah > 0", name="chk_detail_penjualan_jumlah"),
        sa.CheckConstraint("harga_satuan >= 0", name="chk_detail_penjualan_harga"),
    )
    op.create_table(
        "pergerakan_stok",
        sa.Column("id_pergerakan", sa.BigInteger(), primary_key=True),
        sa.Column("id_produk", sa.Integer(), sa.ForeignKey("produk.id_produk"), nullable=False),
        sa.Column("id_gudang", sa.Integer(), sa.ForeignKey("gudang.id_gudang"), nullable=False),
        sa.Column("id_pengguna", sa.Integer(), sa.ForeignKey("pengguna.id_pengguna")),
        sa.Column("id_detail_pembelian", sa.Integer(), sa.ForeignKey("detail_pembelian.id_detail_pembelian")),
        sa.Column("id_detail_penjualan", sa.Integer(), sa.ForeignKey("detail_penjualan.id_detail_penjualan")),
        sa.Column("jenis_pergerakan", sa.String(30), nullable=False),
        sa.Column("jumlah", sa.Numeric(15, 2), nullable=False),
        sa.Column("waktu_pergerakan", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.Column("keterangan", sa.Text()),
        sa.CheckConstraint("jenis_pergerakan IN ('MASUK','KELUAR','PENYESUAIAN_MASUK','PENYESUAIAN_KELUAR')", name="chk_pergerakan_jenis"),
        sa.CheckConstraint("jumlah > 0", name="chk_pergerakan_jumlah"),
        sa.CheckConstraint("NOT (id_detail_pembelian IS NOT NULL AND id_detail_penjualan IS NOT NULL)", name="chk_pergerakan_referensi"),
    )
    op.create_index("idx_pergerakan_produk_gudang", "pergerakan_stok", ["id_produk", "id_gudang"])
    op.create_index("idx_pergerakan_waktu", "pergerakan_stok", ["waktu_pergerakan"])

    op.create_table(
        "jenis_sensor",
        sa.Column("id_jenis_sensor", sa.Integer(), primary_key=True),
        sa.Column("nama_jenis", sa.String(100), nullable=False, unique=True),
        sa.Column("satuan_ukur", sa.String(30)),
    )
    op.create_table(
        "perangkat_iot",
        sa.Column("id_perangkat", sa.Integer(), primary_key=True),
        sa.Column("id_gudang", sa.Integer(), sa.ForeignKey("gudang.id_gudang"), nullable=False),
        sa.Column("kode_perangkat", sa.String(50), nullable=False),
        sa.Column("nama_perangkat", sa.String(100), nullable=False),
        sa.Column("tipe_perangkat", sa.String(100)),
        sa.Column("status", sa.String(20), nullable=False, server_default="AKTIF"),
        sa.Column("waktu_terakhir_online", sa.DateTime(timezone=True)),
        sa.CheckConstraint("status IN ('AKTIF','NONAKTIF','GANGGUAN')", name="chk_perangkat_status"),
        sa.UniqueConstraint("kode_perangkat", name="perangkat_iot_kode_perangkat_key"),
    )
    op.create_table(
        "sensor",
        sa.Column("id_sensor", sa.Integer(), primary_key=True),
        sa.Column("id_perangkat", sa.Integer(), sa.ForeignKey("perangkat_iot.id_perangkat"), nullable=False),
        sa.Column("id_jenis_sensor", sa.Integer(), sa.ForeignKey("jenis_sensor.id_jenis_sensor"), nullable=False),
        sa.Column("id_produk", sa.Integer(), sa.ForeignKey("produk.id_produk")),
        sa.Column("kode_sensor", sa.String(50), nullable=False),
        sa.Column("nama_sensor", sa.String(100)),
        sa.Column("is_aktif", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.UniqueConstraint("kode_sensor", name="sensor_kode_sensor_key"),
    )
    op.create_table(
        "pembacaan_sensor",
        sa.Column("id_pembacaan", sa.BigInteger(), primary_key=True),
        sa.Column("id_sensor", sa.Integer(), sa.ForeignKey("sensor.id_sensor"), nullable=False),
        sa.Column("nilai", sa.Numeric(15, 4), nullable=False),
        sa.Column("waktu_baca", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.Column("sumber_data", sa.String(20), nullable=False, server_default="IOT"),
        sa.CheckConstraint("sumber_data IN ('IOT','SIMULASI','MANUAL')", name="chk_pembacaan_sumber"),
    )
    op.create_index("idx_sensor_waktu", "pembacaan_sensor", ["id_sensor", "waktu_baca"])
    op.create_table(
        "ambang_sensor",
        sa.Column("id_ambang", sa.Integer(), primary_key=True),
        sa.Column("id_sensor", sa.Integer(), sa.ForeignKey("sensor.id_sensor"), nullable=False),
        sa.Column("nilai_minimum", sa.Numeric(15, 4)),
        sa.Column("nilai_maksimum", sa.Numeric(15, 4)),
        sa.Column("berlaku_mulai", sa.DateTime(timezone=True), nullable=False),
        sa.Column("berlaku_sampai", sa.DateTime(timezone=True)),
        sa.CheckConstraint("nilai_minimum IS NULL OR nilai_maksimum IS NULL OR nilai_minimum <= nilai_maksimum", name="chk_ambang_sensor_nilai"),
        sa.CheckConstraint("berlaku_sampai IS NULL OR berlaku_sampai > berlaku_mulai", name="chk_ambang_sensor_waktu"),
    )

    op.create_table(
        "model_prediksi",
        sa.Column("id_model", sa.Integer(), primary_key=True),
        sa.Column("nama_model", sa.String(100), nullable=False),
        sa.Column("algoritma", sa.String(100), nullable=False),
        sa.Column("versi", sa.String(30)),
        sa.Column("parameter_model", postgresql.JSONB()),
        sa.Column("is_aktif", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.Column("tanggal_dibuat", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
    )
    op.create_table(
        "proses_prediksi",
        sa.Column("id_proses_prediksi", sa.BigInteger(), primary_key=True),
        sa.Column("id_model", sa.Integer(), sa.ForeignKey("model_prediksi.id_model"), nullable=False),
        sa.Column("id_pengguna", sa.Integer(), sa.ForeignKey("pengguna.id_pengguna")),
        sa.Column("tanggal_proses", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.Column("data_mulai", sa.Date(), nullable=False),
        sa.Column("data_sampai", sa.Date(), nullable=False),
        sa.Column("horizon_hari", sa.Integer(), nullable=False),
        sa.CheckConstraint("data_sampai >= data_mulai", name="chk_proses_prediksi_tanggal"),
        sa.CheckConstraint("horizon_hari > 0", name="chk_proses_prediksi_horizon"),
    )
    op.create_table(
        "hasil_prediksi",
        sa.Column("id_hasil_prediksi", sa.BigInteger(), primary_key=True),
        sa.Column("id_proses_prediksi", sa.BigInteger(), sa.ForeignKey("proses_prediksi.id_proses_prediksi"), nullable=False),
        sa.Column("id_produk", sa.Integer(), sa.ForeignKey("produk.id_produk"), nullable=False),
        sa.Column("tanggal_prediksi", sa.Date(), nullable=False),
        sa.Column("jumlah_prediksi", sa.Numeric(15, 2), nullable=False),
        sa.Column("batas_bawah", sa.Numeric(15, 2)),
        sa.Column("batas_atas", sa.Numeric(15, 2)),
        sa.CheckConstraint("jumlah_prediksi >= 0", name="chk_hasil_prediksi_jumlah"),
        sa.CheckConstraint("batas_bawah IS NULL OR batas_atas IS NULL OR batas_bawah <= batas_atas", name="chk_hasil_prediksi_batas"),
    )
    op.create_index("idx_hasil_prediksi_produk_tanggal", "hasil_prediksi", ["id_produk", "tanggal_prediksi"])
    op.create_table(
        "rekomendasi_restok",
        sa.Column("id_rekomendasi", sa.BigInteger(), primary_key=True),
        sa.Column("id_hasil_prediksi", sa.BigInteger(), sa.ForeignKey("hasil_prediksi.id_hasil_prediksi"), nullable=False),
        sa.Column("id_supplier_produk", sa.Integer(), sa.ForeignKey("supplier_produk.id_supplier_produk")),
        sa.Column("jumlah_disarankan", sa.Numeric(15, 2), nullable=False),
        sa.Column("status", sa.String(20), nullable=False, server_default="BARU"),
        sa.Column("alasan", sa.Text()),
        sa.Column("tanggal_rekomendasi", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.CheckConstraint("jumlah_disarankan > 0", name="chk_rekomendasi_jumlah"),
        sa.CheckConstraint("status IN ('BARU','DISETUJUI','DITOLAK','DIPROSES')", name="chk_rekomendasi_status"),
    )


def downgrade() -> None:
    for table in (
        "rekomendasi_restok", "hasil_prediksi", "proses_prediksi", "model_prediksi",
        "ambang_sensor", "pembacaan_sensor", "sensor", "perangkat_iot", "jenis_sensor",
        "pergerakan_stok", "detail_penjualan", "penjualan", "detail_pembelian",
        "pembelian", "supplier_produk", "produk", "pelanggan", "gudang",
        "supplier", "satuan", "kategori_produk", "pengguna", "role",
    ):
        op.drop_table(table)
