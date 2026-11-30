-- SIMPAS_BACKUP_SCOPE: FULL
--
-- PostgreSQL database dump
--

\restrict 3bJljjcxNqlO3ixcuZolmxeIQaGjKAdRP6QOJPqzcOfgB1gRfwwV4awlzF5t6YA

-- Dumped from database version 17.11
-- Dumped by pg_dump version 17.11 (Debian 17.11-0+deb13u1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY public.supplier_produk DROP CONSTRAINT IF EXISTS supplier_produk_id_supplier_fkey;
ALTER TABLE IF EXISTS ONLY public.supplier_produk DROP CONSTRAINT IF EXISTS supplier_produk_id_produk_fkey;
ALTER TABLE IF EXISTS ONLY public.sensor DROP CONSTRAINT IF EXISTS sensor_id_produk_fkey;
ALTER TABLE IF EXISTS ONLY public.sensor DROP CONSTRAINT IF EXISTS sensor_id_perangkat_fkey;
ALTER TABLE IF EXISTS ONLY public.sensor DROP CONSTRAINT IF EXISTS sensor_id_jenis_sensor_fkey;
ALTER TABLE IF EXISTS ONLY public.role_permission DROP CONSTRAINT IF EXISTS role_permission_id_role_fkey;
ALTER TABLE IF EXISTS ONLY public.role_permission DROP CONSTRAINT IF EXISTS role_permission_id_permission_fkey;
ALTER TABLE IF EXISTS ONLY public.riwayat_backup_database DROP CONSTRAINT IF EXISTS riwayat_backup_database_id_pengguna_fkey;
ALTER TABLE IF EXISTS ONLY public.rekomendasi_restok DROP CONSTRAINT IF EXISTS rekomendasi_restok_id_supplier_produk_fkey;
ALTER TABLE IF EXISTS ONLY public.rekomendasi_restok DROP CONSTRAINT IF EXISTS rekomendasi_restok_id_hasil_prediksi_fkey;
ALTER TABLE IF EXISTS ONLY public.proses_prediksi DROP CONSTRAINT IF EXISTS proses_prediksi_id_pengguna_fkey;
ALTER TABLE IF EXISTS ONLY public.proses_prediksi DROP CONSTRAINT IF EXISTS proses_prediksi_id_model_fkey;
ALTER TABLE IF EXISTS ONLY public.produk DROP CONSTRAINT IF EXISTS produk_id_satuan_fkey;
ALTER TABLE IF EXISTS ONLY public.produk DROP CONSTRAINT IF EXISTS produk_id_kategori_fkey;
ALTER TABLE IF EXISTS ONLY public.peringatan_sensor DROP CONSTRAINT IF EXISTS peringatan_sensor_id_sensor_fkey;
ALTER TABLE IF EXISTS ONLY public.peringatan_sensor DROP CONSTRAINT IF EXISTS peringatan_sensor_ditangani_oleh_fkey;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS pergerakan_stok_id_produk_fkey;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS pergerakan_stok_id_pengguna_fkey;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS pergerakan_stok_id_gudang_fkey;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS pergerakan_stok_id_detail_penjualan_fkey;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS pergerakan_stok_id_detail_pembelian_fkey;
ALTER TABLE IF EXISTS ONLY public.perangkat_iot DROP CONSTRAINT IF EXISTS perangkat_iot_id_gudang_fkey;
ALTER TABLE IF EXISTS ONLY public.penyesuaian_stok DROP CONSTRAINT IF EXISTS penyesuaian_stok_id_produk_fkey;
ALTER TABLE IF EXISTS ONLY public.penyesuaian_stok DROP CONSTRAINT IF EXISTS penyesuaian_stok_id_pengguna_fkey;
ALTER TABLE IF EXISTS ONLY public.penyesuaian_stok DROP CONSTRAINT IF EXISTS penyesuaian_stok_id_gudang_fkey;
ALTER TABLE IF EXISTS ONLY public.penjualan DROP CONSTRAINT IF EXISTS penjualan_id_pengguna_fkey;
ALTER TABLE IF EXISTS ONLY public.penjualan DROP CONSTRAINT IF EXISTS penjualan_id_pelanggan_fkey;
ALTER TABLE IF EXISTS ONLY public.penjualan DROP CONSTRAINT IF EXISTS penjualan_id_gudang_fkey;
ALTER TABLE IF EXISTS ONLY public.pengguna DROP CONSTRAINT IF EXISTS pengguna_id_role_fkey;
ALTER TABLE IF EXISTS ONLY public.penerimaan_barang DROP CONSTRAINT IF EXISTS penerimaan_barang_id_pengguna_fkey;
ALTER TABLE IF EXISTS ONLY public.penerimaan_barang DROP CONSTRAINT IF EXISTS penerimaan_barang_id_pembelian_fkey;
ALTER TABLE IF EXISTS ONLY public.pembelian DROP CONSTRAINT IF EXISTS pembelian_id_supplier_fkey;
ALTER TABLE IF EXISTS ONLY public.pembelian DROP CONSTRAINT IF EXISTS pembelian_id_pengguna_fkey;
ALTER TABLE IF EXISTS ONLY public.pembelian DROP CONSTRAINT IF EXISTS pembelian_id_gudang_fkey;
ALTER TABLE IF EXISTS ONLY public.pembacaan_sensor DROP CONSTRAINT IF EXISTS pembacaan_sensor_id_sensor_fkey;
ALTER TABLE IF EXISTS ONLY public.log_aktivitas DROP CONSTRAINT IF EXISTS log_aktivitas_id_pengguna_fkey;
ALTER TABLE IF EXISTS ONLY public.hasil_prediksi DROP CONSTRAINT IF EXISTS hasil_prediksi_id_proses_prediksi_fkey;
ALTER TABLE IF EXISTS ONLY public.hasil_prediksi DROP CONSTRAINT IF EXISTS hasil_prediksi_id_produk_fkey;
ALTER TABLE IF EXISTS ONLY public.supplier DROP CONSTRAINT IF EXISTS fk_supplier_deleted_by;
ALTER TABLE IF EXISTS ONLY public.sensor DROP CONSTRAINT IF EXISTS fk_sensor_deleted_by;
ALTER TABLE IF EXISTS ONLY public.satuan DROP CONSTRAINT IF EXISTS fk_satuan_deleted_by;
ALTER TABLE IF EXISTS ONLY public.proses_prediksi DROP CONSTRAINT IF EXISTS fk_proses_prediksi_produk;
ALTER TABLE IF EXISTS ONLY public.produk DROP CONSTRAINT IF EXISTS fk_produk_deleted_by;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS fk_pergerakan_penyesuaian;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS fk_pergerakan_detail_penerimaan;
ALTER TABLE IF EXISTS ONLY public.perangkat_iot DROP CONSTRAINT IF EXISTS fk_perangkat_iot_deleted_by;
ALTER TABLE IF EXISTS ONLY public.pengguna DROP CONSTRAINT IF EXISTS fk_pengguna_deleted_by;
ALTER TABLE IF EXISTS ONLY public.pelanggan DROP CONSTRAINT IF EXISTS fk_pelanggan_deleted_by;
ALTER TABLE IF EXISTS ONLY public.model_prediksi DROP CONSTRAINT IF EXISTS fk_model_prediksi_deleted_by;
ALTER TABLE IF EXISTS ONLY public.kategori_produk DROP CONSTRAINT IF EXISTS fk_kategori_produk_deleted_by;
ALTER TABLE IF EXISTS ONLY public.gudang DROP CONSTRAINT IF EXISTS fk_gudang_deleted_by;
ALTER TABLE IF EXISTS ONLY public.ambang_sensor DROP CONSTRAINT IF EXISTS fk_ambang_sensor_deleted_by;
ALTER TABLE IF EXISTS ONLY public.detail_penjualan DROP CONSTRAINT IF EXISTS detail_penjualan_id_produk_fkey;
ALTER TABLE IF EXISTS ONLY public.detail_penjualan DROP CONSTRAINT IF EXISTS detail_penjualan_id_penjualan_fkey;
ALTER TABLE IF EXISTS ONLY public.detail_penerimaan_barang DROP CONSTRAINT IF EXISTS detail_penerimaan_barang_id_penerimaan_fkey;
ALTER TABLE IF EXISTS ONLY public.detail_penerimaan_barang DROP CONSTRAINT IF EXISTS detail_penerimaan_barang_id_detail_pembelian_fkey;
ALTER TABLE IF EXISTS ONLY public.detail_pembelian DROP CONSTRAINT IF EXISTS detail_pembelian_id_produk_fkey;
ALTER TABLE IF EXISTS ONLY public.detail_pembelian DROP CONSTRAINT IF EXISTS detail_pembelian_id_pembelian_fkey;
ALTER TABLE IF EXISTS ONLY public.ambang_sensor DROP CONSTRAINT IF EXISTS ambang_sensor_id_sensor_fkey;
DROP INDEX IF EXISTS public.uq_sensor_kode_sensor_active;
DROP INDEX IF EXISTS public.uq_produk_kode_produk_active;
DROP INDEX IF EXISTS public.uq_perangkat_iot_kode_perangkat_active;
DROP INDEX IF EXISTS public.uq_pengguna_primary_superadmin;
DROP INDEX IF EXISTS public.uq_pengguna_email_active;
DROP INDEX IF EXISTS public.uq_pembacaan_message_id;
DROP INDEX IF EXISTS public.uq_kategori_produk_nama_kategori_active;
DROP INDEX IF EXISTS public.ix_supplier_deleted_at;
DROP INDEX IF EXISTS public.ix_sensor_deleted_at;
DROP INDEX IF EXISTS public.ix_satuan_deleted_at;
DROP INDEX IF EXISTS public.ix_produk_deleted_at;
DROP INDEX IF EXISTS public.ix_peringatan_sensor_waktu;
DROP INDEX IF EXISTS public.ix_peringatan_sensor_status;
DROP INDEX IF EXISTS public.ix_perangkat_iot_deleted_at;
DROP INDEX IF EXISTS public.ix_penyesuaian_waktu;
DROP INDEX IF EXISTS public.ix_penyesuaian_produk_gudang;
DROP INDEX IF EXISTS public.ix_pengguna_deleted_at;
DROP INDEX IF EXISTS public.ix_penerimaan_tanggal;
DROP INDEX IF EXISTS public.ix_penerimaan_pembelian;
DROP INDEX IF EXISTS public.ix_pelanggan_deleted_at;
DROP INDEX IF EXISTS public.ix_notifikasi_email_pending;
DROP INDEX IF EXISTS public.ix_model_prediksi_deleted_at;
DROP INDEX IF EXISTS public.ix_log_aktivitas_dibuat_pada;
DROP INDEX IF EXISTS public.ix_kategori_produk_deleted_at;
DROP INDEX IF EXISTS public.ix_gudang_deleted_at;
DROP INDEX IF EXISTS public.ix_detail_penerimaan_pembelian;
DROP INDEX IF EXISTS public.ix_ambang_sensor_deleted_at;
DROP INDEX IF EXISTS public.idx_supplier_produk_product;
DROP INDEX IF EXISTS public.idx_sensor_waktu;
DROP INDEX IF EXISTS public.idx_sensor_device_product;
DROP INDEX IF EXISTS public.idx_restock_status;
DROP INDEX IF EXISTS public.idx_prediksi_produk_tanggal;
DROP INDEX IF EXISTS public.idx_pergerakan_waktu;
DROP INDEX IF EXISTS public.idx_pergerakan_produk_gudang;
DROP INDEX IF EXISTS public.idx_penjualan_status_tanggal;
DROP INDEX IF EXISTS public.idx_pembelian_status_tanggal;
DROP INDEX IF EXISTS public.idx_pembacaan_diterima;
DROP INDEX IF EXISTS public.idx_log_ingest_iot_waktu;
DROP INDEX IF EXISTS public.idx_log_ingest_iot_code;
DROP INDEX IF EXISTS public.idx_hasil_prediksi_proses;
DROP INDEX IF EXISTS public.idx_hasil_prediksi_produk_tanggal;
DROP INDEX IF EXISTS public.idx_detail_penjualan_parent;
DROP INDEX IF EXISTS public.idx_detail_pembelian_parent;
DROP INDEX IF EXISTS public.idx_backup_dibuat;
DROP INDEX IF EXISTS public.idx_ambang_sensor_active;
ALTER TABLE IF EXISTS ONLY public.supplier_produk DROP CONSTRAINT IF EXISTS uq_supplier_produk;
ALTER TABLE IF EXISTS ONLY public.detail_penerimaan_barang DROP CONSTRAINT IF EXISTS uq_penerimaan_detail_pembelian;
ALTER TABLE IF EXISTS ONLY public.supplier_produk DROP CONSTRAINT IF EXISTS supplier_produk_pkey;
ALTER TABLE IF EXISTS ONLY public.supplier DROP CONSTRAINT IF EXISTS supplier_pkey;
ALTER TABLE IF EXISTS ONLY public.sensor DROP CONSTRAINT IF EXISTS sensor_pkey;
ALTER TABLE IF EXISTS ONLY public.satuan DROP CONSTRAINT IF EXISTS satuan_pkey;
ALTER TABLE IF EXISTS ONLY public.role DROP CONSTRAINT IF EXISTS role_pkey;
ALTER TABLE IF EXISTS ONLY public.role_permission DROP CONSTRAINT IF EXISTS role_permission_pkey;
ALTER TABLE IF EXISTS ONLY public.role DROP CONSTRAINT IF EXISTS role_nama_role_key;
ALTER TABLE IF EXISTS ONLY public.riwayat_backup_database DROP CONSTRAINT IF EXISTS riwayat_backup_database_pkey;
ALTER TABLE IF EXISTS ONLY public.rekomendasi_restok DROP CONSTRAINT IF EXISTS rekomendasi_restok_pkey;
ALTER TABLE IF EXISTS ONLY public.proses_prediksi DROP CONSTRAINT IF EXISTS proses_prediksi_pkey;
ALTER TABLE IF EXISTS ONLY public.produk DROP CONSTRAINT IF EXISTS produk_pkey;
ALTER TABLE IF EXISTS ONLY public.permission DROP CONSTRAINT IF EXISTS permission_pkey;
ALTER TABLE IF EXISTS ONLY public.permission DROP CONSTRAINT IF EXISTS permission_kode_key;
ALTER TABLE IF EXISTS ONLY public.peringatan_sensor DROP CONSTRAINT IF EXISTS peringatan_sensor_pkey;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS pergerakan_stok_pkey;
ALTER TABLE IF EXISTS ONLY public.perangkat_iot DROP CONSTRAINT IF EXISTS perangkat_iot_pkey;
ALTER TABLE IF EXISTS ONLY public.penyesuaian_stok DROP CONSTRAINT IF EXISTS penyesuaian_stok_pkey;
ALTER TABLE IF EXISTS ONLY public.penyesuaian_stok DROP CONSTRAINT IF EXISTS penyesuaian_stok_nomor_penyesuaian_key;
ALTER TABLE IF EXISTS ONLY public.penjualan DROP CONSTRAINT IF EXISTS penjualan_pkey;
ALTER TABLE IF EXISTS ONLY public.penjualan DROP CONSTRAINT IF EXISTS penjualan_nomor_penjualan_key;
ALTER TABLE IF EXISTS ONLY public.pengguna DROP CONSTRAINT IF EXISTS pengguna_pkey;
ALTER TABLE IF EXISTS ONLY public.pengaturan_sistem DROP CONSTRAINT IF EXISTS pengaturan_sistem_pkey;
ALTER TABLE IF EXISTS ONLY public.penerimaan_barang DROP CONSTRAINT IF EXISTS penerimaan_barang_pkey;
ALTER TABLE IF EXISTS ONLY public.penerimaan_barang DROP CONSTRAINT IF EXISTS penerimaan_barang_nomor_penerimaan_key;
ALTER TABLE IF EXISTS ONLY public.pembelian DROP CONSTRAINT IF EXISTS pembelian_pkey;
ALTER TABLE IF EXISTS ONLY public.pembelian DROP CONSTRAINT IF EXISTS pembelian_nomor_pembelian_key;
ALTER TABLE IF EXISTS ONLY public.pembacaan_sensor DROP CONSTRAINT IF EXISTS pembacaan_sensor_pkey;
ALTER TABLE IF EXISTS ONLY public.pelanggan DROP CONSTRAINT IF EXISTS pelanggan_pkey;
ALTER TABLE IF EXISTS ONLY public.notifikasi_email DROP CONSTRAINT IF EXISTS notifikasi_email_pkey;
ALTER TABLE IF EXISTS ONLY public.notifikasi_email DROP CONSTRAINT IF EXISTS notifikasi_email_event_key_recipient_key;
ALTER TABLE IF EXISTS ONLY public.model_prediksi DROP CONSTRAINT IF EXISTS model_prediksi_pkey;
ALTER TABLE IF EXISTS ONLY public.log_ingest_iot DROP CONSTRAINT IF EXISTS log_ingest_iot_pkey;
ALTER TABLE IF EXISTS ONLY public.log_aktivitas DROP CONSTRAINT IF EXISTS log_aktivitas_pkey;
ALTER TABLE IF EXISTS ONLY public.kategori_produk DROP CONSTRAINT IF EXISTS kategori_produk_pkey;
ALTER TABLE IF EXISTS ONLY public.jenis_sensor DROP CONSTRAINT IF EXISTS jenis_sensor_pkey;
ALTER TABLE IF EXISTS ONLY public.jenis_sensor DROP CONSTRAINT IF EXISTS jenis_sensor_nama_jenis_key;
ALTER TABLE IF EXISTS ONLY public.hasil_prediksi DROP CONSTRAINT IF EXISTS hasil_prediksi_pkey;
ALTER TABLE IF EXISTS ONLY public.gudang DROP CONSTRAINT IF EXISTS gudang_pkey;
ALTER TABLE IF EXISTS ONLY public.detail_penjualan DROP CONSTRAINT IF EXISTS detail_penjualan_pkey;
ALTER TABLE IF EXISTS ONLY public.detail_penerimaan_barang DROP CONSTRAINT IF EXISTS detail_penerimaan_barang_pkey;
ALTER TABLE IF EXISTS ONLY public.detail_pembelian DROP CONSTRAINT IF EXISTS detail_pembelian_pkey;
ALTER TABLE IF EXISTS ONLY public.ambang_sensor DROP CONSTRAINT IF EXISTS ambang_sensor_pkey;
ALTER TABLE IF EXISTS public.supplier_produk ALTER COLUMN id_supplier_produk DROP DEFAULT;
ALTER TABLE IF EXISTS public.supplier ALTER COLUMN id_supplier DROP DEFAULT;
ALTER TABLE IF EXISTS public.sensor ALTER COLUMN id_sensor DROP DEFAULT;
ALTER TABLE IF EXISTS public.satuan ALTER COLUMN id_satuan DROP DEFAULT;
ALTER TABLE IF EXISTS public.role ALTER COLUMN id_role DROP DEFAULT;
ALTER TABLE IF EXISTS public.rekomendasi_restok ALTER COLUMN id_rekomendasi DROP DEFAULT;
ALTER TABLE IF EXISTS public.proses_prediksi ALTER COLUMN id_proses_prediksi DROP DEFAULT;
ALTER TABLE IF EXISTS public.produk ALTER COLUMN id_produk DROP DEFAULT;
ALTER TABLE IF EXISTS public.permission ALTER COLUMN id_permission DROP DEFAULT;
ALTER TABLE IF EXISTS public.peringatan_sensor ALTER COLUMN id_peringatan DROP DEFAULT;
ALTER TABLE IF EXISTS public.pergerakan_stok ALTER COLUMN id_pergerakan DROP DEFAULT;
ALTER TABLE IF EXISTS public.perangkat_iot ALTER COLUMN id_perangkat DROP DEFAULT;
ALTER TABLE IF EXISTS public.penyesuaian_stok ALTER COLUMN id_penyesuaian DROP DEFAULT;
ALTER TABLE IF EXISTS public.penjualan ALTER COLUMN id_penjualan DROP DEFAULT;
ALTER TABLE IF EXISTS public.pengguna ALTER COLUMN id_pengguna DROP DEFAULT;
ALTER TABLE IF EXISTS public.penerimaan_barang ALTER COLUMN id_penerimaan DROP DEFAULT;
ALTER TABLE IF EXISTS public.pembelian ALTER COLUMN id_pembelian DROP DEFAULT;
ALTER TABLE IF EXISTS public.pembacaan_sensor ALTER COLUMN id_pembacaan DROP DEFAULT;
ALTER TABLE IF EXISTS public.pelanggan ALTER COLUMN id_pelanggan DROP DEFAULT;
ALTER TABLE IF EXISTS public.notifikasi_email ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.model_prediksi ALTER COLUMN id_model DROP DEFAULT;
ALTER TABLE IF EXISTS public.log_aktivitas ALTER COLUMN id_log DROP DEFAULT;
ALTER TABLE IF EXISTS public.kategori_produk ALTER COLUMN id_kategori DROP DEFAULT;
ALTER TABLE IF EXISTS public.jenis_sensor ALTER COLUMN id_jenis_sensor DROP DEFAULT;
ALTER TABLE IF EXISTS public.hasil_prediksi ALTER COLUMN id_hasil_prediksi DROP DEFAULT;
ALTER TABLE IF EXISTS public.gudang ALTER COLUMN id_gudang DROP DEFAULT;
ALTER TABLE IF EXISTS public.detail_penjualan ALTER COLUMN id_detail_penjualan DROP DEFAULT;
ALTER TABLE IF EXISTS public.detail_penerimaan_barang ALTER COLUMN id_detail_penerimaan DROP DEFAULT;
ALTER TABLE IF EXISTS public.detail_pembelian ALTER COLUMN id_detail_pembelian DROP DEFAULT;
ALTER TABLE IF EXISTS public.ambang_sensor ALTER COLUMN id_ambang DROP DEFAULT;
DROP SEQUENCE IF EXISTS public.supplier_produk_id_supplier_produk_seq;
DROP TABLE IF EXISTS public.supplier_produk;
DROP SEQUENCE IF EXISTS public.supplier_id_supplier_seq;
DROP TABLE IF EXISTS public.supplier;
DROP SEQUENCE IF EXISTS public.sensor_id_sensor_seq;
DROP TABLE IF EXISTS public.sensor;
DROP SEQUENCE IF EXISTS public.satuan_id_satuan_seq;
DROP TABLE IF EXISTS public.satuan;
DROP SEQUENCE IF EXISTS public.sale_number_seq;
DROP TABLE IF EXISTS public.role_permission;
DROP SEQUENCE IF EXISTS public.role_id_role_seq;
DROP TABLE IF EXISTS public.role;
DROP TABLE IF EXISTS public.riwayat_backup_database;
DROP SEQUENCE IF EXISTS public.rekomendasi_restok_id_rekomendasi_seq;
DROP TABLE IF EXISTS public.rekomendasi_restok;
DROP SEQUENCE IF EXISTS public.receipt_number_seq;
DROP SEQUENCE IF EXISTS public.purchase_number_seq;
DROP SEQUENCE IF EXISTS public.proses_prediksi_id_proses_prediksi_seq;
DROP TABLE IF EXISTS public.proses_prediksi;
DROP SEQUENCE IF EXISTS public.produk_id_produk_seq;
DROP TABLE IF EXISTS public.produk;
DROP SEQUENCE IF EXISTS public.permission_id_permission_seq;
DROP TABLE IF EXISTS public.permission;
DROP SEQUENCE IF EXISTS public.peringatan_sensor_id_peringatan_seq;
DROP TABLE IF EXISTS public.peringatan_sensor;
DROP SEQUENCE IF EXISTS public.pergerakan_stok_id_pergerakan_seq;
DROP TABLE IF EXISTS public.pergerakan_stok;
DROP SEQUENCE IF EXISTS public.perangkat_iot_id_perangkat_seq;
DROP TABLE IF EXISTS public.perangkat_iot;
DROP SEQUENCE IF EXISTS public.penyesuaian_stok_id_penyesuaian_seq;
DROP TABLE IF EXISTS public.penyesuaian_stok;
DROP SEQUENCE IF EXISTS public.penjualan_id_penjualan_seq;
DROP TABLE IF EXISTS public.penjualan;
DROP SEQUENCE IF EXISTS public.pengguna_id_pengguna_seq;
DROP TABLE IF EXISTS public.pengguna;
DROP TABLE IF EXISTS public.pengaturan_sistem;
DROP SEQUENCE IF EXISTS public.penerimaan_barang_id_penerimaan_seq;
DROP TABLE IF EXISTS public.penerimaan_barang;
DROP SEQUENCE IF EXISTS public.pembelian_id_pembelian_seq;
DROP TABLE IF EXISTS public.pembelian;
DROP SEQUENCE IF EXISTS public.pembacaan_sensor_id_pembacaan_seq;
DROP TABLE IF EXISTS public.pembacaan_sensor;
DROP SEQUENCE IF EXISTS public.pelanggan_id_pelanggan_seq;
DROP TABLE IF EXISTS public.pelanggan;
DROP SEQUENCE IF EXISTS public.notifikasi_email_id_seq;
DROP TABLE IF EXISTS public.notifikasi_email;
DROP SEQUENCE IF EXISTS public.model_prediksi_id_model_seq;
DROP TABLE IF EXISTS public.model_prediksi;
DROP TABLE IF EXISTS public.log_ingest_iot;
DROP SEQUENCE IF EXISTS public.log_aktivitas_id_log_seq;
DROP TABLE IF EXISTS public.log_aktivitas;
DROP SEQUENCE IF EXISTS public.kategori_produk_id_kategori_seq;
DROP TABLE IF EXISTS public.kategori_produk;
DROP SEQUENCE IF EXISTS public.jenis_sensor_id_jenis_sensor_seq;
DROP TABLE IF EXISTS public.jenis_sensor;
DROP SEQUENCE IF EXISTS public.hasil_prediksi_id_hasil_prediksi_seq;
DROP TABLE IF EXISTS public.hasil_prediksi;
DROP SEQUENCE IF EXISTS public.gudang_id_gudang_seq;
DROP TABLE IF EXISTS public.gudang;
DROP SEQUENCE IF EXISTS public.detail_penjualan_id_detail_penjualan_seq;
DROP TABLE IF EXISTS public.detail_penjualan;
DROP SEQUENCE IF EXISTS public.detail_penerimaan_barang_id_detail_penerimaan_seq;
DROP TABLE IF EXISTS public.detail_penerimaan_barang;
DROP SEQUENCE IF EXISTS public.detail_pembelian_id_detail_pembelian_seq;
DROP TABLE IF EXISTS public.detail_pembelian;
DROP SEQUENCE IF EXISTS public.ambang_sensor_id_ambang_seq;
DROP TABLE IF EXISTS public.ambang_sensor;
DROP SEQUENCE IF EXISTS public.adjustment_number_seq;
--
-- Name: adjustment_number_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.adjustment_number_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ambang_sensor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ambang_sensor (
    id_ambang integer NOT NULL,
    id_sensor integer NOT NULL,
    nilai_minimum numeric(15,4),
    nilai_maksimum numeric(15,4),
    berlaku_mulai timestamp with time zone NOT NULL,
    berlaku_sampai timestamp with time zone,
    deleted_at timestamp with time zone,
    deleted_by integer,
    CONSTRAINT chk_ambang_sensor_nilai CHECK (((nilai_minimum IS NULL) OR (nilai_maksimum IS NULL) OR (nilai_minimum <= nilai_maksimum))),
    CONSTRAINT chk_ambang_sensor_waktu CHECK (((berlaku_sampai IS NULL) OR (berlaku_sampai > berlaku_mulai)))
);


--
-- Name: ambang_sensor_id_ambang_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ambang_sensor_id_ambang_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ambang_sensor_id_ambang_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ambang_sensor_id_ambang_seq OWNED BY public.ambang_sensor.id_ambang;


--
-- Name: detail_pembelian; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.detail_pembelian (
    id_detail_pembelian integer NOT NULL,
    id_pembelian integer NOT NULL,
    id_produk integer NOT NULL,
    jumlah numeric(15,2) NOT NULL,
    harga_satuan numeric(15,2) NOT NULL,
    CONSTRAINT chk_detail_pembelian_harga CHECK ((harga_satuan >= (0)::numeric)),
    CONSTRAINT chk_detail_pembelian_jumlah CHECK ((jumlah > (0)::numeric))
);


--
-- Name: detail_pembelian_id_detail_pembelian_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.detail_pembelian_id_detail_pembelian_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: detail_pembelian_id_detail_pembelian_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.detail_pembelian_id_detail_pembelian_seq OWNED BY public.detail_pembelian.id_detail_pembelian;


--
-- Name: detail_penerimaan_barang; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.detail_penerimaan_barang (
    id_detail_penerimaan integer NOT NULL,
    id_penerimaan integer NOT NULL,
    id_detail_pembelian integer NOT NULL,
    jumlah_diterima numeric(15,2) NOT NULL,
    CONSTRAINT chk_detail_penerimaan_jumlah CHECK ((jumlah_diterima > (0)::numeric))
);


--
-- Name: detail_penerimaan_barang_id_detail_penerimaan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.detail_penerimaan_barang_id_detail_penerimaan_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: detail_penerimaan_barang_id_detail_penerimaan_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.detail_penerimaan_barang_id_detail_penerimaan_seq OWNED BY public.detail_penerimaan_barang.id_detail_penerimaan;


--
-- Name: detail_penjualan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.detail_penjualan (
    id_detail_penjualan integer NOT NULL,
    id_penjualan integer NOT NULL,
    id_produk integer NOT NULL,
    jumlah numeric(15,2) NOT NULL,
    harga_satuan numeric(15,2) NOT NULL,
    CONSTRAINT chk_detail_penjualan_harga CHECK ((harga_satuan >= (0)::numeric)),
    CONSTRAINT chk_detail_penjualan_jumlah CHECK ((jumlah > (0)::numeric))
);


--
-- Name: detail_penjualan_id_detail_penjualan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.detail_penjualan_id_detail_penjualan_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: detail_penjualan_id_detail_penjualan_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.detail_penjualan_id_detail_penjualan_seq OWNED BY public.detail_penjualan.id_detail_penjualan;


--
-- Name: gudang; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.gudang (
    id_gudang integer NOT NULL,
    nama_gudang character varying(100) NOT NULL,
    alamat text,
    keterangan text,
    deleted_at timestamp with time zone,
    deleted_by integer
);


--
-- Name: gudang_id_gudang_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.gudang_id_gudang_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: gudang_id_gudang_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.gudang_id_gudang_seq OWNED BY public.gudang.id_gudang;


--
-- Name: hasil_prediksi; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hasil_prediksi (
    id_hasil_prediksi bigint NOT NULL,
    id_proses_prediksi bigint NOT NULL,
    id_produk integer NOT NULL,
    tanggal_prediksi date NOT NULL,
    jumlah_prediksi numeric(15,2) NOT NULL,
    batas_bawah numeric(15,2),
    batas_atas numeric(15,2),
    CONSTRAINT chk_hasil_prediksi_batas CHECK (((batas_bawah IS NULL) OR (batas_atas IS NULL) OR (batas_bawah <= batas_atas))),
    CONSTRAINT chk_hasil_prediksi_jumlah CHECK ((jumlah_prediksi >= (0)::numeric))
);


--
-- Name: hasil_prediksi_id_hasil_prediksi_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.hasil_prediksi_id_hasil_prediksi_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: hasil_prediksi_id_hasil_prediksi_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.hasil_prediksi_id_hasil_prediksi_seq OWNED BY public.hasil_prediksi.id_hasil_prediksi;


--
-- Name: jenis_sensor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.jenis_sensor (
    id_jenis_sensor integer NOT NULL,
    nama_jenis character varying(100) NOT NULL,
    satuan_ukur character varying(30)
);


--
-- Name: jenis_sensor_id_jenis_sensor_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.jenis_sensor_id_jenis_sensor_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: jenis_sensor_id_jenis_sensor_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.jenis_sensor_id_jenis_sensor_seq OWNED BY public.jenis_sensor.id_jenis_sensor;


--
-- Name: kategori_produk; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kategori_produk (
    id_kategori integer NOT NULL,
    nama_kategori character varying(100) NOT NULL,
    deleted_at timestamp with time zone,
    deleted_by integer
);


--
-- Name: kategori_produk_id_kategori_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.kategori_produk_id_kategori_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: kategori_produk_id_kategori_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.kategori_produk_id_kategori_seq OWNED BY public.kategori_produk.id_kategori;


--
-- Name: log_aktivitas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.log_aktivitas (
    id_log integer NOT NULL,
    id_pengguna integer,
    aksi character varying(80) NOT NULL,
    entitas character varying(80) NOT NULL,
    detail text NOT NULL,
    alamat_ip character varying(64),
    dibuat_pada timestamp with time zone DEFAULT now() NOT NULL,
    latitude numeric(9,6),
    longitude numeric(9,6)
);


--
-- Name: log_aktivitas_id_log_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.log_aktivitas_id_log_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: log_aktivitas_id_log_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.log_aktivitas_id_log_seq OWNED BY public.log_aktivitas.id_log;


--
-- Name: log_ingest_iot; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.log_ingest_iot (
    id_log bigint NOT NULL,
    topic character varying(255) NOT NULL,
    kode_perangkat character varying(80),
    kode_sensor character varying(80),
    error_code character varying(80) NOT NULL,
    detail text NOT NULL,
    payload_preview character varying(500),
    dibuat_pada timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: log_ingest_iot_id_log_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.log_ingest_iot ALTER COLUMN id_log ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.log_ingest_iot_id_log_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: model_prediksi; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.model_prediksi (
    id_model integer NOT NULL,
    nama_model character varying(100) NOT NULL,
    algoritma character varying(100) NOT NULL,
    versi character varying(30),
    parameter_model jsonb,
    is_aktif boolean DEFAULT true NOT NULL,
    tanggal_dibuat timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    deleted_by integer,
    CONSTRAINT chk_model_algoritma CHECK (((algoritma)::text = ANY (ARRAY[('LINEAR_REGRESSION'::character varying)::text, ('RANDOM_FOREST'::character varying)::text, ('ARIMA'::character varying)::text])))
);


--
-- Name: model_prediksi_id_model_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.model_prediksi_id_model_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: model_prediksi_id_model_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.model_prediksi_id_model_seq OWNED BY public.model_prediksi.id_model;


--
-- Name: notifikasi_email; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notifikasi_email (
    id bigint NOT NULL,
    event_key text NOT NULL,
    category character varying(30) NOT NULL,
    recipient character varying(160) NOT NULL,
    subject text NOT NULL,
    body text NOT NULL,
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    error text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    attempted_at timestamp with time zone,
    sent_at timestamp with time zone
);


--
-- Name: notifikasi_email_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.notifikasi_email_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: notifikasi_email_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.notifikasi_email_id_seq OWNED BY public.notifikasi_email.id;


--
-- Name: pelanggan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pelanggan (
    id_pelanggan integer NOT NULL,
    nama_pelanggan character varying(150) NOT NULL,
    telepon character varying(30),
    email character varying(100),
    alamat text,
    deleted_at timestamp with time zone,
    deleted_by integer
);


--
-- Name: pelanggan_id_pelanggan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pelanggan_id_pelanggan_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pelanggan_id_pelanggan_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pelanggan_id_pelanggan_seq OWNED BY public.pelanggan.id_pelanggan;


--
-- Name: pembacaan_sensor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pembacaan_sensor (
    id_pembacaan bigint NOT NULL,
    id_sensor integer NOT NULL,
    nilai numeric(15,4),
    waktu_baca timestamp with time zone DEFAULT now() NOT NULL,
    sumber_data character varying(20) DEFAULT 'IOT'::character varying NOT NULL,
    nilai_raw numeric(20,4),
    message_id character varying(160),
    waktu_diterima timestamp with time zone DEFAULT now() NOT NULL,
    status_pembacaan character varying(20) DEFAULT 'OK'::character varying NOT NULL,
    CONSTRAINT chk_pembacaan_nilai_status CHECK (((((status_pembacaan)::text = 'OK'::text) AND (nilai IS NOT NULL)) OR ((status_pembacaan)::text <> 'OK'::text))),
    CONSTRAINT chk_pembacaan_status CHECK (((status_pembacaan)::text = ANY (ARRAY[('OK'::character varying)::text, ('ERROR'::character varying)::text, ('NO_DATA'::character varying)::text]))),
    CONSTRAINT chk_pembacaan_sumber CHECK (((sumber_data)::text = ANY (ARRAY[('IOT'::character varying)::text, ('SIMULASI'::character varying)::text, ('MANUAL'::character varying)::text])))
);


--
-- Name: pembacaan_sensor_id_pembacaan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pembacaan_sensor_id_pembacaan_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pembacaan_sensor_id_pembacaan_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pembacaan_sensor_id_pembacaan_seq OWNED BY public.pembacaan_sensor.id_pembacaan;


--
-- Name: pembelian; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pembelian (
    id_pembelian integer NOT NULL,
    id_supplier integer NOT NULL,
    id_gudang integer NOT NULL,
    id_pengguna integer NOT NULL,
    nomor_pembelian character varying(50) NOT NULL,
    tanggal_pembelian timestamp with time zone DEFAULT now() NOT NULL,
    status character varying(20) DEFAULT 'DRAFT'::character varying NOT NULL,
    catatan text,
    CONSTRAINT chk_pembelian_status CHECK (((status)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('DIPESAN'::character varying)::text, ('DITERIMA'::character varying)::text, ('DIBATALKAN'::character varying)::text])))
);


--
-- Name: pembelian_id_pembelian_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pembelian_id_pembelian_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pembelian_id_pembelian_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pembelian_id_pembelian_seq OWNED BY public.pembelian.id_pembelian;


--
-- Name: penerimaan_barang; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.penerimaan_barang (
    id_penerimaan integer NOT NULL,
    id_pembelian integer NOT NULL,
    id_pengguna integer NOT NULL,
    nomor_penerimaan character varying(50) NOT NULL,
    tanggal_penerimaan timestamp with time zone DEFAULT now() NOT NULL,
    catatan text
);


--
-- Name: penerimaan_barang_id_penerimaan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.penerimaan_barang_id_penerimaan_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: penerimaan_barang_id_penerimaan_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.penerimaan_barang_id_penerimaan_seq OWNED BY public.penerimaan_barang.id_penerimaan;


--
-- Name: pengaturan_sistem; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pengaturan_sistem (
    kunci character varying(80) NOT NULL,
    nilai text NOT NULL,
    diperbarui_pada timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: pengguna; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pengguna (
    id_pengguna integer NOT NULL,
    id_role integer NOT NULL,
    nama character varying(120) NOT NULL,
    email character varying(160) NOT NULL,
    password_hash character varying(255) NOT NULL,
    is_aktif boolean DEFAULT true NOT NULL,
    terakhir_login timestamp with time zone,
    dibuat_pada timestamp with time zone DEFAULT now() NOT NULL,
    diperbarui_pada timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    deleted_by integer,
    is_superadmin boolean NOT NULL,
    telepon character varying(30),
    is_demo boolean DEFAULT false NOT NULL
);


--
-- Name: pengguna_id_pengguna_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pengguna_id_pengguna_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pengguna_id_pengguna_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pengguna_id_pengguna_seq OWNED BY public.pengguna.id_pengguna;


--
-- Name: penjualan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.penjualan (
    id_penjualan integer NOT NULL,
    id_pelanggan integer,
    id_gudang integer NOT NULL,
    id_pengguna integer NOT NULL,
    nomor_penjualan character varying(50) NOT NULL,
    tanggal_penjualan timestamp with time zone DEFAULT now() NOT NULL,
    status character varying(20) DEFAULT 'DRAFT'::character varying NOT NULL,
    catatan text,
    CONSTRAINT chk_penjualan_status CHECK (((status)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('SELESAI'::character varying)::text, ('DIBATALKAN'::character varying)::text])))
);


--
-- Name: penjualan_id_penjualan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.penjualan_id_penjualan_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: penjualan_id_penjualan_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.penjualan_id_penjualan_seq OWNED BY public.penjualan.id_penjualan;


--
-- Name: penyesuaian_stok; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.penyesuaian_stok (
    id_penyesuaian integer NOT NULL,
    nomor_penyesuaian character varying(50) NOT NULL,
    id_produk integer NOT NULL,
    id_gudang integer NOT NULL,
    id_pengguna integer NOT NULL,
    jenis_penyesuaian character varying(30) NOT NULL,
    jumlah numeric(15,2) NOT NULL,
    alasan character varying(80) NOT NULL,
    catatan text,
    dibuat_pada timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT chk_penyesuaian_jenis CHECK (((jenis_penyesuaian)::text = ANY (ARRAY[('PENYESUAIAN_MASUK'::character varying)::text, ('PENYESUAIAN_KELUAR'::character varying)::text]))),
    CONSTRAINT chk_penyesuaian_jumlah CHECK ((jumlah > (0)::numeric))
);


--
-- Name: penyesuaian_stok_id_penyesuaian_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.penyesuaian_stok_id_penyesuaian_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: penyesuaian_stok_id_penyesuaian_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.penyesuaian_stok_id_penyesuaian_seq OWNED BY public.penyesuaian_stok.id_penyesuaian;


--
-- Name: perangkat_iot; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.perangkat_iot (
    id_perangkat integer NOT NULL,
    id_gudang integer NOT NULL,
    kode_perangkat character varying(50) NOT NULL,
    nama_perangkat character varying(100) NOT NULL,
    tipe_perangkat character varying(100),
    status character varying(20) DEFAULT 'AKTIF'::character varying NOT NULL,
    waktu_terakhir_online timestamp with time zone,
    deleted_at timestamp with time zone,
    deleted_by integer,
    firmware_version character varying(30),
    alasan_boot character varying(80),
    status_sensor jsonb DEFAULT '{}'::jsonb NOT NULL,
    heartbeat_terakhir timestamp with time zone,
    CONSTRAINT chk_perangkat_status CHECK (((status)::text = ANY (ARRAY[('ONLINE'::character varying)::text, ('OFFLINE'::character varying)::text, ('GANGGUAN'::character varying)::text, ('NONAKTIF'::character varying)::text])))
);


--
-- Name: perangkat_iot_id_perangkat_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.perangkat_iot_id_perangkat_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: perangkat_iot_id_perangkat_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.perangkat_iot_id_perangkat_seq OWNED BY public.perangkat_iot.id_perangkat;


--
-- Name: pergerakan_stok; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pergerakan_stok (
    id_pergerakan bigint NOT NULL,
    id_produk integer NOT NULL,
    id_gudang integer NOT NULL,
    id_pengguna integer,
    id_detail_pembelian integer,
    id_detail_penjualan integer,
    jenis_pergerakan character varying(30) NOT NULL,
    jumlah numeric(15,2) NOT NULL,
    waktu_pergerakan timestamp with time zone DEFAULT now() NOT NULL,
    keterangan text,
    id_detail_penerimaan integer,
    id_penyesuaian integer,
    CONSTRAINT chk_pergerakan_jenis CHECK (((jenis_pergerakan)::text = ANY (ARRAY[('MASUK'::character varying)::text, ('KELUAR'::character varying)::text, ('PENYESUAIAN_MASUK'::character varying)::text, ('PENYESUAIAN_KELUAR'::character varying)::text]))),
    CONSTRAINT chk_pergerakan_jumlah CHECK ((jumlah > (0)::numeric)),
    CONSTRAINT chk_pergerakan_referensi CHECK ((num_nonnulls(id_detail_pembelian, id_detail_penjualan, id_penyesuaian) <= 1))
);


--
-- Name: pergerakan_stok_id_pergerakan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pergerakan_stok_id_pergerakan_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pergerakan_stok_id_pergerakan_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pergerakan_stok_id_pergerakan_seq OWNED BY public.pergerakan_stok.id_pergerakan;


--
-- Name: peringatan_sensor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.peringatan_sensor (
    id_peringatan bigint NOT NULL,
    id_sensor integer NOT NULL,
    waktu_peringatan timestamp with time zone DEFAULT now() NOT NULL,
    nilai numeric(15,4) NOT NULL,
    nilai_minimum numeric(15,4),
    nilai_maksimum numeric(15,4),
    jenis_peringatan character varying(40) NOT NULL,
    pesan text NOT NULL,
    status character varying(20) DEFAULT 'BARU'::character varying NOT NULL,
    ditangani_oleh integer,
    ditangani_pada timestamp with time zone,
    catatan text,
    sumber_data character varying(10),
    CONSTRAINT chk_peringatan_jenis CHECK (((jenis_peringatan)::text = ANY (ARRAY[('DI_BAWAH_MINIMUM'::character varying)::text, ('DI_ATAS_MAKSIMUM'::character varying)::text]))),
    CONSTRAINT chk_peringatan_status CHECK (((status)::text = ANY (ARRAY[('BARU'::character varying)::text, ('DITANGANI'::character varying)::text, ('SELESAI'::character varying)::text])))
);


--
-- Name: peringatan_sensor_id_peringatan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.peringatan_sensor_id_peringatan_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: peringatan_sensor_id_peringatan_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.peringatan_sensor_id_peringatan_seq OWNED BY public.peringatan_sensor.id_peringatan;


--
-- Name: permission; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.permission (
    id_permission integer NOT NULL,
    kode character varying(80) NOT NULL,
    nama character varying(100) NOT NULL,
    grup character varying(50) NOT NULL
);


--
-- Name: permission_id_permission_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.permission_id_permission_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: permission_id_permission_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.permission_id_permission_seq OWNED BY public.permission.id_permission;


--
-- Name: produk; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.produk (
    id_produk integer NOT NULL,
    id_kategori integer NOT NULL,
    id_satuan integer NOT NULL,
    kode_produk character varying(30) NOT NULL,
    nama_produk character varying(150) NOT NULL,
    jenis_produk character varying(20) NOT NULL,
    stok_minimum numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    is_aktif boolean DEFAULT true NOT NULL,
    deleted_at timestamp with time zone,
    deleted_by integer,
    toleransi_iot_persen numeric(6,2),
    batas_kritis_iot_persen numeric(6,2),
    CONSTRAINT chk_produk_jenis CHECK (((jenis_produk)::text = ANY (ARRAY[('BAHAN_BAKU'::character varying)::text, ('BARANG_JADI'::character varying)::text, ('KEMASAN'::character varying)::text]))),
    CONSTRAINT chk_produk_kritis_iot CHECK (((batas_kritis_iot_persen IS NULL) OR ((batas_kritis_iot_persen > (0)::numeric) AND (batas_kritis_iot_persen <= (100)::numeric)))),
    CONSTRAINT chk_produk_stok_minimum CHECK ((stok_minimum >= (0)::numeric)),
    CONSTRAINT chk_produk_toleransi_iot CHECK (((toleransi_iot_persen IS NULL) OR ((toleransi_iot_persen > (0)::numeric) AND (toleransi_iot_persen <= (100)::numeric)))),
    CONSTRAINT chk_produk_toleransi_order CHECK (((toleransi_iot_persen IS NULL) OR (batas_kritis_iot_persen IS NULL) OR (batas_kritis_iot_persen > toleransi_iot_persen)))
);


--
-- Name: produk_id_produk_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.produk_id_produk_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: produk_id_produk_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.produk_id_produk_seq OWNED BY public.produk.id_produk;


--
-- Name: proses_prediksi; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.proses_prediksi (
    id_proses_prediksi bigint NOT NULL,
    id_model integer NOT NULL,
    id_pengguna integer,
    tanggal_proses timestamp with time zone DEFAULT now() NOT NULL,
    data_mulai date NOT NULL,
    data_sampai date NOT NULL,
    horizon_hari integer NOT NULL,
    id_produk integer,
    metrik_evaluasi jsonb,
    status character varying(20) DEFAULT 'SELESAI'::character varying NOT NULL,
    pesan text,
    jumlah_data integer,
    jumlah_training integer,
    jumlah_testing integer,
    training_start date,
    training_end date,
    testing_start date,
    testing_end date,
    evaluation_method character varying(40),
    wape numeric(12,4),
    data_quality character varying(20),
    historical_points integer,
    active_sales_days integer,
    coverage_days integer,
    possible_outlier_count integer,
    model_snapshot jsonb,
    preprocessing_rule jsonb,
    CONSTRAINT chk_proses_prediksi_horizon CHECK ((horizon_hari > 0)),
    CONSTRAINT chk_proses_prediksi_tanggal CHECK ((data_sampai >= data_mulai)),
    CONSTRAINT chk_proses_status CHECK (((status)::text = ANY (ARRAY[('SELESAI'::character varying)::text, ('GAGAL'::character varying)::text])))
);


--
-- Name: proses_prediksi_id_proses_prediksi_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.proses_prediksi_id_proses_prediksi_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: proses_prediksi_id_proses_prediksi_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.proses_prediksi_id_proses_prediksi_seq OWNED BY public.proses_prediksi.id_proses_prediksi;


--
-- Name: purchase_number_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.purchase_number_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: receipt_number_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.receipt_number_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rekomendasi_restok; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rekomendasi_restok (
    id_rekomendasi bigint NOT NULL,
    id_hasil_prediksi bigint NOT NULL,
    id_supplier_produk integer,
    jumlah_disarankan numeric(15,2) NOT NULL,
    status character varying(20) DEFAULT 'BARU'::character varying NOT NULL,
    alasan text,
    tanggal_rekomendasi timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT chk_rekomendasi_jumlah CHECK ((jumlah_disarankan > (0)::numeric)),
    CONSTRAINT chk_rekomendasi_status CHECK (((status)::text = ANY (ARRAY[('BARU'::character varying)::text, ('DISETUJUI'::character varying)::text, ('DITOLAK'::character varying)::text, ('DIPROSES'::character varying)::text])))
);


--
-- Name: rekomendasi_restok_id_rekomendasi_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rekomendasi_restok_id_rekomendasi_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rekomendasi_restok_id_rekomendasi_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rekomendasi_restok_id_rekomendasi_seq OWNED BY public.rekomendasi_restok.id_rekomendasi;


--
-- Name: riwayat_backup_database; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.riwayat_backup_database (
    id_backup bigint NOT NULL,
    id_pengguna integer,
    nama_file character varying(255) NOT NULL,
    format character varying(20) NOT NULL,
    ukuran_byte bigint,
    status character varying(20) NOT NULL,
    jenis character varying(30) DEFAULT 'MANUAL'::character varying NOT NULL,
    pesan text,
    dibuat_pada timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT chk_backup_format CHECK (((format)::text = ANY (ARRAY[('postgresql'::character varying)::text, ('mysql'::character varying)::text]))),
    CONSTRAINT chk_backup_status CHECK (((status)::text = ANY (ARRAY[('BERHASIL'::character varying)::text, ('GAGAL'::character varying)::text])))
);


--
-- Name: riwayat_backup_database_id_backup_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.riwayat_backup_database ALTER COLUMN id_backup ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.riwayat_backup_database_id_backup_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: role; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.role (
    id_role integer NOT NULL,
    nama_role character varying(50) NOT NULL,
    deskripsi character varying(255)
);


--
-- Name: role_id_role_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.role_id_role_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: role_id_role_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.role_id_role_seq OWNED BY public.role.id_role;


--
-- Name: role_permission; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.role_permission (
    id_role integer NOT NULL,
    id_permission integer NOT NULL
);


--
-- Name: sale_number_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sale_number_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: satuan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.satuan (
    id_satuan integer NOT NULL,
    nama_satuan character varying(50) NOT NULL,
    simbol character varying(20),
    deleted_at timestamp with time zone,
    deleted_by integer
);


--
-- Name: satuan_id_satuan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.satuan_id_satuan_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: satuan_id_satuan_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.satuan_id_satuan_seq OWNED BY public.satuan.id_satuan;


--
-- Name: sensor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sensor (
    id_sensor integer NOT NULL,
    id_perangkat integer NOT NULL,
    id_jenis_sensor integer NOT NULL,
    id_produk integer,
    kode_sensor character varying(50) NOT NULL,
    nama_sensor character varying(100),
    is_aktif boolean DEFAULT true NOT NULL,
    deleted_at timestamp with time zone,
    deleted_by integer,
    calibrated_at timestamp with time zone,
    calibration_factor numeric(20,8),
    calibration_reference character varying(255),
    calibration_operator character varying(120)
);


--
-- Name: sensor_id_sensor_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sensor_id_sensor_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sensor_id_sensor_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sensor_id_sensor_seq OWNED BY public.sensor.id_sensor;


--
-- Name: supplier; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.supplier (
    id_supplier integer NOT NULL,
    nama_supplier character varying(150) NOT NULL,
    telepon character varying(30),
    email character varying(100),
    alamat text,
    deleted_at timestamp with time zone,
    deleted_by integer
);


--
-- Name: supplier_id_supplier_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.supplier_id_supplier_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: supplier_id_supplier_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.supplier_id_supplier_seq OWNED BY public.supplier.id_supplier;


--
-- Name: supplier_produk; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.supplier_produk (
    id_supplier_produk integer NOT NULL,
    id_supplier integer NOT NULL,
    id_produk integer NOT NULL,
    harga_beli numeric(15,2),
    lead_time_hari integer DEFAULT 0 NOT NULL,
    is_supplier_utama boolean DEFAULT false NOT NULL,
    CONSTRAINT chk_supplier_produk_harga CHECK (((harga_beli IS NULL) OR (harga_beli >= (0)::numeric))),
    CONSTRAINT chk_supplier_produk_lead_time CHECK ((lead_time_hari >= 0))
);


--
-- Name: supplier_produk_id_supplier_produk_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.supplier_produk_id_supplier_produk_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: supplier_produk_id_supplier_produk_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.supplier_produk_id_supplier_produk_seq OWNED BY public.supplier_produk.id_supplier_produk;


--
-- Name: ambang_sensor id_ambang; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ambang_sensor ALTER COLUMN id_ambang SET DEFAULT nextval('public.ambang_sensor_id_ambang_seq'::regclass);


--
-- Name: detail_pembelian id_detail_pembelian; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_pembelian ALTER COLUMN id_detail_pembelian SET DEFAULT nextval('public.detail_pembelian_id_detail_pembelian_seq'::regclass);


--
-- Name: detail_penerimaan_barang id_detail_penerimaan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_penerimaan_barang ALTER COLUMN id_detail_penerimaan SET DEFAULT nextval('public.detail_penerimaan_barang_id_detail_penerimaan_seq'::regclass);


--
-- Name: detail_penjualan id_detail_penjualan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_penjualan ALTER COLUMN id_detail_penjualan SET DEFAULT nextval('public.detail_penjualan_id_detail_penjualan_seq'::regclass);


--
-- Name: gudang id_gudang; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gudang ALTER COLUMN id_gudang SET DEFAULT nextval('public.gudang_id_gudang_seq'::regclass);


--
-- Name: hasil_prediksi id_hasil_prediksi; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hasil_prediksi ALTER COLUMN id_hasil_prediksi SET DEFAULT nextval('public.hasil_prediksi_id_hasil_prediksi_seq'::regclass);


--
-- Name: jenis_sensor id_jenis_sensor; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jenis_sensor ALTER COLUMN id_jenis_sensor SET DEFAULT nextval('public.jenis_sensor_id_jenis_sensor_seq'::regclass);


--
-- Name: kategori_produk id_kategori; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kategori_produk ALTER COLUMN id_kategori SET DEFAULT nextval('public.kategori_produk_id_kategori_seq'::regclass);


--
-- Name: log_aktivitas id_log; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_aktivitas ALTER COLUMN id_log SET DEFAULT nextval('public.log_aktivitas_id_log_seq'::regclass);


--
-- Name: model_prediksi id_model; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.model_prediksi ALTER COLUMN id_model SET DEFAULT nextval('public.model_prediksi_id_model_seq'::regclass);


--
-- Name: notifikasi_email id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifikasi_email ALTER COLUMN id SET DEFAULT nextval('public.notifikasi_email_id_seq'::regclass);


--
-- Name: pelanggan id_pelanggan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pelanggan ALTER COLUMN id_pelanggan SET DEFAULT nextval('public.pelanggan_id_pelanggan_seq'::regclass);


--
-- Name: pembacaan_sensor id_pembacaan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembacaan_sensor ALTER COLUMN id_pembacaan SET DEFAULT nextval('public.pembacaan_sensor_id_pembacaan_seq'::regclass);


--
-- Name: pembelian id_pembelian; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembelian ALTER COLUMN id_pembelian SET DEFAULT nextval('public.pembelian_id_pembelian_seq'::regclass);


--
-- Name: penerimaan_barang id_penerimaan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penerimaan_barang ALTER COLUMN id_penerimaan SET DEFAULT nextval('public.penerimaan_barang_id_penerimaan_seq'::regclass);


--
-- Name: pengguna id_pengguna; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengguna ALTER COLUMN id_pengguna SET DEFAULT nextval('public.pengguna_id_pengguna_seq'::regclass);


--
-- Name: penjualan id_penjualan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penjualan ALTER COLUMN id_penjualan SET DEFAULT nextval('public.penjualan_id_penjualan_seq'::regclass);


--
-- Name: penyesuaian_stok id_penyesuaian; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penyesuaian_stok ALTER COLUMN id_penyesuaian SET DEFAULT nextval('public.penyesuaian_stok_id_penyesuaian_seq'::regclass);


--
-- Name: perangkat_iot id_perangkat; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.perangkat_iot ALTER COLUMN id_perangkat SET DEFAULT nextval('public.perangkat_iot_id_perangkat_seq'::regclass);


--
-- Name: pergerakan_stok id_pergerakan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok ALTER COLUMN id_pergerakan SET DEFAULT nextval('public.pergerakan_stok_id_pergerakan_seq'::regclass);


--
-- Name: peringatan_sensor id_peringatan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.peringatan_sensor ALTER COLUMN id_peringatan SET DEFAULT nextval('public.peringatan_sensor_id_peringatan_seq'::regclass);


--
-- Name: permission id_permission; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permission ALTER COLUMN id_permission SET DEFAULT nextval('public.permission_id_permission_seq'::regclass);


--
-- Name: produk id_produk; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.produk ALTER COLUMN id_produk SET DEFAULT nextval('public.produk_id_produk_seq'::regclass);


--
-- Name: proses_prediksi id_proses_prediksi; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proses_prediksi ALTER COLUMN id_proses_prediksi SET DEFAULT nextval('public.proses_prediksi_id_proses_prediksi_seq'::regclass);


--
-- Name: rekomendasi_restok id_rekomendasi; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rekomendasi_restok ALTER COLUMN id_rekomendasi SET DEFAULT nextval('public.rekomendasi_restok_id_rekomendasi_seq'::regclass);


--
-- Name: role id_role; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role ALTER COLUMN id_role SET DEFAULT nextval('public.role_id_role_seq'::regclass);


--
-- Name: satuan id_satuan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.satuan ALTER COLUMN id_satuan SET DEFAULT nextval('public.satuan_id_satuan_seq'::regclass);


--
-- Name: sensor id_sensor; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor ALTER COLUMN id_sensor SET DEFAULT nextval('public.sensor_id_sensor_seq'::regclass);


--
-- Name: supplier id_supplier; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier ALTER COLUMN id_supplier SET DEFAULT nextval('public.supplier_id_supplier_seq'::regclass);


--
-- Name: supplier_produk id_supplier_produk; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_produk ALTER COLUMN id_supplier_produk SET DEFAULT nextval('public.supplier_produk_id_supplier_produk_seq'::regclass);


--
-- Data for Name: ambang_sensor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ambang_sensor (id_ambang, id_sensor, nilai_minimum, nilai_maksimum, berlaku_mulai, berlaku_sampai, deleted_at, deleted_by) FROM stdin;
1	5	\N	5.0000	2026-11-29 14:34:27.38941+00	\N	\N	\N
2	11	\N	5.0000	2026-11-29 14:35:48.832304+00	\N	\N	\N
3	17	\N	30.0000	2026-11-29 14:35:53.428483+00	\N	\N	\N
4	18	\N	5.0000	2026-11-29 14:37:13.552922+00	\N	\N	\N
5	24	\N	30.0000	2026-11-29 14:37:18.205512+00	\N	\N	\N
6	25	\N	5.0000	2026-11-29 15:31:37.161897+00	\N	\N	\N
\.


--
-- Data for Name: detail_pembelian; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.detail_pembelian (id_detail_pembelian, id_pembelian, id_produk, jumlah, harga_satuan) FROM stdin;
1	1	3	10.00	1000.00
2	2	4	5.00	1000.00
3	3	5	10.00	1000.00
4	4	6	50.00	1000.00
5	5	6	37.00	1000.00
6	6	7	2.00	1000.00
7	7	10	10.00	1000.00
8	8	11	5.00	1000.00
9	9	12	10.00	1000.00
10	10	13	50.00	1000.00
11	11	13	37.00	1000.00
12	12	14	2.00	1000.00
13	13	17	10.00	1000.00
14	14	18	5.00	1000.00
15	15	19	10.00	1000.00
16	16	20	50.00	1000.00
17	17	20	37.00	1000.00
18	18	21	2.00	1000.00
19	19	27	10.00	1000.00
20	20	28	5.00	1000.00
21	21	29	10.00	1000.00
22	22	30	50.00	1000.00
23	23	30	37.00	1000.00
24	24	31	2.00	1000.00
\.


--
-- Data for Name: detail_penerimaan_barang; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.detail_penerimaan_barang (id_detail_penerimaan, id_penerimaan, id_detail_pembelian, jumlah_diterima) FROM stdin;
1	1	1	4.00
2	2	1	6.00
3	3	2	3.00
4	4	3	10.00
5	5	4	50.00
6	6	7	4.00
7	7	7	6.00
8	8	8	3.00
9	9	9	10.00
10	10	10	50.00
11	11	13	4.00
12	12	13	6.00
13	13	14	3.00
14	14	15	10.00
15	15	16	50.00
16	16	19	4.00
17	17	19	6.00
18	18	20	3.00
19	19	21	10.00
20	20	22	50.00
\.


--
-- Data for Name: detail_penjualan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.detail_penjualan (id_detail_penjualan, id_penjualan, id_produk, jumlah, harga_satuan) FROM stdin;
1	1	5	8.00	2000.00
2	2	5	8.00	2000.00
3	3	6	1.00	2000.00
4	4	6	1.00	2000.00
5	5	6	1.00	2000.00
6	6	6	1.00	2000.00
7	7	6	1.00	2000.00
8	8	6	1.00	2000.00
9	9	6	1.00	2000.00
10	10	6	1.00	2000.00
11	11	6	1.00	2000.00
12	12	6	1.00	2000.00
13	13	6	1.00	2000.00
14	14	6	1.00	2000.00
15	15	6	1.00	2000.00
16	16	6	1.00	2000.00
17	17	6	1.00	2000.00
18	18	6	1.00	2000.00
19	19	6	1.00	2000.00
20	20	6	1.00	2000.00
21	21	6	1.00	2000.00
22	22	6	1.00	2000.00
23	23	12	8.00	2000.00
24	24	12	8.00	2000.00
25	25	13	1.00	2000.00
26	26	13	1.00	2000.00
27	27	13	1.00	2000.00
28	28	13	1.00	2000.00
29	29	13	1.00	2000.00
30	30	13	1.00	2000.00
31	31	13	1.00	2000.00
32	32	13	1.00	2000.00
33	33	13	1.00	2000.00
34	34	13	1.00	2000.00
35	35	13	1.00	2000.00
36	36	13	1.00	2000.00
37	37	13	1.00	2000.00
38	38	13	1.00	2000.00
39	39	13	1.00	2000.00
40	40	13	1.00	2000.00
41	41	13	1.00	2000.00
42	42	13	1.00	2000.00
43	43	13	1.00	2000.00
44	44	13	1.00	2000.00
45	45	19	8.00	2000.00
46	46	19	8.00	2000.00
47	47	20	1.00	2000.00
48	48	20	1.00	2000.00
49	49	20	1.00	2000.00
50	50	20	1.00	2000.00
51	51	20	1.00	2000.00
52	52	20	1.00	2000.00
53	53	20	1.00	2000.00
54	54	20	1.00	2000.00
55	55	20	1.00	2000.00
56	56	20	1.00	2000.00
57	57	20	1.00	2000.00
58	58	20	1.00	2000.00
59	59	20	1.00	2000.00
60	60	20	1.00	2000.00
61	61	20	1.00	2000.00
62	62	20	1.00	2000.00
63	63	20	1.00	2000.00
64	64	20	1.00	2000.00
65	65	20	1.00	2000.00
66	66	20	1.00	2000.00
67	67	29	8.00	2000.00
68	68	29	8.00	2000.00
69	69	30	1.00	2000.00
70	70	30	1.00	2000.00
71	71	30	1.00	2000.00
72	72	30	1.00	2000.00
73	73	30	1.00	2000.00
74	74	30	1.00	2000.00
75	75	30	1.00	2000.00
76	76	30	1.00	2000.00
77	77	30	1.00	2000.00
78	78	30	1.00	2000.00
79	79	30	1.00	2000.00
80	80	30	1.00	2000.00
81	81	30	1.00	2000.00
82	82	30	1.00	2000.00
83	83	30	1.00	2000.00
84	84	30	1.00	2000.00
85	85	30	1.00	2000.00
86	86	30	1.00	2000.00
87	87	30	1.00	2000.00
88	88	30	1.00	2000.00
\.


--
-- Data for Name: gudang; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.gudang (id_gudang, nama_gudang, alamat, keterangan, deleted_at, deleted_by) FROM stdin;
1	Gudang Utama	Jakarta Timur	Pusat penyimpanan dan IoT monitoring	\N	\N
\.


--
-- Data for Name: hasil_prediksi; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.hasil_prediksi (id_hasil_prediksi, id_proses_prediksi, id_produk, tanggal_prediksi, jumlah_prediksi, batas_bawah, batas_atas) FROM stdin;
1	1	6	2026-11-29	1.00	0.85	1.15
2	1	6	2026-11-30	1.00	0.85	1.15
3	1	6	2026-12-01	1.00	0.85	1.15
4	1	6	2026-12-02	1.00	0.85	1.15
5	1	6	2026-12-03	1.00	0.85	1.15
6	1	6	2026-12-04	1.00	0.85	1.15
7	1	6	2026-12-05	1.00	0.85	1.15
8	2	6	2026-11-29	1.00	0.85	1.15
9	2	6	2026-11-30	1.00	0.85	1.15
10	2	6	2026-12-01	1.00	0.85	1.15
11	2	6	2026-12-02	1.00	0.85	1.15
12	2	6	2026-12-03	1.00	0.85	1.15
13	2	6	2026-12-04	1.00	0.85	1.15
14	2	6	2026-12-05	1.00	0.85	1.15
15	3	6	2026-11-29	1.00	0.85	1.15
16	3	6	2026-11-30	1.00	0.85	1.15
17	3	6	2026-12-01	1.00	0.85	1.15
18	3	6	2026-12-02	1.00	0.85	1.15
19	3	6	2026-12-03	1.00	0.85	1.15
20	3	6	2026-12-04	1.00	0.85	1.15
21	3	6	2026-12-05	1.00	0.85	1.15
22	4	13	2026-11-29	1.00	0.85	1.15
23	4	13	2026-11-30	1.00	0.85	1.15
24	4	13	2026-12-01	1.00	0.85	1.15
25	4	13	2026-12-02	1.00	0.85	1.15
26	4	13	2026-12-03	1.00	0.85	1.15
27	4	13	2026-12-04	1.00	0.85	1.15
28	4	13	2026-12-05	1.00	0.85	1.15
29	5	13	2026-11-29	1.00	0.85	1.15
30	5	13	2026-11-30	1.00	0.85	1.15
31	5	13	2026-12-01	1.00	0.85	1.15
32	5	13	2026-12-02	1.00	0.85	1.15
33	5	13	2026-12-03	1.00	0.85	1.15
34	5	13	2026-12-04	1.00	0.85	1.15
35	5	13	2026-12-05	1.00	0.85	1.15
36	6	13	2026-11-29	1.00	0.85	1.15
37	6	13	2026-11-30	1.00	0.85	1.15
38	6	13	2026-12-01	1.00	0.85	1.15
39	6	13	2026-12-02	1.00	0.85	1.15
40	6	13	2026-12-03	1.00	0.85	1.15
41	6	13	2026-12-04	1.00	0.85	1.15
42	6	13	2026-12-05	1.00	0.85	1.15
43	7	20	2026-11-29	1.00	0.85	1.15
44	7	20	2026-11-30	1.00	0.85	1.15
45	7	20	2026-12-01	1.00	0.85	1.15
46	7	20	2026-12-02	1.00	0.85	1.15
47	7	20	2026-12-03	1.00	0.85	1.15
48	7	20	2026-12-04	1.00	0.85	1.15
49	7	20	2026-12-05	1.00	0.85	1.15
50	8	20	2026-11-29	1.00	0.85	1.15
51	8	20	2026-11-30	1.00	0.85	1.15
52	8	20	2026-12-01	1.00	0.85	1.15
53	8	20	2026-12-02	1.00	0.85	1.15
54	8	20	2026-12-03	1.00	0.85	1.15
55	8	20	2026-12-04	1.00	0.85	1.15
56	8	20	2026-12-05	1.00	0.85	1.15
57	9	20	2026-11-29	1.00	0.85	1.15
58	9	20	2026-11-30	1.00	0.85	1.15
59	9	20	2026-12-01	1.00	0.85	1.15
60	9	20	2026-12-02	1.00	0.85	1.15
61	9	20	2026-12-03	1.00	0.85	1.15
62	9	20	2026-12-04	1.00	0.85	1.15
63	9	20	2026-12-05	1.00	0.85	1.15
64	10	30	2026-11-29	1.00	0.85	1.15
65	10	30	2026-11-30	1.00	0.85	1.15
66	10	30	2026-12-01	1.00	0.85	1.15
67	10	30	2026-12-02	1.00	0.85	1.15
68	10	30	2026-12-03	1.00	0.85	1.15
69	10	30	2026-12-04	1.00	0.85	1.15
70	10	30	2026-12-05	1.00	0.85	1.15
71	11	30	2026-11-29	1.00	0.85	1.15
72	11	30	2026-11-30	1.00	0.85	1.15
73	11	30	2026-12-01	1.00	0.85	1.15
74	11	30	2026-12-02	1.00	0.85	1.15
75	11	30	2026-12-03	1.00	0.85	1.15
76	11	30	2026-12-04	1.00	0.85	1.15
77	11	30	2026-12-05	1.00	0.85	1.15
78	12	30	2026-11-29	1.00	0.85	1.15
79	12	30	2026-11-30	1.00	0.85	1.15
80	12	30	2026-12-01	1.00	0.85	1.15
81	12	30	2026-12-02	1.00	0.85	1.15
82	12	30	2026-12-03	1.00	0.85	1.15
83	12	30	2026-12-04	1.00	0.85	1.15
84	12	30	2026-12-05	1.00	0.85	1.15
\.


--
-- Data for Name: jenis_sensor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.jenis_sensor (id_jenis_sensor, nama_jenis, satuan_ukur) FROM stdin;
1	Suhu	°C
2	Kelembapan	%
3	Berat	kg
6	Gas VOC	ppm
7	Getaran	mm/s
8	Weight Test 1E9580B3	kg
9	Temperature Test 1E9580B3	°C
10	Humidity Test 1E9580B3	%
11	Weight Test A7EE2270	kg
12	Temperature Test A7EE2270	°C
13	Humidity Test A7EE2270	%
14	Weight Test E54CA9B9	kg
15	Temperature Test E54CA9B9	°C
16	Humidity Test E54CA9B9	%
17	Weight Test 3ABB7C64	kg
18	Temperature Test 3ABB7C64	°C
19	Humidity Test 3ABB7C64	%
\.


--
-- Data for Name: kategori_produk; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.kategori_produk (id_kategori, nama_kategori, deleted_at, deleted_by) FROM stdin;
1	Bahan Pangan	\N	\N
2	Kemasan	\N	\N
\.


--
-- Data for Name: log_aktivitas; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.log_aktivitas (id_log, id_pengguna, aksi, entitas, detail, alamat_ip, dibuat_pada, latitude, longitude) FROM stdin;
1	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:20.659139+00	\N	\N
2	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:20.830069+00	\N	\N
3	4	CREATE	pembelian	Membuat pembelian PO-20261129-0001	testclient	2026-11-29 14:35:21.15827+00	\N	\N
4	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0001	testclient	2026-11-29 14:35:21.204735+00	\N	\N
5	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0001 untuk PO-20261129-0001	testclient	2026-11-29 14:35:21.272509+00	\N	\N
6	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0002 untuk PO-20261129-0001	testclient	2026-11-29 14:35:21.323554+00	\N	\N
7	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:21.398912+00	\N	\N
8	4	CREATE	pembelian	Membuat pembelian PO-20261129-0002	testclient	2026-11-29 14:35:21.533735+00	\N	\N
9	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0002	testclient	2026-11-29 14:35:21.562348+00	\N	\N
10	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:21.626877+00	\N	\N
11	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:21.643472+00	\N	\N
12	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0003 untuk PO-20261129-0002	testclient	2026-11-29 14:35:21.795189+00	\N	\N
13	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:21.876576+00	\N	\N
14	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:22.004758+00	\N	\N
15	4	CREATE	pembelian	Membuat pembelian PO-20261129-0003	testclient	2026-11-29 14:35:22.131715+00	\N	\N
16	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0003	testclient	2026-11-29 14:35:22.171242+00	\N	\N
17	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0004 untuk PO-20261129-0003	testclient	2026-11-29 14:35:22.225018+00	\N	\N
18	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:22.26245+00	\N	\N
19	3	CREATE	penjualan	Membuat penjualan SO-20261129-0001	testclient	2026-11-29 14:35:22.448412+00	\N	\N
20	3	CREATE	penjualan	Membuat penjualan SO-20261129-0002	testclient	2026-11-29 14:35:22.484255+00	\N	\N
21	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:22.525272+00	\N	\N
22	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:22.524901+00	\N	\N
23	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0001 dan mencatat stok keluar	testclient	2026-11-29 14:35:22.698005+00	\N	\N
24	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:22.809752+00	\N	\N
25	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:22.954618+00	\N	\N
26	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:23.125441+00	\N	\N
27	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:23.32185+00	\N	\N
28	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:23.470611+00	\N	\N
29	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:23.628913+00	\N	\N
30	1	LOGOUT	auth	Keluar dari sistem	testclient	2026-11-29 14:35:23.778064+00	\N	\N
31	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:23.826641+00	\N	\N
32	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:23.955186+00	\N	\N
33	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:24.072253+00	\N	\N
34	6	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:24.195757+00	\N	\N
35	4	CREATE	pembelian	Membuat pembelian PO-20261129-0004	testclient	2026-11-29 14:35:24.3186+00	\N	\N
36	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0004	testclient	2026-11-29 14:35:24.346853+00	\N	\N
37	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0005 untuk PO-20261129-0004	testclient	2026-11-29 14:35:24.400126+00	\N	\N
38	3	CREATE	penjualan	Membuat penjualan SO-20261129-0003	testclient	2026-11-29 14:35:24.436245+00	\N	\N
39	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0003 dan mencatat stok keluar	testclient	2026-11-29 14:35:24.464054+00	\N	\N
40	3	CREATE	penjualan	Membuat penjualan SO-20261129-0004	testclient	2026-11-29 14:35:24.49207+00	\N	\N
41	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0004 dan mencatat stok keluar	testclient	2026-11-29 14:35:24.518465+00	\N	\N
42	3	CREATE	penjualan	Membuat penjualan SO-20261129-0005	testclient	2026-11-29 14:35:24.546269+00	\N	\N
43	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0005 dan mencatat stok keluar	testclient	2026-11-29 14:35:24.574003+00	\N	\N
44	3	CREATE	penjualan	Membuat penjualan SO-20261129-0006	testclient	2026-11-29 14:35:24.60078+00	\N	\N
45	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0006 dan mencatat stok keluar	testclient	2026-11-29 14:35:24.627996+00	\N	\N
46	3	CREATE	penjualan	Membuat penjualan SO-20261129-0007	testclient	2026-11-29 14:35:24.660625+00	\N	\N
47	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0007 dan mencatat stok keluar	testclient	2026-11-29 14:35:24.686416+00	\N	\N
48	3	CREATE	penjualan	Membuat penjualan SO-20261129-0008	testclient	2026-11-29 14:35:24.719775+00	\N	\N
49	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0008 dan mencatat stok keluar	testclient	2026-11-29 14:35:24.750683+00	\N	\N
50	3	CREATE	penjualan	Membuat penjualan SO-20261129-0009	testclient	2026-11-29 14:35:24.785272+00	\N	\N
51	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0009 dan mencatat stok keluar	testclient	2026-11-29 14:35:24.811712+00	\N	\N
52	3	CREATE	penjualan	Membuat penjualan SO-20261129-0010	testclient	2026-11-29 14:35:24.840511+00	\N	\N
53	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0010 dan mencatat stok keluar	testclient	2026-11-29 14:35:24.870903+00	\N	\N
54	3	CREATE	penjualan	Membuat penjualan SO-20261129-0011	testclient	2026-11-29 14:35:24.89774+00	\N	\N
55	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0011 dan mencatat stok keluar	testclient	2026-11-29 14:35:24.927423+00	\N	\N
56	3	CREATE	penjualan	Membuat penjualan SO-20261129-0012	testclient	2026-11-29 14:35:24.96377+00	\N	\N
57	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0012 dan mencatat stok keluar	testclient	2026-11-29 14:35:24.995862+00	\N	\N
58	3	CREATE	penjualan	Membuat penjualan SO-20261129-0013	testclient	2026-11-29 14:35:25.025789+00	\N	\N
59	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0013 dan mencatat stok keluar	testclient	2026-11-29 14:35:25.061572+00	\N	\N
60	3	CREATE	penjualan	Membuat penjualan SO-20261129-0014	testclient	2026-11-29 14:35:25.100505+00	\N	\N
61	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0014 dan mencatat stok keluar	testclient	2026-11-29 14:35:25.131628+00	\N	\N
62	3	CREATE	penjualan	Membuat penjualan SO-20261129-0015	testclient	2026-11-29 14:35:25.164925+00	\N	\N
63	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0015 dan mencatat stok keluar	testclient	2026-11-29 14:35:25.198872+00	\N	\N
64	3	CREATE	penjualan	Membuat penjualan SO-20261129-0016	testclient	2026-11-29 14:35:25.229721+00	\N	\N
65	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0016 dan mencatat stok keluar	testclient	2026-11-29 14:35:25.26937+00	\N	\N
66	3	CREATE	penjualan	Membuat penjualan SO-20261129-0017	testclient	2026-11-29 14:35:25.312237+00	\N	\N
67	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0017 dan mencatat stok keluar	testclient	2026-11-29 14:35:25.339954+00	\N	\N
68	3	CREATE	penjualan	Membuat penjualan SO-20261129-0018	testclient	2026-11-29 14:35:25.367211+00	\N	\N
69	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0018 dan mencatat stok keluar	testclient	2026-11-29 14:35:25.393007+00	\N	\N
71	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0019 dan mencatat stok keluar	testclient	2026-11-29 14:35:25.447216+00	\N	\N
73	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0020 dan mencatat stok keluar	testclient	2026-11-29 14:35:25.502811+00	\N	\N
75	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0021 dan mencatat stok keluar	testclient	2026-11-29 14:35:25.556775+00	\N	\N
77	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0022 dan mencatat stok keluar	testclient	2026-11-29 14:35:25.623+00	\N	\N
79	6	RUN_PREDICTION	proses_prediksi	Menjalankan Demand Forest V1 untuk Acceptance end-to-end T-END--1c3eae45	testclient	2026-11-29 14:35:25.888211+00	\N	\N
85	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0006	testclient	2026-11-29 14:35:26.846385+00	\N	\N
86	1	PRODUK_DELETE	produk	Memindahkan T-DELE-c0a02a30 ke data dihapus	testclient	2026-11-29 14:35:26.935683+00	\N	\N
90	1	CREATE	kategori_produk	Menambah kategori Unused 0fe18f23	testclient	2026-11-29 14:35:27.076633+00	\N	\N
92	1	KATEGORI_PRODUK_DELETE_PERMANENT	kategori_produk	Menghapus permanen Unused 0fe18f23	testclient	2026-11-29 14:35:27.141982+00	\N	\N
96	1	GUDANG_DELETE	gudang	Memindahkan Gudang Utama ke data dihapus	testclient	2026-11-29 14:35:27.279914+00	\N	\N
98	1	GUDANG_RESTORE	gudang	Memulihkan Gudang Utama	testclient	2026-11-29 14:35:27.358296+00	\N	\N
102	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:28.016177+00	\N	\N
70	3	CREATE	penjualan	Membuat penjualan SO-20261129-0019	testclient	2026-11-29 14:35:25.422151+00	\N	\N
72	3	CREATE	penjualan	Membuat penjualan SO-20261129-0020	testclient	2026-11-29 14:35:25.473568+00	\N	\N
74	3	CREATE	penjualan	Membuat penjualan SO-20261129-0021	testclient	2026-11-29 14:35:25.52997+00	\N	\N
76	3	CREATE	penjualan	Membuat penjualan SO-20261129-0022	testclient	2026-11-29 14:35:25.58962+00	\N	\N
78	6	RUN_PREDICTION	proses_prediksi	Menjalankan Demand Linear V1 untuk Acceptance end-to-end T-END--1c3eae45	testclient	2026-11-29 14:35:25.818986+00	\N	\N
80	6	RUN_PREDICTION	proses_prediksi	Menjalankan Demand ARIMA V1 untuk Acceptance end-to-end T-END--1c3eae45	testclient	2026-11-29 14:35:26.245073+00	\N	\N
81	4	CREATE_PURCHASE	rekomendasi_restok	Membuat PO-20261129-0005 dari rekomendasi 1	testclient	2026-11-29 14:35:26.457039+00	\N	\N
82	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:26.526571+00	\N	\N
83	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:26.685733+00	\N	\N
84	4	CREATE	pembelian	Membuat pembelian PO-20261129-0006	testclient	2026-11-29 14:35:26.814077+00	\N	\N
88	1	PRODUK_DELETE	produk	Memindahkan T-REST-e511a102 ke data dihapus	testclient	2026-11-29 14:35:27.013861+00	\N	\N
91	1	KATEGORI_PRODUK_DELETE	kategori_produk	Memindahkan Unused 0fe18f23 ke data dihapus	testclient	2026-11-29 14:35:27.10718+00	\N	\N
93	1	SUPPLIER_DELETE	supplier	Memindahkan CV Pangan Nusantara ke data dihapus	testclient	2026-11-29 14:35:27.179289+00	\N	\N
95	1	SUPPLIER_RESTORE	supplier	Memulihkan CV Pangan Nusantara	testclient	2026-11-29 14:35:27.247421+00	\N	\N
99	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:27.567221+00	\N	\N
100	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:27.698199+00	\N	\N
101	1	DATABASE_BACKUP_FAILED	database	Backup PostgreSQL gagal: simulated pg_dump failure	testclient	2026-11-29 14:35:27.968515+00	\N	\N
103	1	DATABASE_RESTORE	database	Restore database dari backup-20261129-143528-155609.postgresql.sql; backup pengaman before-restore-20261129-143528-809654.postgresql.sql	testclient	2026-11-29 14:35:30.561302+00	\N	\N
104	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:30.736346+00	\N	\N
105	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:35:32.370595+00	\N	\N
106	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:41.454952+00	\N	\N
107	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:41.703786+00	\N	\N
108	4	CREATE	pembelian	Membuat pembelian PO-20261129-0007	testclient	2026-11-29 14:36:42.097277+00	\N	\N
109	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0007	testclient	2026-11-29 14:36:42.142387+00	\N	\N
110	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0006 untuk PO-20261129-0007	testclient	2026-11-29 14:36:42.210786+00	\N	\N
111	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0007 untuk PO-20261129-0007	testclient	2026-11-29 14:36:42.264106+00	\N	\N
112	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:42.355306+00	\N	\N
113	4	CREATE	pembelian	Membuat pembelian PO-20261129-0008	testclient	2026-11-29 14:36:42.543991+00	\N	\N
114	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0008	testclient	2026-11-29 14:36:42.57737+00	\N	\N
115	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:42.65216+00	\N	\N
116	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:42.671759+00	\N	\N
117	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0008 untuk PO-20261129-0008	testclient	2026-11-29 14:36:42.869961+00	\N	\N
118	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:42.976275+00	\N	\N
119	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:43.118988+00	\N	\N
120	4	CREATE	pembelian	Membuat pembelian PO-20261129-0009	testclient	2026-11-29 14:36:43.274199+00	\N	\N
121	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0009	testclient	2026-11-29 14:36:43.321664+00	\N	\N
122	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0009 untuk PO-20261129-0009	testclient	2026-11-29 14:36:43.390094+00	\N	\N
123	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:43.432984+00	\N	\N
124	3	CREATE	penjualan	Membuat penjualan SO-20261129-0023	testclient	2026-11-29 14:36:43.623068+00	\N	\N
125	3	CREATE	penjualan	Membuat penjualan SO-20261129-0024	testclient	2026-11-29 14:36:43.661706+00	\N	\N
126	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:43.708952+00	\N	\N
127	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:43.708614+00	\N	\N
128	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0024 dan mencatat stok keluar	testclient	2026-11-29 14:36:43.89799+00	\N	\N
129	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:44.026612+00	\N	\N
130	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:44.18134+00	\N	\N
131	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:44.333558+00	\N	\N
132	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:44.541975+00	\N	\N
133	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:44.689682+00	\N	\N
134	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:44.839133+00	\N	\N
135	1	LOGOUT	auth	Keluar dari sistem	testclient	2026-11-29 14:36:44.991317+00	\N	\N
136	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:45.041988+00	\N	\N
137	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:45.189899+00	\N	\N
138	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:45.337419+00	\N	\N
139	6	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:45.457926+00	\N	\N
140	4	CREATE	pembelian	Membuat pembelian PO-20261129-0010	testclient	2026-11-29 14:36:45.583864+00	\N	\N
142	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0010 untuk PO-20261129-0010	testclient	2026-11-29 14:36:45.668142+00	\N	\N
144	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0025 dan mencatat stok keluar	testclient	2026-11-29 14:36:45.748262+00	\N	\N
146	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0026 dan mencatat stok keluar	testclient	2026-11-29 14:36:45.808727+00	\N	\N
148	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0027 dan mencatat stok keluar	testclient	2026-11-29 14:36:45.867424+00	\N	\N
150	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0028 dan mencatat stok keluar	testclient	2026-11-29 14:36:45.921702+00	\N	\N
152	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0029 dan mencatat stok keluar	testclient	2026-11-29 14:36:45.977436+00	\N	\N
154	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0030 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.03919+00	\N	\N
156	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0031 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.100056+00	\N	\N
158	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0032 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.166206+00	\N	\N
160	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0033 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.226843+00	\N	\N
162	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0034 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.28915+00	\N	\N
164	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0035 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.349372+00	\N	\N
166	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0036 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.407594+00	\N	\N
168	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0037 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.461303+00	\N	\N
170	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0038 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.517569+00	\N	\N
172	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0039 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.57209+00	\N	\N
174	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0040 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.624283+00	\N	\N
176	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0041 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.682443+00	\N	\N
178	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0042 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.739443+00	\N	\N
180	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0043 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.795443+00	\N	\N
182	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0044 dan mencatat stok keluar	testclient	2026-11-29 14:36:46.852189+00	\N	\N
184	6	RUN_PREDICTION	proses_prediksi	Menjalankan Demand Forest V1 untuk Acceptance end-to-end T-END--34a0c97b	testclient	2026-11-29 14:36:47.116012+00	\N	\N
190	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0012	testclient	2026-11-29 14:36:48.293603+00	\N	\N
191	1	PRODUK_DELETE	produk	Memindahkan T-DELE-fa6bed46 ke data dihapus	testclient	2026-11-29 14:36:48.362902+00	\N	\N
195	1	CREATE	kategori_produk	Menambah kategori Unused 3171d584	testclient	2026-11-29 14:36:48.517083+00	\N	\N
197	1	KATEGORI_PRODUK_DELETE_PERMANENT	kategori_produk	Menghapus permanen Unused 3171d584	testclient	2026-11-29 14:36:48.58516+00	\N	\N
201	1	GUDANG_DELETE	gudang	Memindahkan Gudang Utama ke data dihapus	testclient	2026-11-29 14:36:48.733463+00	\N	\N
203	1	GUDANG_RESTORE	gudang	Memulihkan Gudang Utama	testclient	2026-11-29 14:36:48.803303+00	\N	\N
207	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:49.59554+00	\N	\N
141	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0010	testclient	2026-11-29 14:36:45.613916+00	\N	\N
143	3	CREATE	penjualan	Membuat penjualan SO-20261129-0025	testclient	2026-11-29 14:36:45.715786+00	\N	\N
145	3	CREATE	penjualan	Membuat penjualan SO-20261129-0026	testclient	2026-11-29 14:36:45.778162+00	\N	\N
147	3	CREATE	penjualan	Membuat penjualan SO-20261129-0027	testclient	2026-11-29 14:36:45.840192+00	\N	\N
149	3	CREATE	penjualan	Membuat penjualan SO-20261129-0028	testclient	2026-11-29 14:36:45.89447+00	\N	\N
151	3	CREATE	penjualan	Membuat penjualan SO-20261129-0029	testclient	2026-11-29 14:36:45.950653+00	\N	\N
153	3	CREATE	penjualan	Membuat penjualan SO-20261129-0030	testclient	2026-11-29 14:36:46.008031+00	\N	\N
155	3	CREATE	penjualan	Membuat penjualan SO-20261129-0031	testclient	2026-11-29 14:36:46.071383+00	\N	\N
157	3	CREATE	penjualan	Membuat penjualan SO-20261129-0032	testclient	2026-11-29 14:36:46.135522+00	\N	\N
159	3	CREATE	penjualan	Membuat penjualan SO-20261129-0033	testclient	2026-11-29 14:36:46.199015+00	\N	\N
161	3	CREATE	penjualan	Membuat penjualan SO-20261129-0034	testclient	2026-11-29 14:36:46.259034+00	\N	\N
163	3	CREATE	penjualan	Membuat penjualan SO-20261129-0035	testclient	2026-11-29 14:36:46.317393+00	\N	\N
165	3	CREATE	penjualan	Membuat penjualan SO-20261129-0036	testclient	2026-11-29 14:36:46.378442+00	\N	\N
167	3	CREATE	penjualan	Membuat penjualan SO-20261129-0037	testclient	2026-11-29 14:36:46.434253+00	\N	\N
169	3	CREATE	penjualan	Membuat penjualan SO-20261129-0038	testclient	2026-11-29 14:36:46.488309+00	\N	\N
171	3	CREATE	penjualan	Membuat penjualan SO-20261129-0039	testclient	2026-11-29 14:36:46.544792+00	\N	\N
173	3	CREATE	penjualan	Membuat penjualan SO-20261129-0040	testclient	2026-11-29 14:36:46.597563+00	\N	\N
175	3	CREATE	penjualan	Membuat penjualan SO-20261129-0041	testclient	2026-11-29 14:36:46.655323+00	\N	\N
177	3	CREATE	penjualan	Membuat penjualan SO-20261129-0042	testclient	2026-11-29 14:36:46.709813+00	\N	\N
179	3	CREATE	penjualan	Membuat penjualan SO-20261129-0043	testclient	2026-11-29 14:36:46.767913+00	\N	\N
181	3	CREATE	penjualan	Membuat penjualan SO-20261129-0044	testclient	2026-11-29 14:36:46.824826+00	\N	\N
183	6	RUN_PREDICTION	proses_prediksi	Menjalankan Demand Linear V1 untuk Acceptance end-to-end T-END--34a0c97b	testclient	2026-11-29 14:36:47.044312+00	\N	\N
185	6	RUN_PREDICTION	proses_prediksi	Menjalankan Demand ARIMA V1 untuk Acceptance end-to-end T-END--34a0c97b	testclient	2026-11-29 14:36:47.557773+00	\N	\N
186	4	CREATE_PURCHASE	rekomendasi_restok	Membuat PO-20261129-0011 dari rekomendasi 4	testclient	2026-11-29 14:36:47.779162+00	\N	\N
187	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:47.853458+00	\N	\N
188	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:48.040259+00	\N	\N
189	4	CREATE	pembelian	Membuat pembelian PO-20261129-0012	testclient	2026-11-29 14:36:48.257087+00	\N	\N
193	1	PRODUK_DELETE	produk	Memindahkan T-REST-5bdb82ce ke data dihapus	testclient	2026-11-29 14:36:48.448289+00	\N	\N
196	1	KATEGORI_PRODUK_DELETE	kategori_produk	Memindahkan Unused 3171d584 ke data dihapus	testclient	2026-11-29 14:36:48.550179+00	\N	\N
198	1	SUPPLIER_DELETE	supplier	Memindahkan CV Pangan Nusantara ke data dihapus	testclient	2026-11-29 14:36:48.619906+00	\N	\N
200	1	SUPPLIER_RESTORE	supplier	Memulihkan CV Pangan Nusantara	testclient	2026-11-29 14:36:48.698537+00	\N	\N
204	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:49.009079+00	\N	\N
205	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:49.168491+00	\N	\N
206	1	DATABASE_BACKUP_FAILED	database	Backup PostgreSQL gagal: simulated pg_dump failure	testclient	2026-11-29 14:36:49.529273+00	\N	\N
208	1	DATABASE_RESTORE	database	Restore database dari backup-20261129-143649-768795.postgresql.sql; backup pengaman before-restore-20261129-143650-423087.postgresql.sql	testclient	2026-11-29 14:36:52.468697+00	\N	\N
209	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:52.648359+00	\N	\N
210	1	UPDATE	perangkat_iot	Memperbarui perangkat CHECK-AD0925BB3D7C	testclient	2026-11-29 14:36:52.826505+00	\N	\N
211	1	UPDATE	perangkat_iot	Memperbarui perangkat CHECK-AD0925BB3D7C	testclient	2026-11-29 14:36:52.861049+00	\N	\N
212	1	UPDATE	perangkat_iot	Memperbarui perangkat CHECK-AD0925BB3D7C	testclient	2026-11-29 14:36:52.911029+00	\N	\N
213	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:36:52.959316+00	\N	\N
214	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:06.6989+00	\N	\N
215	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:06.876526+00	\N	\N
216	4	CREATE	pembelian	Membuat pembelian PO-20261129-0013	testclient	2026-11-29 14:38:07.21053+00	\N	\N
217	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0013	testclient	2026-11-29 14:38:07.255594+00	\N	\N
218	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0011 untuk PO-20261129-0013	testclient	2026-11-29 14:38:07.328186+00	\N	\N
219	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0012 untuk PO-20261129-0013	testclient	2026-11-29 14:38:07.374192+00	\N	\N
220	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:07.455196+00	\N	\N
221	4	CREATE	pembelian	Membuat pembelian PO-20261129-0014	testclient	2026-11-29 14:38:07.587173+00	\N	\N
222	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0014	testclient	2026-11-29 14:38:07.621347+00	\N	\N
223	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:07.701068+00	\N	\N
224	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0013 untuk PO-20261129-0014	testclient	2026-11-29 14:38:07.905868+00	\N	\N
225	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:07.741959+00	\N	\N
226	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:08.030924+00	\N	\N
227	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:08.186146+00	\N	\N
228	4	CREATE	pembelian	Membuat pembelian PO-20261129-0015	testclient	2026-11-29 14:38:08.317725+00	\N	\N
229	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0015	testclient	2026-11-29 14:38:08.353841+00	\N	\N
230	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0014 untuk PO-20261129-0015	testclient	2026-11-29 14:38:08.40915+00	\N	\N
231	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:08.441601+00	\N	\N
232	3	CREATE	penjualan	Membuat penjualan SO-20261129-0045	testclient	2026-11-29 14:38:08.611476+00	\N	\N
233	3	CREATE	penjualan	Membuat penjualan SO-20261129-0046	testclient	2026-11-29 14:38:08.647786+00	\N	\N
234	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:08.695332+00	\N	\N
235	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:08.695782+00	\N	\N
236	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0046 dan mencatat stok keluar	testclient	2026-11-29 14:38:08.852549+00	\N	\N
237	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:08.972598+00	\N	\N
238	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:09.14673+00	\N	\N
239	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:09.329457+00	\N	\N
240	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:09.543729+00	\N	\N
241	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:09.711706+00	\N	\N
242	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:09.857665+00	\N	\N
243	1	LOGOUT	auth	Keluar dari sistem	testclient	2026-11-29 14:38:10.019362+00	\N	\N
244	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:10.062529+00	\N	\N
245	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:10.197379+00	\N	\N
246	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:10.319065+00	\N	\N
247	6	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:10.44487+00	\N	\N
248	4	CREATE	pembelian	Membuat pembelian PO-20261129-0016	testclient	2026-11-29 14:38:10.592225+00	\N	\N
249	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0016	testclient	2026-11-29 14:38:10.625234+00	\N	\N
250	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0015 untuk PO-20261129-0016	testclient	2026-11-29 14:38:10.682213+00	\N	\N
251	3	CREATE	penjualan	Membuat penjualan SO-20261129-0047	testclient	2026-11-29 14:38:10.720746+00	\N	\N
252	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0047 dan mencatat stok keluar	testclient	2026-11-29 14:38:10.749581+00	\N	\N
253	3	CREATE	penjualan	Membuat penjualan SO-20261129-0048	testclient	2026-11-29 14:38:10.779837+00	\N	\N
254	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0048 dan mencatat stok keluar	testclient	2026-11-29 14:38:10.810289+00	\N	\N
255	3	CREATE	penjualan	Membuat penjualan SO-20261129-0049	testclient	2026-11-29 14:38:10.844242+00	\N	\N
256	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0049 dan mencatat stok keluar	testclient	2026-11-29 14:38:10.873853+00	\N	\N
257	3	CREATE	penjualan	Membuat penjualan SO-20261129-0050	testclient	2026-11-29 14:38:10.902578+00	\N	\N
258	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0050 dan mencatat stok keluar	testclient	2026-11-29 14:38:10.931319+00	\N	\N
259	3	CREATE	penjualan	Membuat penjualan SO-20261129-0051	testclient	2026-11-29 14:38:10.960778+00	\N	\N
260	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0051 dan mencatat stok keluar	testclient	2026-11-29 14:38:10.988039+00	\N	\N
261	3	CREATE	penjualan	Membuat penjualan SO-20261129-0052	testclient	2026-11-29 14:38:11.015977+00	\N	\N
262	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0052 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.04492+00	\N	\N
263	3	CREATE	penjualan	Membuat penjualan SO-20261129-0053	testclient	2026-11-29 14:38:11.076908+00	\N	\N
264	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0053 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.103664+00	\N	\N
265	3	CREATE	penjualan	Membuat penjualan SO-20261129-0054	testclient	2026-11-29 14:38:11.129605+00	\N	\N
266	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0054 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.155608+00	\N	\N
267	3	CREATE	penjualan	Membuat penjualan SO-20261129-0055	testclient	2026-11-29 14:38:11.182196+00	\N	\N
268	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0055 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.207074+00	\N	\N
269	3	CREATE	penjualan	Membuat penjualan SO-20261129-0056	testclient	2026-11-29 14:38:11.232049+00	\N	\N
270	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0056 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.260184+00	\N	\N
271	3	CREATE	penjualan	Membuat penjualan SO-20261129-0057	testclient	2026-11-29 14:38:11.292763+00	\N	\N
272	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0057 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.323532+00	\N	\N
273	3	CREATE	penjualan	Membuat penjualan SO-20261129-0058	testclient	2026-11-29 14:38:11.354998+00	\N	\N
274	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0058 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.384134+00	\N	\N
276	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0059 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.446341+00	\N	\N
278	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0060 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.506523+00	\N	\N
280	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0061 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.564582+00	\N	\N
282	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0062 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.636421+00	\N	\N
284	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0063 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.697038+00	\N	\N
286	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0064 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.750905+00	\N	\N
288	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0065 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.809395+00	\N	\N
290	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0066 dan mencatat stok keluar	testclient	2026-11-29 14:38:11.863381+00	\N	\N
292	6	RUN_PREDICTION	proses_prediksi	Menjalankan Demand Forest V1 untuk Acceptance end-to-end T-END--a4f79c2a	testclient	2026-11-29 14:38:12.120095+00	\N	\N
298	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0018	testclient	2026-11-29 14:38:13.035509+00	\N	\N
299	1	PRODUK_DELETE	produk	Memindahkan T-DELE-7c857e43 ke data dihapus	testclient	2026-11-29 14:38:13.101813+00	\N	\N
303	1	CREATE	kategori_produk	Menambah kategori Unused fd6c4402	testclient	2026-11-29 14:38:13.2343+00	\N	\N
305	1	KATEGORI_PRODUK_DELETE_PERMANENT	kategori_produk	Menghapus permanen Unused fd6c4402	testclient	2026-11-29 14:38:13.300754+00	\N	\N
309	1	GUDANG_DELETE	gudang	Memindahkan Gudang Utama ke data dihapus	testclient	2026-11-29 14:38:13.455446+00	\N	\N
311	1	GUDANG_RESTORE	gudang	Memulihkan Gudang Utama	testclient	2026-11-29 14:38:13.523751+00	\N	\N
315	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:14.19437+00	\N	\N
275	3	CREATE	penjualan	Membuat penjualan SO-20261129-0059	testclient	2026-11-29 14:38:11.414772+00	\N	\N
277	3	CREATE	penjualan	Membuat penjualan SO-20261129-0060	testclient	2026-11-29 14:38:11.476099+00	\N	\N
279	3	CREATE	penjualan	Membuat penjualan SO-20261129-0061	testclient	2026-11-29 14:38:11.537969+00	\N	\N
281	3	CREATE	penjualan	Membuat penjualan SO-20261129-0062	testclient	2026-11-29 14:38:11.60074+00	\N	\N
283	3	CREATE	penjualan	Membuat penjualan SO-20261129-0063	testclient	2026-11-29 14:38:11.669157+00	\N	\N
285	3	CREATE	penjualan	Membuat penjualan SO-20261129-0064	testclient	2026-11-29 14:38:11.723667+00	\N	\N
287	3	CREATE	penjualan	Membuat penjualan SO-20261129-0065	testclient	2026-11-29 14:38:11.781116+00	\N	\N
289	3	CREATE	penjualan	Membuat penjualan SO-20261129-0066	testclient	2026-11-29 14:38:11.836705+00	\N	\N
291	6	RUN_PREDICTION	proses_prediksi	Menjalankan Demand Linear V1 untuk Acceptance end-to-end T-END--a4f79c2a	testclient	2026-11-29 14:38:12.055205+00	\N	\N
293	6	RUN_PREDICTION	proses_prediksi	Menjalankan Demand ARIMA V1 untuk Acceptance end-to-end T-END--a4f79c2a	testclient	2026-11-29 14:38:12.483497+00	\N	\N
294	4	CREATE_PURCHASE	rekomendasi_restok	Membuat PO-20261129-0017 dari rekomendasi 7	testclient	2026-11-29 14:38:12.659951+00	\N	\N
295	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:12.72253+00	\N	\N
296	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:12.864187+00	\N	\N
297	4	CREATE	pembelian	Membuat pembelian PO-20261129-0018	testclient	2026-11-29 14:38:13.001307+00	\N	\N
301	1	PRODUK_DELETE	produk	Memindahkan T-REST-d0651fcf ke data dihapus	testclient	2026-11-29 14:38:13.17111+00	\N	\N
304	1	KATEGORI_PRODUK_DELETE	kategori_produk	Memindahkan Unused fd6c4402 ke data dihapus	testclient	2026-11-29 14:38:13.267711+00	\N	\N
306	1	SUPPLIER_DELETE	supplier	Memindahkan CV Pangan Nusantara ke data dihapus	testclient	2026-11-29 14:38:13.337711+00	\N	\N
308	1	SUPPLIER_RESTORE	supplier	Memulihkan CV Pangan Nusantara	testclient	2026-11-29 14:38:13.418846+00	\N	\N
312	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:13.735062+00	\N	\N
313	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:13.878581+00	\N	\N
314	1	DATABASE_BACKUP_FAILED	database	Backup PostgreSQL gagal: simulated pg_dump failure	testclient	2026-11-29 14:38:14.150018+00	\N	\N
316	1	DATABASE_RESTORE	database	Restore database dari backup-20261129-143814-358093.postgresql.sql; backup pengaman before-restore-20261129-143814-938957.postgresql.sql	testclient	2026-11-29 14:38:17.087515+00	\N	\N
317	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:17.296576+00	\N	\N
318	1	UPDATE	perangkat_iot	Memperbarui perangkat CHECK-20C8C154A261	testclient	2026-11-29 14:38:17.489126+00	\N	\N
319	1	UPDATE	perangkat_iot	Memperbarui perangkat CHECK-20C8C154A261	testclient	2026-11-29 14:38:17.525405+00	\N	\N
320	1	UPDATE	perangkat_iot	Memperbarui perangkat CHECK-20C8C154A261	testclient	2026-11-29 14:38:17.578932+00	\N	\N
321	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 14:38:17.626606+00	\N	\N
322	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:26:11.428465+00	\N	\N
323	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:26:12.126795+00	\N	\N
324	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:26:12.446109+00	\N	\N
325	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:26:12.630874+00	\N	\N
326	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:26:12.880953+00	\N	\N
327	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:26:13.324245+00	\N	\N
328	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:26:13.494677+00	\N	\N
329	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:26:13.682007+00	\N	\N
330	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:28.556546+00	\N	\N
331	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:28.821213+00	\N	\N
332	4	CREATE	pembelian	Membuat pembelian PO-20261129-0019	testclient	2026-11-29 15:32:29.282642+00	\N	\N
333	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0019	testclient	2026-11-29 15:32:29.344269+00	\N	\N
334	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0016 untuk PO-20261129-0019	testclient	2026-11-29 15:32:29.424099+00	\N	\N
335	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0017 untuk PO-20261129-0019	testclient	2026-11-29 15:32:29.496207+00	\N	\N
336	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:29.585413+00	\N	\N
337	4	CREATE	pembelian	Membuat pembelian PO-20261129-0020	testclient	2026-11-29 15:32:29.851708+00	\N	\N
338	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0020	testclient	2026-11-29 15:32:29.886418+00	\N	\N
339	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:29.962723+00	\N	\N
340	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0018 untuk PO-20261129-0020	testclient	2026-11-29 15:32:30.227182+00	\N	\N
341	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:29.981921+00	\N	\N
342	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:30.351123+00	\N	\N
343	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:30.667089+00	\N	\N
344	4	CREATE	pembelian	Membuat pembelian PO-20261129-0021	testclient	2026-11-29 15:32:30.864276+00	\N	\N
349	3	CREATE	penjualan	Membuat penjualan SO-20261129-0068	testclient	2026-11-29 15:32:31.345413+00	\N	\N
350	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:31.395403+00	\N	\N
352	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0067 dan mencatat stok keluar	testclient	2026-11-29 15:32:31.568965+00	\N	\N
354	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:31.952365+00	\N	\N
356	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:32.377949+00	\N	\N
358	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:32.720508+00	\N	\N
360	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:32.954981+00	\N	\N
361	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:33.107548+00	\N	\N
362	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:33.255747+00	\N	\N
363	6	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:33.476168+00	\N	\N
364	4	CREATE	pembelian	Membuat pembelian PO-20261129-0022	testclient	2026-11-29 15:32:33.63992+00	\N	\N
366	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0020 untuk PO-20261129-0022	testclient	2026-11-29 15:32:33.734954+00	\N	\N
368	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0069 dan mencatat stok keluar	testclient	2026-11-29 15:32:33.823301+00	\N	\N
370	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0070 dan mencatat stok keluar	testclient	2026-11-29 15:32:33.898834+00	\N	\N
372	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0071 dan mencatat stok keluar	testclient	2026-11-29 15:32:33.975227+00	\N	\N
374	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0072 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.042002+00	\N	\N
376	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0073 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.111684+00	\N	\N
378	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0074 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.181747+00	\N	\N
380	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0075 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.253696+00	\N	\N
382	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0076 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.319108+00	\N	\N
384	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0077 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.388909+00	\N	\N
386	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0078 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.462087+00	\N	\N
388	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0079 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.535175+00	\N	\N
390	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0080 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.59717+00	\N	\N
392	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0081 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.658615+00	\N	\N
394	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0082 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.719289+00	\N	\N
396	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0083 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.784947+00	\N	\N
398	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0084 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.844406+00	\N	\N
400	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0085 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.907877+00	\N	\N
402	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0086 dan mencatat stok keluar	testclient	2026-11-29 15:32:34.97127+00	\N	\N
404	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0087 dan mencatat stok keluar	testclient	2026-11-29 15:32:35.028478+00	\N	\N
406	3	COMPLETE	penjualan	Menyelesaikan SO-20261129-0088 dan mencatat stok keluar	testclient	2026-11-29 15:32:35.089595+00	\N	\N
408	6	RUN_PREDICTION	proses_prediksi	Menjalankan Demand Forest V1 untuk Acceptance end-to-end T-END--ae147f21	testclient	2026-11-29 15:32:35.398585+00	\N	\N
414	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0024	testclient	2026-11-29 15:32:36.564301+00	\N	\N
415	1	PRODUK_DELETE	produk	Memindahkan T-DELE-515570d0 ke data dihapus	testclient	2026-11-29 15:32:36.632673+00	\N	\N
419	1	CREATE	kategori_produk	Menambah kategori Unused d511568c	testclient	2026-11-29 15:32:36.81517+00	\N	\N
421	1	KATEGORI_PRODUK_DELETE_PERMANENT	kategori_produk	Menghapus permanen Unused d511568c	testclient	2026-11-29 15:32:36.895404+00	\N	\N
425	1	GUDANG_DELETE	gudang	Memindahkan Gudang Utama ke data dihapus	testclient	2026-11-29 15:32:37.051853+00	\N	\N
427	1	GUDANG_RESTORE	gudang	Memulihkan Gudang Utama	testclient	2026-11-29 15:32:37.130631+00	\N	\N
431	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:37.908435+00	\N	\N
432	1	DATABASE_BACKUP	database	Membuat backup postgresql untuk 34 tabel: ambang_sensor, detail_pembelian, detail_penerimaan_barang, detail_penjualan, gudang, hasil_prediksi, jenis_sensor, kategori_produk, log_aktivitas, log_ingest_iot, model_prediksi, notifikasi_email, pelanggan, pembacaan_sensor, pembelian, penerimaan_barang, pengaturan_sistem, pengguna, penjualan, penyesuaian_stok, perangkat_iot, pergerakan_stok, peringatan_sensor, permission, produk, proses_prediksi, rekomendasi_restok, riwayat_backup_database, role, role_permission, satuan, sensor, supplier, supplier_produk	testclient	2026-11-29 15:32:38.045735+00	\N	\N
345	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0021	testclient	2026-11-29 15:32:30.904511+00	\N	\N
346	5	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261129-0019 untuk PO-20261129-0021	testclient	2026-11-29 15:32:30.965425+00	\N	\N
347	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:31.000773+00	\N	\N
348	3	CREATE	penjualan	Membuat penjualan SO-20261129-0067	testclient	2026-11-29 15:32:31.295944+00	\N	\N
351	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:31.395072+00	\N	\N
353	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:31.718997+00	\N	\N
355	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:32.149711+00	\N	\N
357	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:32.551651+00	\N	\N
359	1	LOGOUT	auth	Keluar dari sistem	testclient	2026-11-29 15:32:32.899857+00	\N	\N
365	4	SUBMIT	pembelian	Mengirim pesanan PO-20261129-0022	testclient	2026-11-29 15:32:33.673158+00	\N	\N
367	3	CREATE	penjualan	Membuat penjualan SO-20261129-0069	testclient	2026-11-29 15:32:33.783961+00	\N	\N
369	3	CREATE	penjualan	Membuat penjualan SO-20261129-0070	testclient	2026-11-29 15:32:33.861965+00	\N	\N
371	3	CREATE	penjualan	Membuat penjualan SO-20261129-0071	testclient	2026-11-29 15:32:33.937289+00	\N	\N
373	3	CREATE	penjualan	Membuat penjualan SO-20261129-0072	testclient	2026-11-29 15:32:34.009924+00	\N	\N
375	3	CREATE	penjualan	Membuat penjualan SO-20261129-0073	testclient	2026-11-29 15:32:34.077608+00	\N	\N
377	3	CREATE	penjualan	Membuat penjualan SO-20261129-0074	testclient	2026-11-29 15:32:34.146102+00	\N	\N
379	3	CREATE	penjualan	Membuat penjualan SO-20261129-0075	testclient	2026-11-29 15:32:34.219009+00	\N	\N
381	3	CREATE	penjualan	Membuat penjualan SO-20261129-0076	testclient	2026-11-29 15:32:34.288459+00	\N	\N
383	3	CREATE	penjualan	Membuat penjualan SO-20261129-0077	testclient	2026-11-29 15:32:34.351783+00	\N	\N
385	3	CREATE	penjualan	Membuat penjualan SO-20261129-0078	testclient	2026-11-29 15:32:34.42964+00	\N	\N
387	3	CREATE	penjualan	Membuat penjualan SO-20261129-0079	testclient	2026-11-29 15:32:34.497035+00	\N	\N
389	3	CREATE	penjualan	Membuat penjualan SO-20261129-0080	testclient	2026-11-29 15:32:34.567602+00	\N	\N
391	3	CREATE	penjualan	Membuat penjualan SO-20261129-0081	testclient	2026-11-29 15:32:34.627417+00	\N	\N
393	3	CREATE	penjualan	Membuat penjualan SO-20261129-0082	testclient	2026-11-29 15:32:34.688356+00	\N	\N
395	3	CREATE	penjualan	Membuat penjualan SO-20261129-0083	testclient	2026-11-29 15:32:34.751821+00	\N	\N
397	3	CREATE	penjualan	Membuat penjualan SO-20261129-0084	testclient	2026-11-29 15:32:34.815305+00	\N	\N
399	3	CREATE	penjualan	Membuat penjualan SO-20261129-0085	testclient	2026-11-29 15:32:34.87723+00	\N	\N
401	3	CREATE	penjualan	Membuat penjualan SO-20261129-0086	testclient	2026-11-29 15:32:34.940542+00	\N	\N
403	3	CREATE	penjualan	Membuat penjualan SO-20261129-0087	testclient	2026-11-29 15:32:35.000691+00	\N	\N
405	3	CREATE	penjualan	Membuat penjualan SO-20261129-0088	testclient	2026-11-29 15:32:35.058814+00	\N	\N
407	6	RUN_PREDICTION	proses_prediksi	Menjalankan Demand Linear V1 untuk Acceptance end-to-end T-END--ae147f21	testclient	2026-11-29 15:32:35.303123+00	\N	\N
409	6	RUN_PREDICTION	proses_prediksi	Menjalankan Demand ARIMA V1 untuk Acceptance end-to-end T-END--ae147f21	testclient	2026-11-29 15:32:35.837151+00	\N	\N
410	4	CREATE_PURCHASE	rekomendasi_restok	Membuat PO-20261129-0023 dari rekomendasi 10	testclient	2026-11-29 15:32:36.165834+00	\N	\N
411	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:36.235868+00	\N	\N
412	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:36.387813+00	\N	\N
413	4	CREATE	pembelian	Membuat pembelian PO-20261129-0024	testclient	2026-11-29 15:32:36.531116+00	\N	\N
417	1	PRODUK_DELETE	produk	Memindahkan T-REST-06b8459f ke data dihapus	testclient	2026-11-29 15:32:36.73795+00	\N	\N
420	1	KATEGORI_PRODUK_DELETE	kategori_produk	Memindahkan Unused d511568c ke data dihapus	testclient	2026-11-29 15:32:36.855255+00	\N	\N
422	1	SUPPLIER_DELETE	supplier	Memindahkan CV Pangan Nusantara ke data dihapus	testclient	2026-11-29 15:32:36.937018+00	\N	\N
424	1	SUPPLIER_RESTORE	supplier	Memulihkan CV Pangan Nusantara	testclient	2026-11-29 15:32:37.017167+00	\N	\N
428	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:37.365343+00	\N	\N
429	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-11-29 15:32:37.509209+00	\N	\N
430	1	DATABASE_BACKUP_FAILED	database	Backup PostgreSQL gagal: simulated pg_dump failure	testclient	2026-11-29 15:32:37.851308+00	\N	\N
\.


--
-- Data for Name: log_ingest_iot; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.log_ingest_iot (id_log, topic, kode_perangkat, kode_sensor, error_code, detail, payload_preview, dibuat_pada) FROM stdin;
1	iotumkm/ESP32-1E9580B3/WEIGHT-1E9580B3	ESP32-1E9580B3	WEIGHT-1E9580B3	MQTT_VALUE_OUT_OF_RANGE	Nilai 1000001 di luar rentang valid untuk Weight Test 1E9580B3		2026-11-29 14:35:27.474575+00
2	iotumkm/ESP32-1E9580B3/UNKNOWN	ESP32-1E9580B3	UNKNOWN	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-29 14:35:27.48624+00
3	iotumkm/ESP32-1E9580B3/WEIGHT-1E9580B3	ESP32-1E9580B3	WEIGHT-1E9580B3	MQTT_PAYLOAD_INVALID	[<class 'decimal.ConversionSyntax'>]	not-a-number	2026-11-29 14:35:27.491556+00
4	iotumkm/ESP32-1E9580B3/WEIGHT-1E9580B3	ESP32-1E9580B3	WEIGHT-1E9580B3	MQTT_PAYLOAD_INVALID	Expecting value: line 1 column 10 (char 9)	{"value":	2026-11-29 14:35:27.494818+00
5	iotumkm/ESP32-1E9580B3/WEIGHT-1E9580B3	ESP32-1E9580B3	WEIGHT-1E9580B3	MQTT_PAYLOAD_INVALID	[<class 'decimal.ConversionSyntax'>]	{"value": null, "status": "OK"}	2026-11-29 14:35:27.498286+00
6	iotumkm/ESP32-1E9580B3/WEIGHT-1E9580B3	ESP32-1E9580B3	WEIGHT-1E9580B3	MQTT_PAYLOAD_INVALID	Payload tidak valid	{"value": "NaN", "status": "OK"}	2026-11-29 14:35:27.501519+00
7	iotumkm/ESP32-1E9580B3/WEIGHT-1E9580B3	ESP32-1E9580B3	WEIGHT-1E9580B3	MQTT_VALUE_OUT_OF_RANGE	Nilai -1 di luar rentang valid untuk Weight Test 1E9580B3		2026-11-29 14:35:27.508017+00
8	iotumkm/ESP32-1E9580B3/TEMP-1E9580B3	ESP32-1E9580B3	TEMP-1E9580B3	MQTT_VALUE_OUT_OF_RANGE	Nilai 9999 di luar rentang valid untuk Temperature Test 1E9580B3		2026-11-29 14:35:27.515564+00
9	iotumkm/ESP32-1E9580B3/HUM-1E9580B3	ESP32-1E9580B3	HUM-1E9580B3	MQTT_VALUE_OUT_OF_RANGE	Nilai -20 di luar rentang valid untuk Humidity Test 1E9580B3		2026-11-29 14:35:27.523812+00
10	iotumkm/ESP32-1E9580B3/HUM-1E9580B3	ESP32-1E9580B3	HUM-1E9580B3	MQTT_VALUE_OUT_OF_RANGE	Nilai 200 di luar rentang valid untuk Humidity Test 1E9580B3		2026-11-29 14:35:27.531092+00
11	iotumkm/ESP32-UNKNOWN-1E9580B3/WEIGHT-1E9580B3	ESP32-UNKNOWN-1E9580B3	WEIGHT-1E9580B3	MQTT_DEVICE_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-29 14:35:27.537927+00
12	iotumkm/ESP32-A7EE2270/WEIGHT-A7EE2270	ESP32-A7EE2270	WEIGHT-A7EE2270	MQTT_VALUE_OUT_OF_RANGE	Nilai 1000001 di luar rentang valid untuk Weight Test A7EE2270		2026-11-29 14:36:48.913608+00
13	iotumkm/ESP32-A7EE2270/UNKNOWN	ESP32-A7EE2270	UNKNOWN	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-29 14:36:48.922936+00
14	iotumkm/ESP32-A7EE2270/WEIGHT-A7EE2270	ESP32-A7EE2270	WEIGHT-A7EE2270	MQTT_PAYLOAD_INVALID	[<class 'decimal.ConversionSyntax'>]	not-a-number	2026-11-29 14:36:48.929836+00
15	iotumkm/ESP32-A7EE2270/WEIGHT-A7EE2270	ESP32-A7EE2270	WEIGHT-A7EE2270	MQTT_PAYLOAD_INVALID	Expecting value: line 1 column 10 (char 9)	{"value":	2026-11-29 14:36:48.933222+00
16	iotumkm/ESP32-A7EE2270/WEIGHT-A7EE2270	ESP32-A7EE2270	WEIGHT-A7EE2270	MQTT_PAYLOAD_INVALID	[<class 'decimal.ConversionSyntax'>]	{"value": null, "status": "OK"}	2026-11-29 14:36:48.937018+00
17	iotumkm/ESP32-A7EE2270/WEIGHT-A7EE2270	ESP32-A7EE2270	WEIGHT-A7EE2270	MQTT_PAYLOAD_INVALID	Payload tidak valid	{"value": "NaN", "status": "OK"}	2026-11-29 14:36:48.94088+00
18	iotumkm/ESP32-A7EE2270/WEIGHT-A7EE2270	ESP32-A7EE2270	WEIGHT-A7EE2270	MQTT_VALUE_OUT_OF_RANGE	Nilai -1 di luar rentang valid untuk Weight Test A7EE2270		2026-11-29 14:36:48.948404+00
19	iotumkm/ESP32-A7EE2270/TEMP-A7EE2270	ESP32-A7EE2270	TEMP-A7EE2270	MQTT_VALUE_OUT_OF_RANGE	Nilai 9999 di luar rentang valid untuk Temperature Test A7EE2270		2026-11-29 14:36:48.95534+00
20	iotumkm/ESP32-A7EE2270/HUM-A7EE2270	ESP32-A7EE2270	HUM-A7EE2270	MQTT_VALUE_OUT_OF_RANGE	Nilai -20 di luar rentang valid untuk Humidity Test A7EE2270		2026-11-29 14:36:48.96229+00
21	iotumkm/ESP32-A7EE2270/HUM-A7EE2270	ESP32-A7EE2270	HUM-A7EE2270	MQTT_VALUE_OUT_OF_RANGE	Nilai 200 di luar rentang valid untuk Humidity Test A7EE2270		2026-11-29 14:36:48.969584+00
22	iotumkm/ESP32-UNKNOWN-A7EE2270/WEIGHT-A7EE2270	ESP32-UNKNOWN-A7EE2270	WEIGHT-A7EE2270	MQTT_DEVICE_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-29 14:36:48.976396+00
23	iotumkm/CHECK-AD0925BB3D7C/HEARTBEAT	CHECK-AD0925BB3D7C	HEARTBEAT	MQTT_DEVICE_UNKNOWN	Heartbeat berasal dari perangkat yang tidak terdaftar atau nonaktif	{"status":"ONLINE","source":"IOT"}	2026-11-29 14:36:52.88314+00
24	iotumkm/CHECK-AD0925BB3D7C/CHECK-AD0925BB3D7C	CHECK-AD0925BB3D7C	CHECK-AD0925BB3D7C	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-29 14:36:52.894991+00
25	iotumkm/ESP32-E54CA9B9/WEIGHT-E54CA9B9	ESP32-E54CA9B9	WEIGHT-E54CA9B9	MQTT_VALUE_OUT_OF_RANGE	Nilai 1000001 di luar rentang valid untuk Weight Test E54CA9B9		2026-11-29 14:38:13.625018+00
26	iotumkm/ESP32-E54CA9B9/UNKNOWN	ESP32-E54CA9B9	UNKNOWN	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-29 14:38:13.636443+00
27	iotumkm/ESP32-E54CA9B9/WEIGHT-E54CA9B9	ESP32-E54CA9B9	WEIGHT-E54CA9B9	MQTT_PAYLOAD_INVALID	[<class 'decimal.ConversionSyntax'>]	not-a-number	2026-11-29 14:38:13.641961+00
28	iotumkm/ESP32-E54CA9B9/WEIGHT-E54CA9B9	ESP32-E54CA9B9	WEIGHT-E54CA9B9	MQTT_PAYLOAD_INVALID	Expecting value: line 1 column 10 (char 9)	{"value":	2026-11-29 14:38:13.645964+00
29	iotumkm/ESP32-E54CA9B9/WEIGHT-E54CA9B9	ESP32-E54CA9B9	WEIGHT-E54CA9B9	MQTT_PAYLOAD_INVALID	[<class 'decimal.ConversionSyntax'>]	{"value": null, "status": "OK"}	2026-11-29 14:38:13.649636+00
30	iotumkm/ESP32-E54CA9B9/WEIGHT-E54CA9B9	ESP32-E54CA9B9	WEIGHT-E54CA9B9	MQTT_PAYLOAD_INVALID	Payload tidak valid	{"value": "NaN", "status": "OK"}	2026-11-29 14:38:13.653092+00
31	iotumkm/ESP32-E54CA9B9/WEIGHT-E54CA9B9	ESP32-E54CA9B9	WEIGHT-E54CA9B9	MQTT_VALUE_OUT_OF_RANGE	Nilai -1 di luar rentang valid untuk Weight Test E54CA9B9		2026-11-29 14:38:13.661662+00
32	iotumkm/ESP32-E54CA9B9/TEMP-E54CA9B9	ESP32-E54CA9B9	TEMP-E54CA9B9	MQTT_VALUE_OUT_OF_RANGE	Nilai 9999 di luar rentang valid untuk Temperature Test E54CA9B9		2026-11-29 14:38:13.66887+00
33	iotumkm/ESP32-E54CA9B9/HUM-E54CA9B9	ESP32-E54CA9B9	HUM-E54CA9B9	MQTT_VALUE_OUT_OF_RANGE	Nilai -20 di luar rentang valid untuk Humidity Test E54CA9B9		2026-11-29 14:38:13.677244+00
34	iotumkm/ESP32-E54CA9B9/HUM-E54CA9B9	ESP32-E54CA9B9	HUM-E54CA9B9	MQTT_VALUE_OUT_OF_RANGE	Nilai 200 di luar rentang valid untuk Humidity Test E54CA9B9		2026-11-29 14:38:13.686017+00
35	iotumkm/ESP32-UNKNOWN-E54CA9B9/WEIGHT-E54CA9B9	ESP32-UNKNOWN-E54CA9B9	WEIGHT-E54CA9B9	MQTT_DEVICE_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-29 14:38:13.694946+00
36	iotumkm/CHECK-20C8C154A261/HEARTBEAT	CHECK-20C8C154A261	HEARTBEAT	MQTT_DEVICE_UNKNOWN	Heartbeat berasal dari perangkat yang tidak terdaftar atau nonaktif	{"status":"ONLINE","source":"IOT"}	2026-11-29 14:38:17.550615+00
37	iotumkm/CHECK-20C8C154A261/CHECK-20C8C154A261	CHECK-20C8C154A261	CHECK-20C8C154A261	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-29 14:38:17.560546+00
38	iotumkm/ESP32-3ABB7C64/WEIGHT-3ABB7C64	ESP32-3ABB7C64	WEIGHT-3ABB7C64	MQTT_VALUE_OUT_OF_RANGE	Nilai 1000001 di luar rentang valid untuk Weight Test 3ABB7C64		2026-11-29 15:32:37.258368+00
39	iotumkm/ESP32-3ABB7C64/UNKNOWN	ESP32-3ABB7C64	UNKNOWN	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-29 15:32:37.275505+00
40	iotumkm/ESP32-3ABB7C64/WEIGHT-3ABB7C64	ESP32-3ABB7C64	WEIGHT-3ABB7C64	MQTT_PAYLOAD_INVALID	[<class 'decimal.ConversionSyntax'>]	not-a-number	2026-11-29 15:32:37.281228+00
41	iotumkm/ESP32-3ABB7C64/WEIGHT-3ABB7C64	ESP32-3ABB7C64	WEIGHT-3ABB7C64	MQTT_PAYLOAD_INVALID	Expecting value: line 1 column 10 (char 9)	{"value":	2026-11-29 15:32:37.284952+00
43	iotumkm/ESP32-3ABB7C64/WEIGHT-3ABB7C64	ESP32-3ABB7C64	WEIGHT-3ABB7C64	MQTT_PAYLOAD_INVALID	Payload tidak valid	{"value": "NaN", "status": "OK"}	2026-11-29 15:32:37.294981+00
44	iotumkm/ESP32-3ABB7C64/WEIGHT-3ABB7C64	ESP32-3ABB7C64	WEIGHT-3ABB7C64	MQTT_VALUE_OUT_OF_RANGE	Nilai -1 di luar rentang valid untuk Weight Test 3ABB7C64		2026-11-29 15:32:37.30208+00
46	iotumkm/ESP32-3ABB7C64/HUM-3ABB7C64	ESP32-3ABB7C64	HUM-3ABB7C64	MQTT_VALUE_OUT_OF_RANGE	Nilai -20 di luar rentang valid untuk Humidity Test 3ABB7C64		2026-11-29 15:32:37.318069+00
48	iotumkm/ESP32-UNKNOWN-3ABB7C64/WEIGHT-3ABB7C64	ESP32-UNKNOWN-3ABB7C64	WEIGHT-3ABB7C64	MQTT_DEVICE_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-29 15:32:37.33367+00
42	iotumkm/ESP32-3ABB7C64/WEIGHT-3ABB7C64	ESP32-3ABB7C64	WEIGHT-3ABB7C64	MQTT_PAYLOAD_INVALID	[<class 'decimal.ConversionSyntax'>]	{"value": null, "status": "OK"}	2026-11-29 15:32:37.290382+00
45	iotumkm/ESP32-3ABB7C64/TEMP-3ABB7C64	ESP32-3ABB7C64	TEMP-3ABB7C64	MQTT_VALUE_OUT_OF_RANGE	Nilai 9999 di luar rentang valid untuk Temperature Test 3ABB7C64		2026-11-29 15:32:37.31051+00
47	iotumkm/ESP32-3ABB7C64/HUM-3ABB7C64	ESP32-3ABB7C64	HUM-3ABB7C64	MQTT_VALUE_OUT_OF_RANGE	Nilai 200 di luar rentang valid untuk Humidity Test 3ABB7C64		2026-11-29 15:32:37.326261+00
\.


--
-- Data for Name: model_prediksi; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.model_prediksi (id_model, nama_model, algoritma, versi, parameter_model, is_aktif, tanggal_dibuat, deleted_at, deleted_by) FROM stdin;
1	Demand Linear V1	LINEAR_REGRESSION	v1.0	{}	t	2026-11-29 14:35:09.908343+00	\N	\N
2	Demand Forest V1	RANDOM_FOREST	v1.0	{"max_depth": 10, "n_estimators": 100}	t	2026-11-29 14:35:09.908343+00	\N	\N
3	Demand ARIMA V1	ARIMA	v1.0	{"order": [1, 1, 1]}	t	2026-11-29 14:35:09.908343+00	\N	\N
\.


--
-- Data for Name: notifikasi_email; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.notifikasi_email (id, event_key, category, recipient, subject, body, status, attempts, error, created_at, attempted_at, sent_at) FROM stdin;
\.


--
-- Data for Name: pelanggan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pelanggan (id_pelanggan, nama_pelanggan, telepon, email, alamat, deleted_at, deleted_by) FROM stdin;
\.


--
-- Data for Name: pembacaan_sensor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pembacaan_sensor (id_pembacaan, id_sensor, nilai, waktu_baca, sumber_data, nilai_raw, message_id, waktu_diterima, status_pembacaan) FROM stdin;
1	5	8.7000	2026-11-29 14:34:27.408699+00	IOT	12345.0000	msg-a2c10ea8-bf48-4426-a384-afc1cecbe863	2026-11-29 14:35:27.410165+00	OK
3	5	8.0000	2026-11-29 14:33:27.408722+00	IOT	12000.0000	late-864997e2-82ee-40f5-be44-49bf5a309685	2026-11-29 14:35:27.449356+00	OK
4	5	\N	2026-11-29 14:35:27.461253+00	IOT	\N	err-dbbc1bd5-f2f8-4e88-9622-d25ca39d3cb0	2026-11-29 14:35:27.459187+00	ERROR
5	8	25.0000	2026-11-29 14:35:30.637457+00	SIMULASI	\N	\N	2026-11-29 14:35:30.629998+00	OK
6	8	26.0000	2026-11-29 14:35:30.686079+00	IOT	\N	\N	2026-11-29 14:35:30.675335+00	OK
7	11	8.7000	2026-11-29 14:35:48.851765+00	IOT	12345.0000	msg-5a08f2f2-c89c-4548-bb72-18f903607357	2026-11-29 14:36:48.853019+00	OK
9	11	8.0000	2026-11-29 14:34:48.851781+00	IOT	12000.0000	late-e8212a37-98d1-459a-a385-88242ab3ccc6	2026-11-29 14:36:48.890626+00	OK
10	11	\N	2026-11-29 14:36:48.902266+00	IOT	\N	err-5d8b7fcc-015a-4051-b73c-046b0c9dcfbd	2026-11-29 14:36:48.900367+00	ERROR
11	14	25.0000	2026-11-29 14:36:52.554673+00	SIMULASI	\N	\N	2026-11-29 14:36:52.545756+00	OK
12	14	26.0000	2026-11-29 14:36:52.600869+00	IOT	\N	\N	2026-11-29 14:36:52.590894+00	OK
13	17	35.0000	2026-11-29 14:36:53.436207+00	SIMULASI	\N	\N	2026-11-29 14:36:53.433186+00	OK
14	17	36.0000	2026-11-29 14:36:53.447937+00	IOT	\N	\N	2026-11-29 14:36:53.444902+00	OK
15	18	8.7000	2026-11-29 14:37:13.569823+00	IOT	12345.0000	msg-86a2bee6-0a25-4a90-af69-e35314c66dad	2026-11-29 14:38:13.571103+00	OK
17	18	8.0000	2026-11-29 14:36:13.569839+00	IOT	12000.0000	late-a78a66c4-7ef6-4037-a972-9d5e7d67b11d	2026-11-29 14:38:13.604959+00	OK
18	18	\N	2026-11-29 14:38:13.615129+00	IOT	\N	err-f51598a6-3724-429f-bcd9-01e9a250737f	2026-11-29 14:38:13.613623+00	ERROR
19	21	25.0000	2026-11-29 14:38:17.182536+00	SIMULASI	\N	\N	2026-11-29 14:38:17.172577+00	OK
20	21	26.0000	2026-11-29 14:38:17.236554+00	IOT	\N	\N	2026-11-29 14:38:17.226183+00	OK
21	24	35.0000	2026-11-29 14:38:18.215273+00	SIMULASI	\N	\N	2026-11-29 14:38:18.211891+00	OK
22	24	36.0000	2026-11-29 14:38:18.227914+00	IOT	\N	\N	2026-11-29 14:38:18.225157+00	OK
23	25	8.7000	2026-11-29 15:31:37.194217+00	IOT	12345.0000	msg-df5773c9-b4b1-4b59-a2ba-61aca03c5639	2026-11-29 15:32:37.19545+00	OK
25	25	8.0000	2026-11-29 15:30:37.194233+00	IOT	12000.0000	late-be488fba-5278-429a-970f-8b7122d66f3d	2026-11-29 15:32:37.235773+00	OK
26	25	\N	2026-11-29 15:32:37.247723+00	IOT	\N	err-c3fb0fb2-b3ca-4777-8dd8-90800eb20315	2026-11-29 15:32:37.245928+00	ERROR
\.


--
-- Data for Name: pembelian; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pembelian (id_pembelian, id_supplier, id_gudang, id_pengguna, nomor_pembelian, tanggal_pembelian, status, catatan) FROM stdin;
1	1	1	4	PO-20261129-0001	2026-11-29 00:00:00+00	DITERIMA	Automated acceptance test
2	1	1	4	PO-20261129-0002	2026-11-29 00:00:00+00	DIPESAN	Automated acceptance test
3	1	1	4	PO-20261129-0003	2026-11-29 00:00:00+00	DITERIMA	Automated acceptance test
4	1	1	4	PO-20261129-0004	2026-11-29 00:00:00+00	DITERIMA	Automated acceptance test
5	1	1	4	PO-20261129-0005	2026-11-29 00:00:00+00	DRAFT	Dibuat dari rekomendasi restok #1
6	1	1	4	PO-20261129-0006	2026-11-29 00:00:00+00	DIPESAN	Automated acceptance test
7	1	1	4	PO-20261129-0007	2026-11-29 00:00:00+00	DITERIMA	Automated acceptance test
8	1	1	4	PO-20261129-0008	2026-11-29 00:00:00+00	DIPESAN	Automated acceptance test
9	1	1	4	PO-20261129-0009	2026-11-29 00:00:00+00	DITERIMA	Automated acceptance test
10	1	1	4	PO-20261129-0010	2026-11-29 00:00:00+00	DITERIMA	Automated acceptance test
11	1	1	4	PO-20261129-0011	2026-11-29 00:00:00+00	DRAFT	Dibuat dari rekomendasi restok #4
12	1	1	4	PO-20261129-0012	2026-11-29 00:00:00+00	DIPESAN	Automated acceptance test
13	1	1	4	PO-20261129-0013	2026-11-29 00:00:00+00	DITERIMA	Automated acceptance test
14	1	1	4	PO-20261129-0014	2026-11-29 00:00:00+00	DIPESAN	Automated acceptance test
15	1	1	4	PO-20261129-0015	2026-11-29 00:00:00+00	DITERIMA	Automated acceptance test
16	1	1	4	PO-20261129-0016	2026-11-29 00:00:00+00	DITERIMA	Automated acceptance test
17	1	1	4	PO-20261129-0017	2026-11-29 00:00:00+00	DRAFT	Dibuat dari rekomendasi restok #7
18	1	1	4	PO-20261129-0018	2026-11-29 00:00:00+00	DIPESAN	Automated acceptance test
19	1	1	4	PO-20261129-0019	2026-11-29 00:00:00+00	DITERIMA	Automated acceptance test
20	1	1	4	PO-20261129-0020	2026-11-29 00:00:00+00	DIPESAN	Automated acceptance test
21	1	1	4	PO-20261129-0021	2026-11-29 00:00:00+00	DITERIMA	Automated acceptance test
22	1	1	4	PO-20261129-0022	2026-11-29 00:00:00+00	DITERIMA	Automated acceptance test
23	1	1	4	PO-20261129-0023	2026-11-29 00:00:00+00	DRAFT	Dibuat dari rekomendasi restok #10
24	1	1	4	PO-20261129-0024	2026-11-29 00:00:00+00	DIPESAN	Automated acceptance test
\.


--
-- Data for Name: penerimaan_barang; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.penerimaan_barang (id_penerimaan, id_pembelian, id_pengguna, nomor_penerimaan, tanggal_penerimaan, catatan) FROM stdin;
1	1	5	GR-20261129-0001	2026-11-29 00:00:00+00	Automated acceptance test
2	1	5	GR-20261129-0002	2026-11-29 00:00:00+00	Automated acceptance test
3	2	5	GR-20261129-0003	2026-11-29 00:00:00+00	Automated acceptance test
4	3	5	GR-20261129-0004	2026-11-29 00:00:00+00	Automated acceptance test
5	4	5	GR-20261129-0005	2026-11-29 00:00:00+00	Automated acceptance test
6	7	5	GR-20261129-0006	2026-11-29 00:00:00+00	Automated acceptance test
7	7	5	GR-20261129-0007	2026-11-29 00:00:00+00	Automated acceptance test
8	8	5	GR-20261129-0008	2026-11-29 00:00:00+00	Automated acceptance test
9	9	5	GR-20261129-0009	2026-11-29 00:00:00+00	Automated acceptance test
10	10	5	GR-20261129-0010	2026-11-29 00:00:00+00	Automated acceptance test
11	13	5	GR-20261129-0011	2026-11-29 00:00:00+00	Automated acceptance test
12	13	5	GR-20261129-0012	2026-11-29 00:00:00+00	Automated acceptance test
13	14	5	GR-20261129-0013	2026-11-29 00:00:00+00	Automated acceptance test
14	15	5	GR-20261129-0014	2026-11-29 00:00:00+00	Automated acceptance test
15	16	5	GR-20261129-0015	2026-11-29 00:00:00+00	Automated acceptance test
16	19	5	GR-20261129-0016	2026-11-29 00:00:00+00	Automated acceptance test
17	19	5	GR-20261129-0017	2026-11-29 00:00:00+00	Automated acceptance test
18	20	5	GR-20261129-0018	2026-11-29 00:00:00+00	Automated acceptance test
19	21	5	GR-20261129-0019	2026-11-29 00:00:00+00	Automated acceptance test
20	22	5	GR-20261129-0020	2026-11-29 00:00:00+00	Automated acceptance test
\.


--
-- Data for Name: pengaturan_sistem; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pengaturan_sistem (kunci, nilai, diperbarui_pada) FROM stdin;
support_email	admin@iotumkm.local	2026-11-29 14:35:09.908343+00
timezone	Asia/Jakarta	2026-11-29 14:35:09.908343+00
manager_name		2026-11-29 14:35:09.908343+00
company_address		2026-11-29 14:35:09.908343+00
contact_phone		2026-11-29 14:35:09.908343+00
logo_url		2026-11-29 14:35:09.908343+00
favicon_url		2026-11-29 14:35:09.908343+00
notification_email_enabled	true	2026-11-29 14:35:09.908343+00
notification_worker_enabled	false	2026-11-29 14:38:18.427491+00
notify_low_stock	true	2026-11-29 14:35:09.908343+00
notify_iot_alerts	true	2026-11-29 14:35:09.908343+00
daily_digest	false	2026-11-29 14:35:09.908343+00
security_session_minutes	480	2026-11-29 14:35:09.908343+00
security_min_password_length	8	2026-11-29 14:35:09.908343+00
security_location_audit	true	2026-11-29 14:35:09.908343+00
iot_stock_tolerance_percent	5	2026-11-29 14:35:04.596691+00
iot_stock_critical_percent	10	2026-11-29 14:35:04.596691+00
iot_device_offline_minutes	5	2026-11-29 14:35:04.596691+00
iot_validation_temperature_min	-100	2026-11-29 14:35:04.596691+00
iot_validation_temperature_max	150	2026-11-29 14:35:04.596691+00
iot_validation_humidity_min	0	2026-11-29 14:35:04.596691+00
restore-marker-5c614efe-fce1-47c5-997c-62d609662548	must disappear	2026-11-29 15:32:38.867532+00
iot_validation_humidity_max	100	2026-11-29 14:35:04.596691+00
iot_validation_weight_min	0	2026-11-29 14:35:04.596691+00
iot_validation_weight_max	1000000	2026-11-29 14:35:04.596691+00
site_name	Sistem Manajemen Rantai Pasok UMKM	2026-11-29 14:35:09.908343+00
site_short_name	SIMPAS UMKM	2026-11-29 14:35:09.908343+00
site_tagline	Kendali stok, sensor, dan keputusan usaha dalam satu sistem.	2026-11-29 14:35:09.908343+00
\.


--
-- Data for Name: pengguna; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pengguna (id_pengguna, id_role, nama, email, password_hash, is_aktif, terakhir_login, dibuat_pada, diperbarui_pada, deleted_at, deleted_by, is_superadmin, telepon, is_demo) FROM stdin;
2	2	Admin SIMPAS	staff@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$X0bSIAS2Pe1D1Unodnlw6w$q74PimsrAQnslNGAykUe2QW+g528BFZhJw48wRZmIkk	t	2026-11-29 14:38:17.748614+00	2026-11-29 14:35:09.908343+00	2026-11-29 14:38:17.626606+00	\N	\N	f	\N	t
5	5	Dian Petugas Gudang	gudang@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$MZ4rjej0JHzj5hO07hpBdg$EYUZ5fBIjnoB/IBr4VwldSQgxEHMgh5ynCnCEaLkVWs	t	2026-11-29 15:32:33.230978+00	2026-11-29 14:35:09.908343+00	2026-11-29 15:32:33.107548+00	\N	\N	f	\N	t
6	6	Arif Data Analyst	analyst@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$6PVJR3Jd9LxUOPg5CZyBWg$OssMFlbsYTjfp9LILPoQMY118qE0d9ZlS/O4bEmNqq0	t	2026-11-29 15:32:33.614882+00	2026-11-29 14:35:09.908343+00	2026-11-29 15:32:33.476168+00	\N	\N	f	\N	t
4	4	Bima Purchasing	purchasing@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$WUGBwlaewdtUFpB+7//CYg$ZloZwcfS2r7QN9wE7HjjUm6f9nrIY+PQLc7wLCb8fAw	t	2026-11-29 15:32:36.506049+00	2026-11-29 14:35:09.908343+00	2026-11-29 15:32:36.387813+00	\N	\N	f	\N	t
3	3	Ratna Pemilik	owner@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$BY2O1WwTTJo/h8MTQSVNkA$AWamiFa+d98yfDdJw7IOcVqmHEY+CUDG3uXIt6yjcp4	t	2026-11-29 15:32:37.619745+00	2026-11-29 14:35:09.908343+00	2026-11-29 15:32:37.509209+00	\N	\N	f	\N	t
1	1	Superadmin SIMPAS	admin@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$8aB+roMw54nuTUPPGGOiIA$p82VhV4eHLY9WUUgcy+XuW7onhJbj03F0qBtKVBIygU	t	2026-11-29 15:32:38.020152+00	2026-11-29 14:35:09.908343+00	2026-11-29 15:32:37.908435+00	\N	\N	t	\N	t
\.


--
-- Data for Name: penjualan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.penjualan (id_penjualan, id_pelanggan, id_gudang, id_pengguna, nomor_penjualan, tanggal_penjualan, status, catatan) FROM stdin;
2	\N	1	3	SO-20261129-0002	2026-11-29 00:00:00+00	DRAFT	Concurrent sale acceptance test
1	\N	1	3	SO-20261129-0001	2026-11-29 00:00:00+00	SELESAI	Concurrent sale acceptance test
3	\N	1	3	SO-20261129-0003	2026-11-09 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
4	\N	1	3	SO-20261129-0004	2026-11-10 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
5	\N	1	3	SO-20261129-0005	2026-11-11 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
6	\N	1	3	SO-20261129-0006	2026-11-12 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
7	\N	1	3	SO-20261129-0007	2026-11-13 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
8	\N	1	3	SO-20261129-0008	2026-11-14 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
9	\N	1	3	SO-20261129-0009	2026-11-15 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
10	\N	1	3	SO-20261129-0010	2026-11-16 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
11	\N	1	3	SO-20261129-0011	2026-11-17 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
12	\N	1	3	SO-20261129-0012	2026-11-18 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
13	\N	1	3	SO-20261129-0013	2026-11-19 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
14	\N	1	3	SO-20261129-0014	2026-11-20 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
15	\N	1	3	SO-20261129-0015	2026-11-21 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
16	\N	1	3	SO-20261129-0016	2026-11-22 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
17	\N	1	3	SO-20261129-0017	2026-11-23 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
18	\N	1	3	SO-20261129-0018	2026-11-24 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
19	\N	1	3	SO-20261129-0019	2026-11-25 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
20	\N	1	3	SO-20261129-0020	2026-11-26 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
21	\N	1	3	SO-20261129-0021	2026-11-27 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
22	\N	1	3	SO-20261129-0022	2026-11-28 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
23	\N	1	3	SO-20261129-0023	2026-11-29 00:00:00+00	DRAFT	Concurrent sale acceptance test
24	\N	1	3	SO-20261129-0024	2026-11-29 00:00:00+00	SELESAI	Concurrent sale acceptance test
25	\N	1	3	SO-20261129-0025	2026-11-09 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
26	\N	1	3	SO-20261129-0026	2026-11-10 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
27	\N	1	3	SO-20261129-0027	2026-11-11 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
28	\N	1	3	SO-20261129-0028	2026-11-12 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
29	\N	1	3	SO-20261129-0029	2026-11-13 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
30	\N	1	3	SO-20261129-0030	2026-11-14 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
31	\N	1	3	SO-20261129-0031	2026-11-15 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
32	\N	1	3	SO-20261129-0032	2026-11-16 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
33	\N	1	3	SO-20261129-0033	2026-11-17 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
34	\N	1	3	SO-20261129-0034	2026-11-18 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
35	\N	1	3	SO-20261129-0035	2026-11-19 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
36	\N	1	3	SO-20261129-0036	2026-11-20 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
37	\N	1	3	SO-20261129-0037	2026-11-21 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
38	\N	1	3	SO-20261129-0038	2026-11-22 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
39	\N	1	3	SO-20261129-0039	2026-11-23 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
40	\N	1	3	SO-20261129-0040	2026-11-24 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
41	\N	1	3	SO-20261129-0041	2026-11-25 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
42	\N	1	3	SO-20261129-0042	2026-11-26 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
43	\N	1	3	SO-20261129-0043	2026-11-27 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
44	\N	1	3	SO-20261129-0044	2026-11-28 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
45	\N	1	3	SO-20261129-0045	2026-11-29 00:00:00+00	DRAFT	Concurrent sale acceptance test
46	\N	1	3	SO-20261129-0046	2026-11-29 00:00:00+00	SELESAI	Concurrent sale acceptance test
47	\N	1	3	SO-20261129-0047	2026-11-09 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
48	\N	1	3	SO-20261129-0048	2026-11-10 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
49	\N	1	3	SO-20261129-0049	2026-11-11 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
50	\N	1	3	SO-20261129-0050	2026-11-12 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
51	\N	1	3	SO-20261129-0051	2026-11-13 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
52	\N	1	3	SO-20261129-0052	2026-11-14 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
53	\N	1	3	SO-20261129-0053	2026-11-15 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
54	\N	1	3	SO-20261129-0054	2026-11-16 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
55	\N	1	3	SO-20261129-0055	2026-11-17 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
56	\N	1	3	SO-20261129-0056	2026-11-18 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
57	\N	1	3	SO-20261129-0057	2026-11-19 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
58	\N	1	3	SO-20261129-0058	2026-11-20 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
59	\N	1	3	SO-20261129-0059	2026-11-21 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
60	\N	1	3	SO-20261129-0060	2026-11-22 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
61	\N	1	3	SO-20261129-0061	2026-11-23 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
62	\N	1	3	SO-20261129-0062	2026-11-24 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
63	\N	1	3	SO-20261129-0063	2026-11-25 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
64	\N	1	3	SO-20261129-0064	2026-11-26 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
65	\N	1	3	SO-20261129-0065	2026-11-27 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
66	\N	1	3	SO-20261129-0066	2026-11-28 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
68	\N	1	3	SO-20261129-0068	2026-11-29 00:00:00+00	DRAFT	Concurrent sale acceptance test
67	\N	1	3	SO-20261129-0067	2026-11-29 00:00:00+00	SELESAI	Concurrent sale acceptance test
69	\N	1	3	SO-20261129-0069	2026-11-09 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
70	\N	1	3	SO-20261129-0070	2026-11-10 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
71	\N	1	3	SO-20261129-0071	2026-11-11 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
72	\N	1	3	SO-20261129-0072	2026-11-12 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
73	\N	1	3	SO-20261129-0073	2026-11-13 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
74	\N	1	3	SO-20261129-0074	2026-11-14 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
75	\N	1	3	SO-20261129-0075	2026-11-15 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
76	\N	1	3	SO-20261129-0076	2026-11-16 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
77	\N	1	3	SO-20261129-0077	2026-11-17 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
78	\N	1	3	SO-20261129-0078	2026-11-18 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
79	\N	1	3	SO-20261129-0079	2026-11-19 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
80	\N	1	3	SO-20261129-0080	2026-11-20 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
81	\N	1	3	SO-20261129-0081	2026-11-21 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
82	\N	1	3	SO-20261129-0082	2026-11-22 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
83	\N	1	3	SO-20261129-0083	2026-11-23 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
84	\N	1	3	SO-20261129-0084	2026-11-24 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
85	\N	1	3	SO-20261129-0085	2026-11-25 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
86	\N	1	3	SO-20261129-0086	2026-11-26 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
87	\N	1	3	SO-20261129-0087	2026-11-27 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
88	\N	1	3	SO-20261129-0088	2026-11-28 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
\.


--
-- Data for Name: penyesuaian_stok; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.penyesuaian_stok (id_penyesuaian, nomor_penyesuaian, id_produk, id_gudang, id_pengguna, jenis_penyesuaian, jumlah, alasan, catatan, dibuat_pada) FROM stdin;
\.


--
-- Data for Name: perangkat_iot; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.perangkat_iot (id_perangkat, id_gudang, kode_perangkat, nama_perangkat, tipe_perangkat, status, waktu_terakhir_online, deleted_at, deleted_by, firmware_version, alasan_boot, status_sensor, heartbeat_terakhir) FROM stdin;
1	1	IOT-GW-001	Gateway Gudang Utama	ESP32 Gateway	ONLINE	2026-11-29 14:35:09.908343+00	\N	\N	\N	\N	{}	\N
2	1	IOT-GW-002	Gateway Zona B	ESP32 Gateway	GANGGUAN	2026-11-29 14:23:09.908343+00	\N	\N	\N	\N	{}	\N
3	1	ESP32-1E9580B3	ESP32-1E9580B3	ESP32	ONLINE	2026-11-29 14:35:27.459187+00	\N	\N	\N	\N	{"WEIGHT-1E9580B3": "ERROR"}	\N
4	1	CHECK-C7630E8AE4E8	CHECK-C7630E8AE4E8	\N	OFFLINE	2026-11-27 14:35:30.703937+00	\N	\N	\N	\N	{"CHECK-C7630E8AE4E8": "OK"}	2026-11-29 14:35:30.667627+00
5	1	CHECK-30011E71A479	CHECK-30011E71A479	\N	OFFLINE	\N	\N	\N	\N	\N	{}	\N
6	1	CHECK-CB0DC5665692	CHECK-CB0DC5665692	\N	OFFLINE	\N	\N	\N	\N	\N	{}	\N
7	1	ESP32-A7EE2270	ESP32-A7EE2270	ESP32	ONLINE	2026-11-29 14:36:48.900367+00	\N	\N	\N	\N	{"WEIGHT-A7EE2270": "ERROR"}	\N
8	1	CHECK-823E8B4505C3	CHECK-823E8B4505C3	\N	OFFLINE	2026-11-27 14:36:52.617835+00	\N	\N	\N	\N	{"CHECK-823E8B4505C3": "OK"}	2026-11-29 14:36:52.583228+00
9	1	CHECK-AD0925BB3D7C	CHECK-AD0925BB3D7C	\N	OFFLINE	\N	\N	\N	\N	\N	{}	\N
10	1	CHECK-1449F575C02A	CHECK-1449F575C02A	\N	OFFLINE	\N	\N	\N	\N	\N	{}	\N
11	1	CHECK-0C15AF80319F	CHECK-0C15AF80319F	\N	ONLINE	2026-11-29 14:36:53.444902+00	\N	\N	\N	\N	{"CHECK-0C15AF80319F": "OK"}	\N
12	1	ESP32-E54CA9B9	ESP32-E54CA9B9	ESP32	ONLINE	2026-11-29 14:38:13.613623+00	\N	\N	\N	\N	{"WEIGHT-E54CA9B9": "ERROR"}	\N
13	1	CHECK-763DE4CFDAA1	CHECK-763DE4CFDAA1	\N	OFFLINE	2026-11-27 14:38:17.261296+00	\N	\N	\N	\N	{"CHECK-763DE4CFDAA1": "OK"}	2026-11-29 14:38:17.217591+00
14	1	CHECK-20C8C154A261	CHECK-20C8C154A261	\N	OFFLINE	\N	\N	\N	\N	\N	{}	\N
15	1	CHECK-9F28E45C5E08	CHECK-9F28E45C5E08	\N	OFFLINE	\N	\N	\N	\N	\N	{}	\N
16	1	CHECK-4C6B0F753227	CHECK-4C6B0F753227	\N	ONLINE	2026-11-29 14:38:18.225157+00	\N	\N	\N	\N	{"CHECK-4C6B0F753227": "OK"}	\N
17	1	ESP32-3ABB7C64	ESP32-3ABB7C64	ESP32	ONLINE	2026-11-29 15:32:37.245928+00	\N	\N	\N	\N	{"WEIGHT-3ABB7C64": "ERROR"}	\N
\.


--
-- Data for Name: pergerakan_stok; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pergerakan_stok (id_pergerakan, id_produk, id_gudang, id_pengguna, id_detail_pembelian, id_detail_penjualan, jenis_pergerakan, jumlah, waktu_pergerakan, keterangan, id_detail_penerimaan, id_penyesuaian) FROM stdin;
1	3	1	5	1	\N	MASUK	4.00	2026-11-29 14:35:21.272509+00	Penerimaan GR-20261129-0001	1	\N
2	3	1	5	1	\N	MASUK	6.00	2026-11-29 14:35:21.323554+00	Penerimaan GR-20261129-0002	2	\N
3	4	1	5	2	\N	MASUK	3.00	2026-11-29 14:35:21.795189+00	Penerimaan GR-20261129-0003	3	\N
4	5	1	5	3	\N	MASUK	10.00	2026-11-29 14:35:22.225018+00	Penerimaan GR-20261129-0004	4	\N
5	5	1	3	\N	1	KELUAR	8.00	2026-11-29 14:35:22.698005+00	Penjualan SO-20261129-0001	\N	\N
6	6	1	5	4	\N	MASUK	50.00	2026-11-29 14:35:24.400126+00	Penerimaan GR-20261129-0005	5	\N
7	6	1	3	\N	3	KELUAR	1.00	2026-11-29 14:35:24.464054+00	Penjualan SO-20261129-0003	\N	\N
8	6	1	3	\N	4	KELUAR	1.00	2026-11-29 14:35:24.518465+00	Penjualan SO-20261129-0004	\N	\N
9	6	1	3	\N	5	KELUAR	1.00	2026-11-29 14:35:24.574003+00	Penjualan SO-20261129-0005	\N	\N
10	6	1	3	\N	6	KELUAR	1.00	2026-11-29 14:35:24.627996+00	Penjualan SO-20261129-0006	\N	\N
11	6	1	3	\N	7	KELUAR	1.00	2026-11-29 14:35:24.686416+00	Penjualan SO-20261129-0007	\N	\N
12	6	1	3	\N	8	KELUAR	1.00	2026-11-29 14:35:24.750683+00	Penjualan SO-20261129-0008	\N	\N
13	6	1	3	\N	9	KELUAR	1.00	2026-11-29 14:35:24.811712+00	Penjualan SO-20261129-0009	\N	\N
14	6	1	3	\N	10	KELUAR	1.00	2026-11-29 14:35:24.870903+00	Penjualan SO-20261129-0010	\N	\N
15	6	1	3	\N	11	KELUAR	1.00	2026-11-29 14:35:24.927423+00	Penjualan SO-20261129-0011	\N	\N
16	6	1	3	\N	12	KELUAR	1.00	2026-11-29 14:35:24.995862+00	Penjualan SO-20261129-0012	\N	\N
17	6	1	3	\N	13	KELUAR	1.00	2026-11-29 14:35:25.061572+00	Penjualan SO-20261129-0013	\N	\N
18	6	1	3	\N	14	KELUAR	1.00	2026-11-29 14:35:25.131628+00	Penjualan SO-20261129-0014	\N	\N
19	6	1	3	\N	15	KELUAR	1.00	2026-11-29 14:35:25.198872+00	Penjualan SO-20261129-0015	\N	\N
20	6	1	3	\N	16	KELUAR	1.00	2026-11-29 14:35:25.26937+00	Penjualan SO-20261129-0016	\N	\N
21	6	1	3	\N	17	KELUAR	1.00	2026-11-29 14:35:25.339954+00	Penjualan SO-20261129-0017	\N	\N
22	6	1	3	\N	18	KELUAR	1.00	2026-11-29 14:35:25.393007+00	Penjualan SO-20261129-0018	\N	\N
23	6	1	3	\N	19	KELUAR	1.00	2026-11-29 14:35:25.447216+00	Penjualan SO-20261129-0019	\N	\N
24	6	1	3	\N	20	KELUAR	1.00	2026-11-29 14:35:25.502811+00	Penjualan SO-20261129-0020	\N	\N
25	6	1	3	\N	21	KELUAR	1.00	2026-11-29 14:35:25.556775+00	Penjualan SO-20261129-0021	\N	\N
26	6	1	3	\N	22	KELUAR	1.00	2026-11-29 14:35:25.623+00	Penjualan SO-20261129-0022	\N	\N
27	10	1	5	7	\N	MASUK	4.00	2026-11-29 14:36:42.210786+00	Penerimaan GR-20261129-0006	6	\N
28	10	1	5	7	\N	MASUK	6.00	2026-11-29 14:36:42.264106+00	Penerimaan GR-20261129-0007	7	\N
29	11	1	5	8	\N	MASUK	3.00	2026-11-29 14:36:42.869961+00	Penerimaan GR-20261129-0008	8	\N
30	12	1	5	9	\N	MASUK	10.00	2026-11-29 14:36:43.390094+00	Penerimaan GR-20261129-0009	9	\N
31	12	1	3	\N	24	KELUAR	8.00	2026-11-29 14:36:43.89799+00	Penjualan SO-20261129-0024	\N	\N
32	13	1	5	10	\N	MASUK	50.00	2026-11-29 14:36:45.668142+00	Penerimaan GR-20261129-0010	10	\N
33	13	1	3	\N	25	KELUAR	1.00	2026-11-29 14:36:45.748262+00	Penjualan SO-20261129-0025	\N	\N
34	13	1	3	\N	26	KELUAR	1.00	2026-11-29 14:36:45.808727+00	Penjualan SO-20261129-0026	\N	\N
35	13	1	3	\N	27	KELUAR	1.00	2026-11-29 14:36:45.867424+00	Penjualan SO-20261129-0027	\N	\N
36	13	1	3	\N	28	KELUAR	1.00	2026-11-29 14:36:45.921702+00	Penjualan SO-20261129-0028	\N	\N
37	13	1	3	\N	29	KELUAR	1.00	2026-11-29 14:36:45.977436+00	Penjualan SO-20261129-0029	\N	\N
38	13	1	3	\N	30	KELUAR	1.00	2026-11-29 14:36:46.03919+00	Penjualan SO-20261129-0030	\N	\N
39	13	1	3	\N	31	KELUAR	1.00	2026-11-29 14:36:46.100056+00	Penjualan SO-20261129-0031	\N	\N
40	13	1	3	\N	32	KELUAR	1.00	2026-11-29 14:36:46.166206+00	Penjualan SO-20261129-0032	\N	\N
41	13	1	3	\N	33	KELUAR	1.00	2026-11-29 14:36:46.226843+00	Penjualan SO-20261129-0033	\N	\N
42	13	1	3	\N	34	KELUAR	1.00	2026-11-29 14:36:46.28915+00	Penjualan SO-20261129-0034	\N	\N
43	13	1	3	\N	35	KELUAR	1.00	2026-11-29 14:36:46.349372+00	Penjualan SO-20261129-0035	\N	\N
44	13	1	3	\N	36	KELUAR	1.00	2026-11-29 14:36:46.407594+00	Penjualan SO-20261129-0036	\N	\N
45	13	1	3	\N	37	KELUAR	1.00	2026-11-29 14:36:46.461303+00	Penjualan SO-20261129-0037	\N	\N
46	13	1	3	\N	38	KELUAR	1.00	2026-11-29 14:36:46.517569+00	Penjualan SO-20261129-0038	\N	\N
47	13	1	3	\N	39	KELUAR	1.00	2026-11-29 14:36:46.57209+00	Penjualan SO-20261129-0039	\N	\N
48	13	1	3	\N	40	KELUAR	1.00	2026-11-29 14:36:46.624283+00	Penjualan SO-20261129-0040	\N	\N
49	13	1	3	\N	41	KELUAR	1.00	2026-11-29 14:36:46.682443+00	Penjualan SO-20261129-0041	\N	\N
50	13	1	3	\N	42	KELUAR	1.00	2026-11-29 14:36:46.739443+00	Penjualan SO-20261129-0042	\N	\N
51	13	1	3	\N	43	KELUAR	1.00	2026-11-29 14:36:46.795443+00	Penjualan SO-20261129-0043	\N	\N
52	13	1	3	\N	44	KELUAR	1.00	2026-11-29 14:36:46.852189+00	Penjualan SO-20261129-0044	\N	\N
53	17	1	5	13	\N	MASUK	4.00	2026-11-29 14:38:07.328186+00	Penerimaan GR-20261129-0011	11	\N
54	17	1	5	13	\N	MASUK	6.00	2026-11-29 14:38:07.374192+00	Penerimaan GR-20261129-0012	12	\N
55	18	1	5	14	\N	MASUK	3.00	2026-11-29 14:38:07.905868+00	Penerimaan GR-20261129-0013	13	\N
56	19	1	5	15	\N	MASUK	10.00	2026-11-29 14:38:08.40915+00	Penerimaan GR-20261129-0014	14	\N
57	19	1	3	\N	46	KELUAR	8.00	2026-11-29 14:38:08.852549+00	Penjualan SO-20261129-0046	\N	\N
58	20	1	5	16	\N	MASUK	50.00	2026-11-29 14:38:10.682213+00	Penerimaan GR-20261129-0015	15	\N
59	20	1	3	\N	47	KELUAR	1.00	2026-11-29 14:38:10.749581+00	Penjualan SO-20261129-0047	\N	\N
60	20	1	3	\N	48	KELUAR	1.00	2026-11-29 14:38:10.810289+00	Penjualan SO-20261129-0048	\N	\N
61	20	1	3	\N	49	KELUAR	1.00	2026-11-29 14:38:10.873853+00	Penjualan SO-20261129-0049	\N	\N
62	20	1	3	\N	50	KELUAR	1.00	2026-11-29 14:38:10.931319+00	Penjualan SO-20261129-0050	\N	\N
63	20	1	3	\N	51	KELUAR	1.00	2026-11-29 14:38:10.988039+00	Penjualan SO-20261129-0051	\N	\N
64	20	1	3	\N	52	KELUAR	1.00	2026-11-29 14:38:11.04492+00	Penjualan SO-20261129-0052	\N	\N
65	20	1	3	\N	53	KELUAR	1.00	2026-11-29 14:38:11.103664+00	Penjualan SO-20261129-0053	\N	\N
66	20	1	3	\N	54	KELUAR	1.00	2026-11-29 14:38:11.155608+00	Penjualan SO-20261129-0054	\N	\N
67	20	1	3	\N	55	KELUAR	1.00	2026-11-29 14:38:11.207074+00	Penjualan SO-20261129-0055	\N	\N
68	20	1	3	\N	56	KELUAR	1.00	2026-11-29 14:38:11.260184+00	Penjualan SO-20261129-0056	\N	\N
69	20	1	3	\N	57	KELUAR	1.00	2026-11-29 14:38:11.323532+00	Penjualan SO-20261129-0057	\N	\N
70	20	1	3	\N	58	KELUAR	1.00	2026-11-29 14:38:11.384134+00	Penjualan SO-20261129-0058	\N	\N
71	20	1	3	\N	59	KELUAR	1.00	2026-11-29 14:38:11.446341+00	Penjualan SO-20261129-0059	\N	\N
72	20	1	3	\N	60	KELUAR	1.00	2026-11-29 14:38:11.506523+00	Penjualan SO-20261129-0060	\N	\N
73	20	1	3	\N	61	KELUAR	1.00	2026-11-29 14:38:11.564582+00	Penjualan SO-20261129-0061	\N	\N
74	20	1	3	\N	62	KELUAR	1.00	2026-11-29 14:38:11.636421+00	Penjualan SO-20261129-0062	\N	\N
75	20	1	3	\N	63	KELUAR	1.00	2026-11-29 14:38:11.697038+00	Penjualan SO-20261129-0063	\N	\N
76	20	1	3	\N	64	KELUAR	1.00	2026-11-29 14:38:11.750905+00	Penjualan SO-20261129-0064	\N	\N
77	20	1	3	\N	65	KELUAR	1.00	2026-11-29 14:38:11.809395+00	Penjualan SO-20261129-0065	\N	\N
78	20	1	3	\N	66	KELUAR	1.00	2026-11-29 14:38:11.863381+00	Penjualan SO-20261129-0066	\N	\N
79	27	1	5	19	\N	MASUK	4.00	2026-11-29 15:32:29.424099+00	Penerimaan GR-20261129-0016	16	\N
80	27	1	5	19	\N	MASUK	6.00	2026-11-29 15:32:29.496207+00	Penerimaan GR-20261129-0017	17	\N
81	28	1	5	20	\N	MASUK	3.00	2026-11-29 15:32:30.227182+00	Penerimaan GR-20261129-0018	18	\N
82	29	1	5	21	\N	MASUK	10.00	2026-11-29 15:32:30.965425+00	Penerimaan GR-20261129-0019	19	\N
83	29	1	3	\N	67	KELUAR	8.00	2026-11-29 15:32:31.568965+00	Penjualan SO-20261129-0067	\N	\N
84	30	1	5	22	\N	MASUK	50.00	2026-11-29 15:32:33.734954+00	Penerimaan GR-20261129-0020	20	\N
85	30	1	3	\N	69	KELUAR	1.00	2026-11-29 15:32:33.823301+00	Penjualan SO-20261129-0069	\N	\N
86	30	1	3	\N	70	KELUAR	1.00	2026-11-29 15:32:33.898834+00	Penjualan SO-20261129-0070	\N	\N
87	30	1	3	\N	71	KELUAR	1.00	2026-11-29 15:32:33.975227+00	Penjualan SO-20261129-0071	\N	\N
88	30	1	3	\N	72	KELUAR	1.00	2026-11-29 15:32:34.042002+00	Penjualan SO-20261129-0072	\N	\N
89	30	1	3	\N	73	KELUAR	1.00	2026-11-29 15:32:34.111684+00	Penjualan SO-20261129-0073	\N	\N
90	30	1	3	\N	74	KELUAR	1.00	2026-11-29 15:32:34.181747+00	Penjualan SO-20261129-0074	\N	\N
91	30	1	3	\N	75	KELUAR	1.00	2026-11-29 15:32:34.253696+00	Penjualan SO-20261129-0075	\N	\N
92	30	1	3	\N	76	KELUAR	1.00	2026-11-29 15:32:34.319108+00	Penjualan SO-20261129-0076	\N	\N
93	30	1	3	\N	77	KELUAR	1.00	2026-11-29 15:32:34.388909+00	Penjualan SO-20261129-0077	\N	\N
94	30	1	3	\N	78	KELUAR	1.00	2026-11-29 15:32:34.462087+00	Penjualan SO-20261129-0078	\N	\N
95	30	1	3	\N	79	KELUAR	1.00	2026-11-29 15:32:34.535175+00	Penjualan SO-20261129-0079	\N	\N
96	30	1	3	\N	80	KELUAR	1.00	2026-11-29 15:32:34.59717+00	Penjualan SO-20261129-0080	\N	\N
97	30	1	3	\N	81	KELUAR	1.00	2026-11-29 15:32:34.658615+00	Penjualan SO-20261129-0081	\N	\N
98	30	1	3	\N	82	KELUAR	1.00	2026-11-29 15:32:34.719289+00	Penjualan SO-20261129-0082	\N	\N
99	30	1	3	\N	83	KELUAR	1.00	2026-11-29 15:32:34.784947+00	Penjualan SO-20261129-0083	\N	\N
100	30	1	3	\N	84	KELUAR	1.00	2026-11-29 15:32:34.844406+00	Penjualan SO-20261129-0084	\N	\N
101	30	1	3	\N	85	KELUAR	1.00	2026-11-29 15:32:34.907877+00	Penjualan SO-20261129-0085	\N	\N
102	30	1	3	\N	86	KELUAR	1.00	2026-11-29 15:32:34.97127+00	Penjualan SO-20261129-0086	\N	\N
103	30	1	3	\N	87	KELUAR	1.00	2026-11-29 15:32:35.028478+00	Penjualan SO-20261129-0087	\N	\N
104	30	1	3	\N	88	KELUAR	1.00	2026-11-29 15:32:35.089595+00	Penjualan SO-20261129-0088	\N	\N
\.


--
-- Data for Name: peringatan_sensor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.peringatan_sensor (id_peringatan, id_sensor, waktu_peringatan, nilai, nilai_minimum, nilai_maksimum, jenis_peringatan, pesan, status, ditangani_oleh, ditangani_pada, catatan, sumber_data) FROM stdin;
1	5	2026-11-29 14:35:27.410165+00	8.7000	\N	5.0000	DI_ATAS_MAKSIMUM	WEIGHT-1E9580B3 membaca 8.7 kg; melewati maksimum 5.0000	BARU	\N	\N	\N	IOT
2	11	2026-11-29 14:36:48.853019+00	8.7000	\N	5.0000	DI_ATAS_MAKSIMUM	WEIGHT-A7EE2270 membaca 8.7 kg; melewati maksimum 5.0000	BARU	\N	\N	\N	IOT
3	17	2026-11-29 14:36:53.433186+00	35.0000	\N	30.0000	DI_ATAS_MAKSIMUM	CHECK-0C15AF80319F membaca 35 °C; melewati maksimum 30.0000	BARU	\N	\N	\N	SIMULASI
4	17	2026-11-29 14:36:53.444902+00	36.0000	\N	30.0000	DI_ATAS_MAKSIMUM	CHECK-0C15AF80319F membaca 36 °C; melewati maksimum 30.0000	BARU	\N	\N	\N	IOT
5	18	2026-11-29 14:38:13.571103+00	8.7000	\N	5.0000	DI_ATAS_MAKSIMUM	WEIGHT-E54CA9B9 membaca 8.7 kg; melewati maksimum 5.0000	BARU	\N	\N	\N	IOT
6	24	2026-11-29 14:38:18.211891+00	35.0000	\N	30.0000	DI_ATAS_MAKSIMUM	CHECK-4C6B0F753227 membaca 35 °C; melewati maksimum 30.0000	BARU	\N	\N	\N	SIMULASI
7	24	2026-11-29 14:38:18.225157+00	36.0000	\N	30.0000	DI_ATAS_MAKSIMUM	CHECK-4C6B0F753227 membaca 36 °C; melewati maksimum 30.0000	BARU	\N	\N	\N	IOT
8	25	2026-11-29 15:32:37.19545+00	8.7000	\N	5.0000	DI_ATAS_MAKSIMUM	WEIGHT-3ABB7C64 membaca 8.7 kg; melewati maksimum 5.0000	BARU	\N	\N	\N	IOT
\.


--
-- Data for Name: permission; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.permission (id_permission, kode, nama, grup) FROM stdin;
1	sales.create	Buat penjualan	Transaksi
2	sales.update	Ubah penjualan draft	Transaksi
3	sales.complete	Selesaikan penjualan dan keluarkan stok	Transaksi
4	sales.cancel	Batalkan penjualan	Transaksi
5	reports.read	Lihat dan ekspor laporan	Laporan
6	iot.devices.deleted.read	Lihat perangkat IoT dihapus	IoT - Perangkat
7	iot.devices.deleted.restore	Pulihkan perangkat IoT	IoT - Perangkat
8	iot.devices.deleted.delete	Hapus permanen perangkat IoT	IoT - Perangkat
9	iot.sensors.deleted.read	Lihat sensor dihapus	IoT - Sensor
10	iot.sensors.deleted.restore	Pulihkan sensor	IoT - Sensor
11	iot.sensors.deleted.delete	Hapus permanen sensor	IoT - Sensor
12	iot.thresholds.deleted.read	Lihat ambang sensor dihapus	IoT - Ambang Sensor
13	iot.thresholds.deleted.restore	Pulihkan ambang sensor	IoT - Ambang Sensor
14	iot.thresholds.deleted.delete	Hapus permanen ambang sensor	IoT - Ambang Sensor
15	analytics.models.deleted.read	Lihat model prediksi dihapus	Analitik - Model
16	analytics.models.deleted.restore	Pulihkan model prediksi	Analitik - Model
17	analytics.models.deleted.delete	Hapus permanen model prediksi	Analitik - Model
18	dashboard.read	Lihat dashboard	Dashboard
19	users.read	Lihat pengguna	Administrasi
20	users.update	Ubah pengguna	Administrasi
21	users.reset_password	Reset password pengguna	Administrasi
22	roles.read	Lihat role dan hak akses	Administrasi
23	roles.update	Ubah hak akses	Administrasi
24	logs.read	Lihat log aktivitas	Administrasi
25	database.manage	Kelola backup dan pemulihan	Administrasi
26	settings.update	Ubah pengaturan aplikasi	Administrasi
27	master.read	Lihat master data	Master Data
28	master.update	Kelola master data	Master Data
29	inventory.read	Lihat persediaan	Persediaan
30	inventory.update	Kelola persediaan	Persediaan
31	inventory.adjust	Buat penyesuaian stok	Persediaan
32	purchases.read	Lihat pembelian	Transaksi
33	purchases.create	Buat pembelian	Transaksi
34	purchases.update	Kelola pembelian	Transaksi
35	purchases.submit	Kirim pesanan pembelian	Transaksi
36	purchases.cancel	Batalkan pembelian	Transaksi
37	receipts.read	Lihat penerimaan barang	Transaksi
38	receipts.create	Catat penerimaan barang	Transaksi
39	sales.read	Lihat penjualan	Transaksi
40	iot.read	Lihat IoT monitoring	IoT
41	iot.update	Kelola perangkat dan sensor	IoT
42	analytics.read	Lihat predictive analytics	Analytics
43	analytics.update	Jalankan predictive analytics	Analytics
44	products.deleted.read	Lihat produk dihapus	Produk
45	products.deleted.restore	Pulihkan produk	Produk
46	products.deleted.delete	Hapus permanen produk	Produk
47	categories.deleted.read	Lihat kategori dihapus	Kategori Produk
48	categories.deleted.restore	Pulihkan kategori	Kategori Produk
49	categories.deleted.delete	Hapus permanen kategori	Kategori Produk
50	units.deleted.read	Lihat satuan dihapus	Satuan
51	units.deleted.restore	Pulihkan satuan	Satuan
52	units.deleted.delete	Hapus permanen satuan	Satuan
53	suppliers.deleted.read	Lihat supplier dihapus	Supplier
54	suppliers.deleted.restore	Pulihkan supplier	Supplier
55	suppliers.deleted.delete	Hapus permanen supplier	Supplier
56	warehouses.deleted.read	Lihat gudang dihapus	Gudang
57	warehouses.deleted.restore	Pulihkan gudang	Gudang
58	warehouses.deleted.delete	Hapus permanen gudang	Gudang
59	customers.deleted.read	Lihat pelanggan dihapus	Pelanggan
60	customers.deleted.restore	Pulihkan pelanggan	Pelanggan
61	customers.deleted.delete	Hapus permanen pelanggan	Pelanggan
62	users.deleted.read	Lihat pengguna dihapus	Pengguna
63	users.deleted.restore	Pulihkan pengguna	Pengguna
64	users.deleted.delete	Hapus permanen pengguna	Pengguna
\.


--
-- Data for Name: produk; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.produk (id_produk, id_kategori, id_satuan, kode_produk, nama_produk, jenis_produk, stok_minimum, is_aktif, deleted_at, deleted_by, toleransi_iot_persen, batas_kritis_iot_persen) FROM stdin;
1	1	1	PRD-BB-001	Tepung Premium	BAHAN_BAKU	50.00	t	\N	\N	\N	\N
2	1	1	PRD-BB-002	Gula Kristal	BAHAN_BAKU	30.00	t	\N	\N	\N	\N
3	1	1	T-PART-cb2ba94e	Acceptance partial T-PART-cb2ba94e	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
4	1	1	T-RECE-6fe14ece	Acceptance receipt-race T-RECE-6fe14ece	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
5	1	1	T-SALE-d35c2c17	Acceptance sale-race T-SALE-d35c2c17	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
6	1	1	T-END--1c3eae45	Acceptance end-to-end T-END--1c3eae45	BAHAN_BAKU	60.00	t	\N	\N	\N	\N
7	1	1	T-DELE-c0a02a30	Acceptance delete-used T-DELE-c0a02a30	BAHAN_BAKU	0.00	t	2026-11-29 14:35:26.948349+00	1	\N	\N
8	1	1	T-REST-e511a102	Acceptance restore-conflict T-REST-e511a102	BAHAN_BAKU	0.00	t	2026-11-29 14:35:27.021524+00	1	\N	\N
9	1	1	T-REST-e511a102	Replacement active product	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
10	1	1	T-PART-1c96806e	Acceptance partial T-PART-1c96806e	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
11	1	1	T-RECE-0d2910e2	Acceptance receipt-race T-RECE-0d2910e2	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
12	1	1	T-SALE-07af4801	Acceptance sale-race T-SALE-07af4801	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
13	1	1	T-END--34a0c97b	Acceptance end-to-end T-END--34a0c97b	BAHAN_BAKU	60.00	t	\N	\N	\N	\N
14	1	1	T-DELE-fa6bed46	Acceptance delete-used T-DELE-fa6bed46	BAHAN_BAKU	0.00	t	2026-11-29 14:36:48.376266+00	1	\N	\N
15	1	1	T-REST-5bdb82ce	Acceptance restore-conflict T-REST-5bdb82ce	BAHAN_BAKU	0.00	t	2026-11-29 14:36:48.45631+00	1	\N	\N
16	1	1	T-REST-5bdb82ce	Replacement active product	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
17	1	1	T-PART-3b1e231f	Acceptance partial T-PART-3b1e231f	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
18	1	1	T-RECE-ab29e971	Acceptance receipt-race T-RECE-ab29e971	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
19	1	1	T-SALE-f9d44ca2	Acceptance sale-race T-SALE-f9d44ca2	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
20	1	1	T-END--a4f79c2a	Acceptance end-to-end T-END--a4f79c2a	BAHAN_BAKU	60.00	t	\N	\N	\N	\N
21	1	1	T-DELE-7c857e43	Acceptance delete-used T-DELE-7c857e43	BAHAN_BAKU	0.00	t	2026-11-29 14:38:13.112342+00	1	\N	\N
22	1	1	T-REST-d0651fcf	Acceptance restore-conflict T-REST-d0651fcf	BAHAN_BAKU	0.00	t	2026-11-29 14:38:13.178705+00	1	\N	\N
23	1	1	T-REST-d0651fcf	Replacement active product	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
24	1	1	FILTER-6a7b5ea5Zebra	Zebra	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
25	1	1	FILTER-6a7b5ea5Apple	Apple	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
26	1	1	FILTER-6a7b5ea5Mango	Mango	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
27	1	1	T-PART-ea5a9d44	Acceptance partial T-PART-ea5a9d44	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
28	1	1	T-RECE-051ff4f0	Acceptance receipt-race T-RECE-051ff4f0	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
29	1	1	T-SALE-d77c0f84	Acceptance sale-race T-SALE-d77c0f84	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
30	1	1	T-END--ae147f21	Acceptance end-to-end T-END--ae147f21	BAHAN_BAKU	60.00	t	\N	\N	\N	\N
31	1	1	T-DELE-515570d0	Acceptance delete-used T-DELE-515570d0	BAHAN_BAKU	0.00	t	2026-11-29 15:32:36.6527+00	1	\N	\N
32	1	1	T-REST-06b8459f	Acceptance restore-conflict T-REST-06b8459f	BAHAN_BAKU	0.00	t	2026-11-29 15:32:36.750152+00	1	\N	\N
33	1	1	T-REST-06b8459f	Replacement active product	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
\.


--
-- Data for Name: proses_prediksi; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.proses_prediksi (id_proses_prediksi, id_model, id_pengguna, tanggal_proses, data_mulai, data_sampai, horizon_hari, id_produk, metrik_evaluasi, status, pesan, jumlah_data, jumlah_training, jumlah_testing, training_start, training_end, testing_start, testing_end, evaluation_method, wape, data_quality, historical_points, active_sales_days, coverage_days, possible_outlier_count, model_snapshot, preprocessing_rule) FROM stdin;
1	1	6	2026-11-29 14:35:25.818986+00	2026-11-09	2026-11-28	7	6	{"6": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "folds": [{"testing_end": "2026-11-28", "testing_size": 4, "training_end": "2026-11-24", "testing_start": "2026-11-25", "training_size": 16, "training_start": "2026-11-09"}], "baseline": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "method": "SEVEN_DAY_MEAN", "model_beats_baseline": false, "mae_improvement_percent": null}, "fold_count": 1, "jumlah_data": 20, "testing_end": "2026-11-28", "data_quality": "MINIMAL", "training_end": "2026-11-24", "coverage_days": 20, "preprocessing": {"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}, "testing_start": "2026-11-25", "explanation_en": "Demand Linear V1 was evaluated on chronological testing data using chronological holdout and produced 0.00% WAPE.", "explanation_id": "Demand Linear V1 dievaluasi pada data testing kronologis dengan chronological holdout dan menghasilkan WAPE 0.00%.", "jumlah_testing": 4, "training_start": "2026-11-09", "jumlah_training": 16, "active_sales_days": 20, "evaluation_method": "CHRONOLOGICAL_HOLDOUT", "historical_points": 20, "possible_outlier_count": 0}}	SELESAI	\N	20	16	4	2026-11-09	2026-11-24	2026-11-25	2026-11-28	CHRONOLOGICAL_HOLDOUT	0.0000	MINIMAL	20	20	20	0	{"id_model": 1, "algoritma": "LINEAR_REGRESSION", "nama_model": "Demand Linear V1", "parameter_model": {}}	{"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}
2	2	6	2026-11-29 14:35:25.888211+00	2026-11-09	2026-11-28	7	6	{"6": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "folds": [{"testing_end": "2026-11-28", "testing_size": 4, "training_end": "2026-11-24", "testing_start": "2026-11-25", "training_size": 16, "training_start": "2026-11-09"}], "baseline": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "method": "SEVEN_DAY_MEAN", "model_beats_baseline": false, "mae_improvement_percent": null}, "fold_count": 1, "jumlah_data": 20, "testing_end": "2026-11-28", "data_quality": "MINIMAL", "training_end": "2026-11-24", "coverage_days": 20, "preprocessing": {"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}, "testing_start": "2026-11-25", "explanation_en": "Demand Forest V1 was evaluated on chronological testing data using chronological holdout and produced 0.00% WAPE.", "explanation_id": "Demand Forest V1 dievaluasi pada data testing kronologis dengan chronological holdout dan menghasilkan WAPE 0.00%.", "jumlah_testing": 4, "training_start": "2026-11-09", "jumlah_training": 16, "active_sales_days": 20, "evaluation_method": "CHRONOLOGICAL_HOLDOUT", "historical_points": 20, "possible_outlier_count": 0}}	SELESAI	\N	20	16	4	2026-11-09	2026-11-24	2026-11-25	2026-11-28	CHRONOLOGICAL_HOLDOUT	0.0000	MINIMAL	20	20	20	0	{"id_model": 2, "algoritma": "RANDOM_FOREST", "nama_model": "Demand Forest V1", "parameter_model": {"max_depth": 10, "n_estimators": 100}}	{"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}
3	3	6	2026-11-29 14:35:26.245073+00	2026-11-09	2026-11-28	7	6	{"6": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "folds": [{"testing_end": "2026-11-28", "testing_size": 4, "training_end": "2026-11-24", "testing_start": "2026-11-25", "training_size": 16, "training_start": "2026-11-09"}], "baseline": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "method": "SEVEN_DAY_MEAN", "model_beats_baseline": false, "mae_improvement_percent": null}, "fold_count": 1, "jumlah_data": 20, "testing_end": "2026-11-28", "data_quality": "MINIMAL", "training_end": "2026-11-24", "coverage_days": 20, "preprocessing": {"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}, "testing_start": "2026-11-25", "explanation_en": "Demand ARIMA V1 was evaluated on chronological testing data using chronological holdout and produced 0.00% WAPE.", "explanation_id": "Demand ARIMA V1 dievaluasi pada data testing kronologis dengan chronological holdout dan menghasilkan WAPE 0.00%.", "jumlah_testing": 4, "training_start": "2026-11-09", "jumlah_training": 16, "active_sales_days": 20, "evaluation_method": "CHRONOLOGICAL_HOLDOUT", "historical_points": 20, "possible_outlier_count": 0}}	SELESAI	\N	20	16	4	2026-11-09	2026-11-24	2026-11-25	2026-11-28	CHRONOLOGICAL_HOLDOUT	0.0000	MINIMAL	20	20	20	0	{"id_model": 3, "algoritma": "ARIMA", "nama_model": "Demand ARIMA V1", "parameter_model": {"order": [1, 1, 1]}}	{"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}
4	1	6	2026-11-29 14:36:47.044312+00	2026-11-09	2026-11-28	7	13	{"13": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "folds": [{"testing_end": "2026-11-28", "testing_size": 4, "training_end": "2026-11-24", "testing_start": "2026-11-25", "training_size": 16, "training_start": "2026-11-09"}], "baseline": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "method": "SEVEN_DAY_MEAN", "model_beats_baseline": false, "mae_improvement_percent": null}, "fold_count": 1, "jumlah_data": 20, "testing_end": "2026-11-28", "data_quality": "MINIMAL", "training_end": "2026-11-24", "coverage_days": 20, "preprocessing": {"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}, "testing_start": "2026-11-25", "explanation_en": "Demand Linear V1 was evaluated on chronological testing data using chronological holdout and produced 0.00% WAPE.", "explanation_id": "Demand Linear V1 dievaluasi pada data testing kronologis dengan chronological holdout dan menghasilkan WAPE 0.00%.", "jumlah_testing": 4, "training_start": "2026-11-09", "jumlah_training": 16, "active_sales_days": 20, "evaluation_method": "CHRONOLOGICAL_HOLDOUT", "historical_points": 20, "possible_outlier_count": 0}}	SELESAI	\N	20	16	4	2026-11-09	2026-11-24	2026-11-25	2026-11-28	CHRONOLOGICAL_HOLDOUT	0.0000	MINIMAL	20	20	20	0	{"id_model": 1, "algoritma": "LINEAR_REGRESSION", "nama_model": "Demand Linear V1", "parameter_model": {}}	{"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}
5	2	6	2026-11-29 14:36:47.116012+00	2026-11-09	2026-11-28	7	13	{"13": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "folds": [{"testing_end": "2026-11-28", "testing_size": 4, "training_end": "2026-11-24", "testing_start": "2026-11-25", "training_size": 16, "training_start": "2026-11-09"}], "baseline": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "method": "SEVEN_DAY_MEAN", "model_beats_baseline": false, "mae_improvement_percent": null}, "fold_count": 1, "jumlah_data": 20, "testing_end": "2026-11-28", "data_quality": "MINIMAL", "training_end": "2026-11-24", "coverage_days": 20, "preprocessing": {"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}, "testing_start": "2026-11-25", "explanation_en": "Demand Forest V1 was evaluated on chronological testing data using chronological holdout and produced 0.00% WAPE.", "explanation_id": "Demand Forest V1 dievaluasi pada data testing kronologis dengan chronological holdout dan menghasilkan WAPE 0.00%.", "jumlah_testing": 4, "training_start": "2026-11-09", "jumlah_training": 16, "active_sales_days": 20, "evaluation_method": "CHRONOLOGICAL_HOLDOUT", "historical_points": 20, "possible_outlier_count": 0}}	SELESAI	\N	20	16	4	2026-11-09	2026-11-24	2026-11-25	2026-11-28	CHRONOLOGICAL_HOLDOUT	0.0000	MINIMAL	20	20	20	0	{"id_model": 2, "algoritma": "RANDOM_FOREST", "nama_model": "Demand Forest V1", "parameter_model": {"max_depth": 10, "n_estimators": 100}}	{"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}
6	3	6	2026-11-29 14:36:47.557773+00	2026-11-09	2026-11-28	7	13	{"13": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "folds": [{"testing_end": "2026-11-28", "testing_size": 4, "training_end": "2026-11-24", "testing_start": "2026-11-25", "training_size": 16, "training_start": "2026-11-09"}], "baseline": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "method": "SEVEN_DAY_MEAN", "model_beats_baseline": false, "mae_improvement_percent": null}, "fold_count": 1, "jumlah_data": 20, "testing_end": "2026-11-28", "data_quality": "MINIMAL", "training_end": "2026-11-24", "coverage_days": 20, "preprocessing": {"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}, "testing_start": "2026-11-25", "explanation_en": "Demand ARIMA V1 was evaluated on chronological testing data using chronological holdout and produced 0.00% WAPE.", "explanation_id": "Demand ARIMA V1 dievaluasi pada data testing kronologis dengan chronological holdout dan menghasilkan WAPE 0.00%.", "jumlah_testing": 4, "training_start": "2026-11-09", "jumlah_training": 16, "active_sales_days": 20, "evaluation_method": "CHRONOLOGICAL_HOLDOUT", "historical_points": 20, "possible_outlier_count": 0}}	SELESAI	\N	20	16	4	2026-11-09	2026-11-24	2026-11-25	2026-11-28	CHRONOLOGICAL_HOLDOUT	0.0000	MINIMAL	20	20	20	0	{"id_model": 3, "algoritma": "ARIMA", "nama_model": "Demand ARIMA V1", "parameter_model": {"order": [1, 1, 1]}}	{"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}
7	1	6	2026-11-29 14:38:12.055205+00	2026-11-09	2026-11-28	7	20	{"20": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "folds": [{"testing_end": "2026-11-28", "testing_size": 4, "training_end": "2026-11-24", "testing_start": "2026-11-25", "training_size": 16, "training_start": "2026-11-09"}], "baseline": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "method": "SEVEN_DAY_MEAN", "model_beats_baseline": false, "mae_improvement_percent": null}, "fold_count": 1, "jumlah_data": 20, "testing_end": "2026-11-28", "data_quality": "MINIMAL", "training_end": "2026-11-24", "coverage_days": 20, "preprocessing": {"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}, "testing_start": "2026-11-25", "explanation_en": "Demand Linear V1 was evaluated on chronological testing data using chronological holdout and produced 0.00% WAPE.", "explanation_id": "Demand Linear V1 dievaluasi pada data testing kronologis dengan chronological holdout dan menghasilkan WAPE 0.00%.", "jumlah_testing": 4, "training_start": "2026-11-09", "jumlah_training": 16, "active_sales_days": 20, "evaluation_method": "CHRONOLOGICAL_HOLDOUT", "historical_points": 20, "possible_outlier_count": 0}}	SELESAI	\N	20	16	4	2026-11-09	2026-11-24	2026-11-25	2026-11-28	CHRONOLOGICAL_HOLDOUT	0.0000	MINIMAL	20	20	20	0	{"id_model": 1, "algoritma": "LINEAR_REGRESSION", "nama_model": "Demand Linear V1", "parameter_model": {}}	{"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}
9	3	6	2026-11-29 14:38:12.483497+00	2026-11-09	2026-11-28	7	20	{"20": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "folds": [{"testing_end": "2026-11-28", "testing_size": 4, "training_end": "2026-11-24", "testing_start": "2026-11-25", "training_size": 16, "training_start": "2026-11-09"}], "baseline": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "method": "SEVEN_DAY_MEAN", "model_beats_baseline": false, "mae_improvement_percent": null}, "fold_count": 1, "jumlah_data": 20, "testing_end": "2026-11-28", "data_quality": "MINIMAL", "training_end": "2026-11-24", "coverage_days": 20, "preprocessing": {"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}, "testing_start": "2026-11-25", "explanation_en": "Demand ARIMA V1 was evaluated on chronological testing data using chronological holdout and produced 0.00% WAPE.", "explanation_id": "Demand ARIMA V1 dievaluasi pada data testing kronologis dengan chronological holdout dan menghasilkan WAPE 0.00%.", "jumlah_testing": 4, "training_start": "2026-11-09", "jumlah_training": 16, "active_sales_days": 20, "evaluation_method": "CHRONOLOGICAL_HOLDOUT", "historical_points": 20, "possible_outlier_count": 0}}	SELESAI	\N	20	16	4	2026-11-09	2026-11-24	2026-11-25	2026-11-28	CHRONOLOGICAL_HOLDOUT	0.0000	MINIMAL	20	20	20	0	{"id_model": 3, "algoritma": "ARIMA", "nama_model": "Demand ARIMA V1", "parameter_model": {"order": [1, 1, 1]}}	{"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}
8	2	6	2026-11-29 14:38:12.120095+00	2026-11-09	2026-11-28	7	20	{"20": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "folds": [{"testing_end": "2026-11-28", "testing_size": 4, "training_end": "2026-11-24", "testing_start": "2026-11-25", "training_size": 16, "training_start": "2026-11-09"}], "baseline": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "method": "SEVEN_DAY_MEAN", "model_beats_baseline": false, "mae_improvement_percent": null}, "fold_count": 1, "jumlah_data": 20, "testing_end": "2026-11-28", "data_quality": "MINIMAL", "training_end": "2026-11-24", "coverage_days": 20, "preprocessing": {"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}, "testing_start": "2026-11-25", "explanation_en": "Demand Forest V1 was evaluated on chronological testing data using chronological holdout and produced 0.00% WAPE.", "explanation_id": "Demand Forest V1 dievaluasi pada data testing kronologis dengan chronological holdout dan menghasilkan WAPE 0.00%.", "jumlah_testing": 4, "training_start": "2026-11-09", "jumlah_training": 16, "active_sales_days": 20, "evaluation_method": "CHRONOLOGICAL_HOLDOUT", "historical_points": 20, "possible_outlier_count": 0}}	SELESAI	\N	20	16	4	2026-11-09	2026-11-24	2026-11-25	2026-11-28	CHRONOLOGICAL_HOLDOUT	0.0000	MINIMAL	20	20	20	0	{"id_model": 2, "algoritma": "RANDOM_FOREST", "nama_model": "Demand Forest V1", "parameter_model": {"max_depth": 10, "n_estimators": 100}}	{"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}
10	1	6	2026-11-29 15:32:35.303123+00	2026-11-09	2026-11-28	7	30	{"30": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "folds": [{"testing_end": "2026-11-28", "testing_size": 4, "training_end": "2026-11-24", "testing_start": "2026-11-25", "training_size": 16, "training_start": "2026-11-09"}], "baseline": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "method": "SEVEN_DAY_MEAN", "model_beats_baseline": false, "mae_improvement_percent": null}, "fold_count": 1, "jumlah_data": 20, "testing_end": "2026-11-28", "data_quality": "MINIMAL", "training_end": "2026-11-24", "coverage_days": 20, "preprocessing": {"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}, "testing_start": "2026-11-25", "explanation_en": "Demand Linear V1 was evaluated on chronological testing data using chronological holdout and produced 0.00% WAPE.", "explanation_id": "Demand Linear V1 dievaluasi pada data testing kronologis dengan chronological holdout dan menghasilkan WAPE 0.00%.", "jumlah_testing": 4, "training_start": "2026-11-09", "jumlah_training": 16, "active_sales_days": 20, "evaluation_method": "CHRONOLOGICAL_HOLDOUT", "historical_points": 20, "possible_outlier_count": 0}}	SELESAI	\N	20	16	4	2026-11-09	2026-11-24	2026-11-25	2026-11-28	CHRONOLOGICAL_HOLDOUT	0.0000	MINIMAL	20	20	20	0	{"id_model": 1, "algoritma": "LINEAR_REGRESSION", "nama_model": "Demand Linear V1", "parameter_model": {}}	{"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}
11	2	6	2026-11-29 15:32:35.398585+00	2026-11-09	2026-11-28	7	30	{"30": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "folds": [{"testing_end": "2026-11-28", "testing_size": 4, "training_end": "2026-11-24", "testing_start": "2026-11-25", "training_size": 16, "training_start": "2026-11-09"}], "baseline": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "method": "SEVEN_DAY_MEAN", "model_beats_baseline": false, "mae_improvement_percent": null}, "fold_count": 1, "jumlah_data": 20, "testing_end": "2026-11-28", "data_quality": "MINIMAL", "training_end": "2026-11-24", "coverage_days": 20, "preprocessing": {"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}, "testing_start": "2026-11-25", "explanation_en": "Demand Forest V1 was evaluated on chronological testing data using chronological holdout and produced 0.00% WAPE.", "explanation_id": "Demand Forest V1 dievaluasi pada data testing kronologis dengan chronological holdout dan menghasilkan WAPE 0.00%.", "jumlah_testing": 4, "training_start": "2026-11-09", "jumlah_training": 16, "active_sales_days": 20, "evaluation_method": "CHRONOLOGICAL_HOLDOUT", "historical_points": 20, "possible_outlier_count": 0}}	SELESAI	\N	20	16	4	2026-11-09	2026-11-24	2026-11-25	2026-11-28	CHRONOLOGICAL_HOLDOUT	0.0000	MINIMAL	20	20	20	0	{"id_model": 2, "algoritma": "RANDOM_FOREST", "nama_model": "Demand Forest V1", "parameter_model": {"max_depth": 10, "n_estimators": 100}}	{"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}
12	3	6	2026-11-29 15:32:35.837151+00	2026-11-09	2026-11-28	7	30	{"30": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "folds": [{"testing_end": "2026-11-28", "testing_size": 4, "training_end": "2026-11-24", "testing_start": "2026-11-25", "training_size": 16, "training_start": "2026-11-09"}], "baseline": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "method": "SEVEN_DAY_MEAN", "model_beats_baseline": false, "mae_improvement_percent": null}, "fold_count": 1, "jumlah_data": 20, "testing_end": "2026-11-28", "data_quality": "MINIMAL", "training_end": "2026-11-24", "coverage_days": 20, "preprocessing": {"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}, "testing_start": "2026-11-25", "explanation_en": "Demand ARIMA V1 was evaluated on chronological testing data using chronological holdout and produced 0.00% WAPE.", "explanation_id": "Demand ARIMA V1 dievaluasi pada data testing kronologis dengan chronological holdout dan menghasilkan WAPE 0.00%.", "jumlah_testing": 4, "training_start": "2026-11-09", "jumlah_training": 16, "active_sales_days": 20, "evaluation_method": "CHRONOLOGICAL_HOLDOUT", "historical_points": 20, "possible_outlier_count": 0}}	SELESAI	\N	20	16	4	2026-11-09	2026-11-24	2026-11-25	2026-11-28	CHRONOLOGICAL_HOLDOUT	0.0000	MINIMAL	20	20	20	0	{"id_model": 3, "algoritma": "ARIMA", "nama_model": "Demand ARIMA V1", "parameter_model": {"order": [1, 1, 1]}}	{"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}
\.


--
-- Data for Name: rekomendasi_restok; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rekomendasi_restok (id_rekomendasi, id_hasil_prediksi, id_supplier_produk, jumlah_disarankan, status, alasan, tanggal_rekomendasi) FROM stdin;
2	14	6	37.00	BARU	Forecast 7 hari 7.000 + stok minimum 60.000 - stok tersedia 30.000	2026-11-29 14:35:25.888211+00
3	21	6	37.00	BARU	Forecast 7 hari 7.000 + stok minimum 60.000 - stok tersedia 30.000	2026-11-29 14:35:26.245073+00
1	7	6	37.00	DIPROSES	Forecast 7 hari 7.000 + stok minimum 60.000 - stok tersedia 30.000	2026-11-29 14:35:25.818986+00
5	35	12	37.00	BARU	Forecast 7 hari 7.000 + stok minimum 60.000 - stok tersedia 30.000	2026-11-29 14:36:47.116012+00
6	42	12	37.00	BARU	Forecast 7 hari 7.000 + stok minimum 60.000 - stok tersedia 30.000	2026-11-29 14:36:47.557773+00
4	28	12	37.00	DIPROSES	Forecast 7 hari 7.000 + stok minimum 60.000 - stok tersedia 30.000	2026-11-29 14:36:47.044312+00
8	56	18	37.00	BARU	Forecast 7 hari 7.000 + stok minimum 60.000 - stok tersedia 30.000	2026-11-29 14:38:12.120095+00
9	63	18	37.00	BARU	Forecast 7 hari 7.000 + stok minimum 60.000 - stok tersedia 30.000	2026-11-29 14:38:12.483497+00
7	49	18	37.00	DIPROSES	Forecast 7 hari 7.000 + stok minimum 60.000 - stok tersedia 30.000	2026-11-29 14:38:12.055205+00
11	77	24	37.00	BARU	Forecast 7 hari 7.000 + stok minimum 60.000 - stok tersedia 30.000	2026-11-29 15:32:35.398585+00
12	84	24	37.00	BARU	Forecast 7 hari 7.000 + stok minimum 60.000 - stok tersedia 30.000	2026-11-29 15:32:35.837151+00
10	70	24	37.00	DIPROSES	Forecast 7 hari 7.000 + stok minimum 60.000 - stok tersedia 30.000	2026-11-29 15:32:35.303123+00
\.


--
-- Data for Name: riwayat_backup_database; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.riwayat_backup_database (id_backup, id_pengguna, nama_file, format, ukuran_byte, status, jenis, pesan, dibuat_pada) FROM stdin;
1	1	backup-failed-20261129-143527.postgresql.sql	postgresql	\N	GAGAL	MANUAL	Backup PostgreSQL gagal: simulated pg_dump failure	2026-11-29 14:35:27.968515+00
2	1	restore-20261129-143528-772622.postgresql.sql	postgresql	143430	BERHASIL	RESTORE	Backup pengaman before-restore-20261129-143528-809654.postgresql.sql	2026-11-29 14:35:30.561302+00
3	1	backup-failed-20261129-143649.postgresql.sql	postgresql	\N	GAGAL	MANUAL	Backup PostgreSQL gagal: simulated pg_dump failure	2026-11-29 14:36:49.529273+00
4	1	restore-20261129-143650-384985.postgresql.sql	postgresql	171763	BERHASIL	RESTORE	Backup pengaman before-restore-20261129-143650-423087.postgresql.sql	2026-11-29 14:36:52.468697+00
5	1	backup-failed-20261129-143814.postgresql.sql	postgresql	\N	GAGAL	MANUAL	Backup PostgreSQL gagal: simulated pg_dump failure	2026-11-29 14:38:14.150018+00
6	1	restore-20261129-143814-897959.postgresql.sql	postgresql	201417	BERHASIL	RESTORE	Backup pengaman before-restore-20261129-143814-938957.postgresql.sql	2026-11-29 14:38:17.087515+00
7	1	backup-failed-20261129-153237.postgresql.sql	postgresql	\N	GAGAL	MANUAL	Backup PostgreSQL gagal: simulated pg_dump failure	2026-11-29 15:32:37.851308+00
8	1	backup-20261129-153238-056374.postgresql.sql	postgresql	232024	BERHASIL	MANUAL	34 tabel	2026-11-29 15:32:38.045735+00
\.


--
-- Data for Name: role; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.role (id_role, nama_role, deskripsi) FROM stdin;
1	SUPERADMIN	Akun utama sistem dengan akses penuh dan perlindungan permanen
2	ADMIN	Hak akses standar untuk Admin
3	OWNER	\N
4	PURCHASING	Hak akses standar untuk Purchasing
5	PETUGAS_GUDANG	Hak akses standar untuk Petugas Gudang
6	DATA_ANALYST	Hak akses standar untuk Data Analyst
\.


--
-- Data for Name: role_permission; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.role_permission (id_role, id_permission) FROM stdin;
1	1
1	2
1	3
1	4
1	5
1	6
1	7
1	8
1	9
1	10
1	11
1	12
1	13
1	14
1	15
1	16
1	17
1	51
3	3
1	21
1	19
1	59
1	44
1	25
1	28
4	28
5	28
1	34
4	34
1	52
3	4
1	60
1	45
1	35
4	35
1	26
1	27
3	27
4	27
5	27
6	27
1	22
1	53
3	5
6	5
1	29
3	29
4	29
5	29
6	29
1	61
1	46
1	36
4	36
1	54
1	40
3	40
5	40
1	23
3	1
1	62
1	47
1	37
3	37
4	37
5	37
1	55
1	41
5	41
1	30
1	63
1	48
1	38
5	38
1	56
1	42
3	42
4	42
6	42
1	31
5	31
1	64
1	49
1	39
3	39
1	57
1	43
6	43
1	32
3	32
4	32
5	32
1	18
3	18
4	18
5	18
6	18
1	50
3	2
1	20
1	58
1	33
4	33
1	24
2	8
2	51
2	3
2	21
2	19
2	16
2	59
2	44
2	25
2	28
2	34
2	9
2	52
2	4
2	17
2	60
2	45
2	35
2	26
2	27
2	22
2	10
2	53
2	5
2	29
2	61
2	46
2	36
2	11
2	54
2	40
2	23
2	1
2	62
2	47
2	37
2	12
2	55
2	41
2	30
2	63
2	48
2	38
2	13
2	56
2	42
2	31
2	64
2	49
2	39
2	14
2	57
2	43
2	32
2	7
2	18
2	50
2	2
2	20
2	15
2	58
2	6
2	33
2	24
\.


--
-- Data for Name: satuan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.satuan (id_satuan, nama_satuan, simbol, deleted_at, deleted_by) FROM stdin;
1	Kilogram	kg	\N	\N
2	Pcs	pcs	\N	\N
\.


--
-- Data for Name: sensor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.sensor (id_sensor, id_perangkat, id_jenis_sensor, id_produk, kode_sensor, nama_sensor, is_aktif, deleted_at, deleted_by, calibrated_at, calibration_factor, calibration_reference, calibration_operator) FROM stdin;
1	1	1	\N	SNS-001	Sensor Suhu Zona A	t	\N	\N	\N	\N	\N	\N
2	1	2	\N	SNS-002	Sensor Kelembapan Zona A	t	\N	\N	\N	\N	\N	\N
3	1	6	\N	SNS-003	Sensor Gas VOC Zona A	t	\N	\N	\N	\N	\N	\N
4	1	7	\N	SNS-004	Sensor Getaran Zona A	t	\N	\N	\N	\N	\N	\N
5	3	8	\N	WEIGHT-1E9580B3	WEIGHT-1E9580B3	t	\N	\N	\N	\N	\N	\N
6	3	9	\N	TEMP-1E9580B3	TEMP-1E9580B3	t	\N	\N	\N	\N	\N	\N
7	3	10	\N	HUM-1E9580B3	HUM-1E9580B3	t	\N	\N	\N	\N	\N	\N
8	4	1	\N	CHECK-C7630E8AE4E8	CHECK-C7630E8AE4E8	t	\N	\N	\N	\N	\N	\N
9	5	1	\N	CHECK-30011E71A479	CHECK-30011E71A479	t	\N	\N	\N	\N	\N	\N
10	6	1	\N	CHECK-CB0DC5665692	CHECK-CB0DC5665692	t	\N	\N	\N	\N	\N	\N
11	7	11	\N	WEIGHT-A7EE2270	WEIGHT-A7EE2270	t	\N	\N	\N	\N	\N	\N
12	7	12	\N	TEMP-A7EE2270	TEMP-A7EE2270	t	\N	\N	\N	\N	\N	\N
13	7	13	\N	HUM-A7EE2270	HUM-A7EE2270	t	\N	\N	\N	\N	\N	\N
14	8	1	\N	CHECK-823E8B4505C3	CHECK-823E8B4505C3	t	\N	\N	\N	\N	\N	\N
15	9	1	\N	CHECK-AD0925BB3D7C	CHECK-AD0925BB3D7C	t	\N	\N	\N	\N	\N	\N
16	10	1	\N	CHECK-1449F575C02A	CHECK-1449F575C02A	t	\N	\N	\N	\N	\N	\N
17	11	1	\N	CHECK-0C15AF80319F	CHECK-0C15AF80319F	t	\N	\N	\N	\N	\N	\N
18	12	14	\N	WEIGHT-E54CA9B9	WEIGHT-E54CA9B9	t	\N	\N	\N	\N	\N	\N
19	12	15	\N	TEMP-E54CA9B9	TEMP-E54CA9B9	t	\N	\N	\N	\N	\N	\N
20	12	16	\N	HUM-E54CA9B9	HUM-E54CA9B9	t	\N	\N	\N	\N	\N	\N
21	13	1	\N	CHECK-763DE4CFDAA1	CHECK-763DE4CFDAA1	t	\N	\N	\N	\N	\N	\N
22	14	1	\N	CHECK-20C8C154A261	CHECK-20C8C154A261	t	\N	\N	\N	\N	\N	\N
23	15	1	\N	CHECK-9F28E45C5E08	CHECK-9F28E45C5E08	t	\N	\N	\N	\N	\N	\N
24	16	1	\N	CHECK-4C6B0F753227	CHECK-4C6B0F753227	t	\N	\N	\N	\N	\N	\N
25	17	17	\N	WEIGHT-3ABB7C64	WEIGHT-3ABB7C64	t	\N	\N	\N	\N	\N	\N
26	17	18	\N	TEMP-3ABB7C64	TEMP-3ABB7C64	t	\N	\N	\N	\N	\N	\N
27	17	19	\N	HUM-3ABB7C64	HUM-3ABB7C64	t	\N	\N	\N	\N	\N	\N
\.


--
-- Data for Name: supplier; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.supplier (id_supplier, nama_supplier, telepon, email, alamat, deleted_at, deleted_by) FROM stdin;
1	CV Pangan Nusantara	021-555-0148	halo@pangan.test	Jakarta	\N	\N
\.


--
-- Data for Name: supplier_produk; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.supplier_produk (id_supplier_produk, id_supplier, id_produk, harga_beli, lead_time_hari, is_supplier_utama) FROM stdin;
1	1	1	12000.00	3	t
2	1	2	15000.00	3	t
3	1	3	1000.00	1	t
4	1	4	1000.00	1	t
5	1	5	1000.00	1	t
6	1	6	1000.00	1	t
7	1	7	1000.00	1	t
8	1	8	1000.00	1	t
9	1	10	1000.00	1	t
10	1	11	1000.00	1	t
11	1	12	1000.00	1	t
12	1	13	1000.00	1	t
13	1	14	1000.00	1	t
14	1	15	1000.00	1	t
15	1	17	1000.00	1	t
16	1	18	1000.00	1	t
17	1	19	1000.00	1	t
18	1	20	1000.00	1	t
19	1	21	1000.00	1	t
20	1	22	1000.00	1	t
21	1	27	1000.00	1	t
22	1	28	1000.00	1	t
23	1	29	1000.00	1	t
24	1	30	1000.00	1	t
25	1	31	1000.00	1	t
26	1	32	1000.00	1	t
\.


--
-- Name: adjustment_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.adjustment_number_seq', 1, false);


--
-- Name: ambang_sensor_id_ambang_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ambang_sensor_id_ambang_seq', 6, true);


--
-- Name: detail_pembelian_id_detail_pembelian_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.detail_pembelian_id_detail_pembelian_seq', 24, true);


--
-- Name: detail_penerimaan_barang_id_detail_penerimaan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.detail_penerimaan_barang_id_detail_penerimaan_seq', 20, true);


--
-- Name: detail_penjualan_id_detail_penjualan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.detail_penjualan_id_detail_penjualan_seq', 88, true);


--
-- Name: gudang_id_gudang_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.gudang_id_gudang_seq', 1, true);


--
-- Name: hasil_prediksi_id_hasil_prediksi_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.hasil_prediksi_id_hasil_prediksi_seq', 84, true);


--
-- Name: jenis_sensor_id_jenis_sensor_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.jenis_sensor_id_jenis_sensor_seq', 19, true);


--
-- Name: kategori_produk_id_kategori_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.kategori_produk_id_kategori_seq', 6, true);


--
-- Name: log_aktivitas_id_log_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.log_aktivitas_id_log_seq', 432, true);


--
-- Name: log_ingest_iot_id_log_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.log_ingest_iot_id_log_seq', 48, true);


--
-- Name: model_prediksi_id_model_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.model_prediksi_id_model_seq', 3, true);


--
-- Name: notifikasi_email_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.notifikasi_email_id_seq', 122, true);


--
-- Name: pelanggan_id_pelanggan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pelanggan_id_pelanggan_seq', 1, false);


--
-- Name: pembacaan_sensor_id_pembacaan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pembacaan_sensor_id_pembacaan_seq', 26, true);


--
-- Name: pembelian_id_pembelian_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pembelian_id_pembelian_seq', 24, true);


--
-- Name: penerimaan_barang_id_penerimaan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.penerimaan_barang_id_penerimaan_seq', 20, true);


--
-- Name: pengguna_id_pengguna_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pengguna_id_pengguna_seq', 6, true);


--
-- Name: penjualan_id_penjualan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.penjualan_id_penjualan_seq', 88, true);


--
-- Name: penyesuaian_stok_id_penyesuaian_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.penyesuaian_stok_id_penyesuaian_seq', 1, false);


--
-- Name: perangkat_iot_id_perangkat_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.perangkat_iot_id_perangkat_seq', 17, true);


--
-- Name: pergerakan_stok_id_pergerakan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pergerakan_stok_id_pergerakan_seq', 104, true);


--
-- Name: peringatan_sensor_id_peringatan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.peringatan_sensor_id_peringatan_seq', 8, true);


--
-- Name: permission_id_permission_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.permission_id_permission_seq', 64, true);


--
-- Name: produk_id_produk_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.produk_id_produk_seq', 33, true);


--
-- Name: proses_prediksi_id_proses_prediksi_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.proses_prediksi_id_proses_prediksi_seq', 12, true);


--
-- Name: purchase_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.purchase_number_seq', 24, true);


--
-- Name: receipt_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.receipt_number_seq', 20, true);


--
-- Name: rekomendasi_restok_id_rekomendasi_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.rekomendasi_restok_id_rekomendasi_seq', 12, true);


--
-- Name: riwayat_backup_database_id_backup_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.riwayat_backup_database_id_backup_seq', 8, true);


--
-- Name: role_id_role_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.role_id_role_seq', 6, true);


--
-- Name: sale_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sale_number_seq', 88, true);


--
-- Name: satuan_id_satuan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.satuan_id_satuan_seq', 2, true);


--
-- Name: sensor_id_sensor_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sensor_id_sensor_seq', 27, true);


--
-- Name: supplier_id_supplier_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.supplier_id_supplier_seq', 1, true);


--
-- Name: supplier_produk_id_supplier_produk_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.supplier_produk_id_supplier_produk_seq', 26, true);


--
-- Name: ambang_sensor ambang_sensor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ambang_sensor
    ADD CONSTRAINT ambang_sensor_pkey PRIMARY KEY (id_ambang);


--
-- Name: detail_pembelian detail_pembelian_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_pembelian
    ADD CONSTRAINT detail_pembelian_pkey PRIMARY KEY (id_detail_pembelian);


--
-- Name: detail_penerimaan_barang detail_penerimaan_barang_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_penerimaan_barang
    ADD CONSTRAINT detail_penerimaan_barang_pkey PRIMARY KEY (id_detail_penerimaan);


--
-- Name: detail_penjualan detail_penjualan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_penjualan
    ADD CONSTRAINT detail_penjualan_pkey PRIMARY KEY (id_detail_penjualan);


--
-- Name: gudang gudang_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gudang
    ADD CONSTRAINT gudang_pkey PRIMARY KEY (id_gudang);


--
-- Name: hasil_prediksi hasil_prediksi_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hasil_prediksi
    ADD CONSTRAINT hasil_prediksi_pkey PRIMARY KEY (id_hasil_prediksi);


--
-- Name: jenis_sensor jenis_sensor_nama_jenis_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jenis_sensor
    ADD CONSTRAINT jenis_sensor_nama_jenis_key UNIQUE (nama_jenis);


--
-- Name: jenis_sensor jenis_sensor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jenis_sensor
    ADD CONSTRAINT jenis_sensor_pkey PRIMARY KEY (id_jenis_sensor);


--
-- Name: kategori_produk kategori_produk_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kategori_produk
    ADD CONSTRAINT kategori_produk_pkey PRIMARY KEY (id_kategori);


--
-- Name: log_aktivitas log_aktivitas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_aktivitas
    ADD CONSTRAINT log_aktivitas_pkey PRIMARY KEY (id_log);


--
-- Name: log_ingest_iot log_ingest_iot_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_ingest_iot
    ADD CONSTRAINT log_ingest_iot_pkey PRIMARY KEY (id_log);


--
-- Name: model_prediksi model_prediksi_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.model_prediksi
    ADD CONSTRAINT model_prediksi_pkey PRIMARY KEY (id_model);


--
-- Name: notifikasi_email notifikasi_email_event_key_recipient_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifikasi_email
    ADD CONSTRAINT notifikasi_email_event_key_recipient_key UNIQUE (event_key, recipient);


--
-- Name: notifikasi_email notifikasi_email_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifikasi_email
    ADD CONSTRAINT notifikasi_email_pkey PRIMARY KEY (id);


--
-- Name: pelanggan pelanggan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pelanggan
    ADD CONSTRAINT pelanggan_pkey PRIMARY KEY (id_pelanggan);


--
-- Name: pembacaan_sensor pembacaan_sensor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembacaan_sensor
    ADD CONSTRAINT pembacaan_sensor_pkey PRIMARY KEY (id_pembacaan);


--
-- Name: pembelian pembelian_nomor_pembelian_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembelian
    ADD CONSTRAINT pembelian_nomor_pembelian_key UNIQUE (nomor_pembelian);


--
-- Name: pembelian pembelian_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembelian
    ADD CONSTRAINT pembelian_pkey PRIMARY KEY (id_pembelian);


--
-- Name: penerimaan_barang penerimaan_barang_nomor_penerimaan_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penerimaan_barang
    ADD CONSTRAINT penerimaan_barang_nomor_penerimaan_key UNIQUE (nomor_penerimaan);


--
-- Name: penerimaan_barang penerimaan_barang_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penerimaan_barang
    ADD CONSTRAINT penerimaan_barang_pkey PRIMARY KEY (id_penerimaan);


--
-- Name: pengaturan_sistem pengaturan_sistem_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengaturan_sistem
    ADD CONSTRAINT pengaturan_sistem_pkey PRIMARY KEY (kunci);


--
-- Name: pengguna pengguna_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengguna
    ADD CONSTRAINT pengguna_pkey PRIMARY KEY (id_pengguna);


--
-- Name: penjualan penjualan_nomor_penjualan_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penjualan
    ADD CONSTRAINT penjualan_nomor_penjualan_key UNIQUE (nomor_penjualan);


--
-- Name: penjualan penjualan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penjualan
    ADD CONSTRAINT penjualan_pkey PRIMARY KEY (id_penjualan);


--
-- Name: penyesuaian_stok penyesuaian_stok_nomor_penyesuaian_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penyesuaian_stok
    ADD CONSTRAINT penyesuaian_stok_nomor_penyesuaian_key UNIQUE (nomor_penyesuaian);


--
-- Name: penyesuaian_stok penyesuaian_stok_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penyesuaian_stok
    ADD CONSTRAINT penyesuaian_stok_pkey PRIMARY KEY (id_penyesuaian);


--
-- Name: perangkat_iot perangkat_iot_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.perangkat_iot
    ADD CONSTRAINT perangkat_iot_pkey PRIMARY KEY (id_perangkat);


--
-- Name: pergerakan_stok pergerakan_stok_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT pergerakan_stok_pkey PRIMARY KEY (id_pergerakan);


--
-- Name: peringatan_sensor peringatan_sensor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.peringatan_sensor
    ADD CONSTRAINT peringatan_sensor_pkey PRIMARY KEY (id_peringatan);


--
-- Name: permission permission_kode_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permission
    ADD CONSTRAINT permission_kode_key UNIQUE (kode);


--
-- Name: permission permission_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permission
    ADD CONSTRAINT permission_pkey PRIMARY KEY (id_permission);


--
-- Name: produk produk_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.produk
    ADD CONSTRAINT produk_pkey PRIMARY KEY (id_produk);


--
-- Name: proses_prediksi proses_prediksi_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proses_prediksi
    ADD CONSTRAINT proses_prediksi_pkey PRIMARY KEY (id_proses_prediksi);


--
-- Name: rekomendasi_restok rekomendasi_restok_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rekomendasi_restok
    ADD CONSTRAINT rekomendasi_restok_pkey PRIMARY KEY (id_rekomendasi);


--
-- Name: riwayat_backup_database riwayat_backup_database_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.riwayat_backup_database
    ADD CONSTRAINT riwayat_backup_database_pkey PRIMARY KEY (id_backup);


--
-- Name: role role_nama_role_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role
    ADD CONSTRAINT role_nama_role_key UNIQUE (nama_role);


--
-- Name: role_permission role_permission_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permission
    ADD CONSTRAINT role_permission_pkey PRIMARY KEY (id_role, id_permission);


--
-- Name: role role_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role
    ADD CONSTRAINT role_pkey PRIMARY KEY (id_role);


--
-- Name: satuan satuan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.satuan
    ADD CONSTRAINT satuan_pkey PRIMARY KEY (id_satuan);


--
-- Name: sensor sensor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor
    ADD CONSTRAINT sensor_pkey PRIMARY KEY (id_sensor);


--
-- Name: supplier supplier_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier
    ADD CONSTRAINT supplier_pkey PRIMARY KEY (id_supplier);


--
-- Name: supplier_produk supplier_produk_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_produk
    ADD CONSTRAINT supplier_produk_pkey PRIMARY KEY (id_supplier_produk);


--
-- Name: detail_penerimaan_barang uq_penerimaan_detail_pembelian; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_penerimaan_barang
    ADD CONSTRAINT uq_penerimaan_detail_pembelian UNIQUE (id_penerimaan, id_detail_pembelian);


--
-- Name: supplier_produk uq_supplier_produk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_produk
    ADD CONSTRAINT uq_supplier_produk UNIQUE (id_supplier, id_produk);


--
-- Name: idx_ambang_sensor_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ambang_sensor_active ON public.ambang_sensor USING btree (id_sensor, berlaku_mulai DESC) WHERE (deleted_at IS NULL);


--
-- Name: idx_backup_dibuat; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_backup_dibuat ON public.riwayat_backup_database USING btree (dibuat_pada DESC);


--
-- Name: idx_detail_pembelian_parent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_detail_pembelian_parent ON public.detail_pembelian USING btree (id_pembelian, id_produk);


--
-- Name: idx_detail_penjualan_parent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_detail_penjualan_parent ON public.detail_penjualan USING btree (id_penjualan, id_produk);


--
-- Name: idx_hasil_prediksi_produk_tanggal; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hasil_prediksi_produk_tanggal ON public.hasil_prediksi USING btree (id_produk, tanggal_prediksi);


--
-- Name: idx_hasil_prediksi_proses; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hasil_prediksi_proses ON public.hasil_prediksi USING btree (id_proses_prediksi, id_produk, tanggal_prediksi);


--
-- Name: idx_log_ingest_iot_code; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_log_ingest_iot_code ON public.log_ingest_iot USING btree (error_code);


--
-- Name: idx_log_ingest_iot_waktu; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_log_ingest_iot_waktu ON public.log_ingest_iot USING btree (dibuat_pada DESC);


--
-- Name: idx_pembacaan_diterima; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pembacaan_diterima ON public.pembacaan_sensor USING btree (waktu_diterima);


--
-- Name: idx_pembelian_status_tanggal; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pembelian_status_tanggal ON public.pembelian USING btree (status, tanggal_pembelian DESC);


--
-- Name: idx_penjualan_status_tanggal; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_penjualan_status_tanggal ON public.penjualan USING btree (status, tanggal_penjualan DESC);


--
-- Name: idx_pergerakan_produk_gudang; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pergerakan_produk_gudang ON public.pergerakan_stok USING btree (id_produk, id_gudang);


--
-- Name: idx_pergerakan_waktu; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pergerakan_waktu ON public.pergerakan_stok USING btree (waktu_pergerakan);


--
-- Name: idx_prediksi_produk_tanggal; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prediksi_produk_tanggal ON public.proses_prediksi USING btree (id_produk, tanggal_proses DESC);


--
-- Name: idx_restock_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_restock_status ON public.rekomendasi_restok USING btree (status, tanggal_rekomendasi DESC);


--
-- Name: idx_sensor_device_product; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sensor_device_product ON public.sensor USING btree (id_perangkat, id_produk) WHERE (deleted_at IS NULL);


--
-- Name: idx_sensor_waktu; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sensor_waktu ON public.pembacaan_sensor USING btree (id_sensor, waktu_baca);


--
-- Name: idx_supplier_produk_product; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_supplier_produk_product ON public.supplier_produk USING btree (id_produk, id_supplier);


--
-- Name: ix_ambang_sensor_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_ambang_sensor_deleted_at ON public.ambang_sensor USING btree (deleted_at);


--
-- Name: ix_detail_penerimaan_pembelian; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_detail_penerimaan_pembelian ON public.detail_penerimaan_barang USING btree (id_detail_pembelian);


--
-- Name: ix_gudang_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_gudang_deleted_at ON public.gudang USING btree (deleted_at);


--
-- Name: ix_kategori_produk_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_kategori_produk_deleted_at ON public.kategori_produk USING btree (deleted_at);


--
-- Name: ix_log_aktivitas_dibuat_pada; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_log_aktivitas_dibuat_pada ON public.log_aktivitas USING btree (dibuat_pada);


--
-- Name: ix_model_prediksi_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_model_prediksi_deleted_at ON public.model_prediksi USING btree (deleted_at);


--
-- Name: ix_notifikasi_email_pending; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_notifikasi_email_pending ON public.notifikasi_email USING btree (status, attempted_at);


--
-- Name: ix_pelanggan_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pelanggan_deleted_at ON public.pelanggan USING btree (deleted_at);


--
-- Name: ix_penerimaan_pembelian; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_penerimaan_pembelian ON public.penerimaan_barang USING btree (id_pembelian);


--
-- Name: ix_penerimaan_tanggal; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_penerimaan_tanggal ON public.penerimaan_barang USING btree (tanggal_penerimaan);


--
-- Name: ix_pengguna_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pengguna_deleted_at ON public.pengguna USING btree (deleted_at);


--
-- Name: ix_penyesuaian_produk_gudang; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_penyesuaian_produk_gudang ON public.penyesuaian_stok USING btree (id_produk, id_gudang);


--
-- Name: ix_penyesuaian_waktu; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_penyesuaian_waktu ON public.penyesuaian_stok USING btree (dibuat_pada);


--
-- Name: ix_perangkat_iot_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_perangkat_iot_deleted_at ON public.perangkat_iot USING btree (deleted_at);


--
-- Name: ix_peringatan_sensor_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_peringatan_sensor_status ON public.peringatan_sensor USING btree (status);


--
-- Name: ix_peringatan_sensor_waktu; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_peringatan_sensor_waktu ON public.peringatan_sensor USING btree (waktu_peringatan);


--
-- Name: ix_produk_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_produk_deleted_at ON public.produk USING btree (deleted_at);


--
-- Name: ix_satuan_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_satuan_deleted_at ON public.satuan USING btree (deleted_at);


--
-- Name: ix_sensor_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_sensor_deleted_at ON public.sensor USING btree (deleted_at);


--
-- Name: ix_supplier_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_supplier_deleted_at ON public.supplier USING btree (deleted_at);


--
-- Name: uq_kategori_produk_nama_kategori_active; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_kategori_produk_nama_kategori_active ON public.kategori_produk USING btree (nama_kategori) WHERE (deleted_at IS NULL);


--
-- Name: uq_pembacaan_message_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_pembacaan_message_id ON public.pembacaan_sensor USING btree (message_id) WHERE (message_id IS NOT NULL);


--
-- Name: uq_pengguna_email_active; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_pengguna_email_active ON public.pengguna USING btree (email) WHERE (deleted_at IS NULL);


--
-- Name: uq_pengguna_primary_superadmin; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_pengguna_primary_superadmin ON public.pengguna USING btree (is_superadmin) WHERE (is_superadmin IS TRUE);


--
-- Name: uq_perangkat_iot_kode_perangkat_active; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_perangkat_iot_kode_perangkat_active ON public.perangkat_iot USING btree (kode_perangkat) WHERE (deleted_at IS NULL);


--
-- Name: uq_produk_kode_produk_active; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_produk_kode_produk_active ON public.produk USING btree (kode_produk) WHERE (deleted_at IS NULL);


--
-- Name: uq_sensor_kode_sensor_active; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_sensor_kode_sensor_active ON public.sensor USING btree (kode_sensor) WHERE (deleted_at IS NULL);


--
-- Name: ambang_sensor ambang_sensor_id_sensor_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ambang_sensor
    ADD CONSTRAINT ambang_sensor_id_sensor_fkey FOREIGN KEY (id_sensor) REFERENCES public.sensor(id_sensor);


--
-- Name: detail_pembelian detail_pembelian_id_pembelian_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_pembelian
    ADD CONSTRAINT detail_pembelian_id_pembelian_fkey FOREIGN KEY (id_pembelian) REFERENCES public.pembelian(id_pembelian) ON DELETE CASCADE;


--
-- Name: detail_pembelian detail_pembelian_id_produk_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_pembelian
    ADD CONSTRAINT detail_pembelian_id_produk_fkey FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: detail_penerimaan_barang detail_penerimaan_barang_id_detail_pembelian_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_penerimaan_barang
    ADD CONSTRAINT detail_penerimaan_barang_id_detail_pembelian_fkey FOREIGN KEY (id_detail_pembelian) REFERENCES public.detail_pembelian(id_detail_pembelian);


--
-- Name: detail_penerimaan_barang detail_penerimaan_barang_id_penerimaan_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_penerimaan_barang
    ADD CONSTRAINT detail_penerimaan_barang_id_penerimaan_fkey FOREIGN KEY (id_penerimaan) REFERENCES public.penerimaan_barang(id_penerimaan) ON DELETE CASCADE;


--
-- Name: detail_penjualan detail_penjualan_id_penjualan_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_penjualan
    ADD CONSTRAINT detail_penjualan_id_penjualan_fkey FOREIGN KEY (id_penjualan) REFERENCES public.penjualan(id_penjualan) ON DELETE CASCADE;


--
-- Name: detail_penjualan detail_penjualan_id_produk_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_penjualan
    ADD CONSTRAINT detail_penjualan_id_produk_fkey FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: ambang_sensor fk_ambang_sensor_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ambang_sensor
    ADD CONSTRAINT fk_ambang_sensor_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: gudang fk_gudang_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gudang
    ADD CONSTRAINT fk_gudang_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: kategori_produk fk_kategori_produk_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kategori_produk
    ADD CONSTRAINT fk_kategori_produk_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: model_prediksi fk_model_prediksi_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.model_prediksi
    ADD CONSTRAINT fk_model_prediksi_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: pelanggan fk_pelanggan_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pelanggan
    ADD CONSTRAINT fk_pelanggan_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: pengguna fk_pengguna_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengguna
    ADD CONSTRAINT fk_pengguna_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: perangkat_iot fk_perangkat_iot_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.perangkat_iot
    ADD CONSTRAINT fk_perangkat_iot_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: pergerakan_stok fk_pergerakan_detail_penerimaan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT fk_pergerakan_detail_penerimaan FOREIGN KEY (id_detail_penerimaan) REFERENCES public.detail_penerimaan_barang(id_detail_penerimaan);


--
-- Name: pergerakan_stok fk_pergerakan_penyesuaian; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT fk_pergerakan_penyesuaian FOREIGN KEY (id_penyesuaian) REFERENCES public.penyesuaian_stok(id_penyesuaian);


--
-- Name: produk fk_produk_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.produk
    ADD CONSTRAINT fk_produk_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: proses_prediksi fk_proses_prediksi_produk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proses_prediksi
    ADD CONSTRAINT fk_proses_prediksi_produk FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: satuan fk_satuan_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.satuan
    ADD CONSTRAINT fk_satuan_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: sensor fk_sensor_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor
    ADD CONSTRAINT fk_sensor_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: supplier fk_supplier_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier
    ADD CONSTRAINT fk_supplier_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: hasil_prediksi hasil_prediksi_id_produk_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hasil_prediksi
    ADD CONSTRAINT hasil_prediksi_id_produk_fkey FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: hasil_prediksi hasil_prediksi_id_proses_prediksi_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hasil_prediksi
    ADD CONSTRAINT hasil_prediksi_id_proses_prediksi_fkey FOREIGN KEY (id_proses_prediksi) REFERENCES public.proses_prediksi(id_proses_prediksi);


--
-- Name: log_aktivitas log_aktivitas_id_pengguna_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_aktivitas
    ADD CONSTRAINT log_aktivitas_id_pengguna_fkey FOREIGN KEY (id_pengguna) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: pembacaan_sensor pembacaan_sensor_id_sensor_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembacaan_sensor
    ADD CONSTRAINT pembacaan_sensor_id_sensor_fkey FOREIGN KEY (id_sensor) REFERENCES public.sensor(id_sensor);


--
-- Name: pembelian pembelian_id_gudang_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembelian
    ADD CONSTRAINT pembelian_id_gudang_fkey FOREIGN KEY (id_gudang) REFERENCES public.gudang(id_gudang);


--
-- Name: pembelian pembelian_id_pengguna_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembelian
    ADD CONSTRAINT pembelian_id_pengguna_fkey FOREIGN KEY (id_pengguna) REFERENCES public.pengguna(id_pengguna);


--
-- Name: pembelian pembelian_id_supplier_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembelian
    ADD CONSTRAINT pembelian_id_supplier_fkey FOREIGN KEY (id_supplier) REFERENCES public.supplier(id_supplier);


--
-- Name: penerimaan_barang penerimaan_barang_id_pembelian_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penerimaan_barang
    ADD CONSTRAINT penerimaan_barang_id_pembelian_fkey FOREIGN KEY (id_pembelian) REFERENCES public.pembelian(id_pembelian);


--
-- Name: penerimaan_barang penerimaan_barang_id_pengguna_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penerimaan_barang
    ADD CONSTRAINT penerimaan_barang_id_pengguna_fkey FOREIGN KEY (id_pengguna) REFERENCES public.pengguna(id_pengguna);


--
-- Name: pengguna pengguna_id_role_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengguna
    ADD CONSTRAINT pengguna_id_role_fkey FOREIGN KEY (id_role) REFERENCES public.role(id_role);


--
-- Name: penjualan penjualan_id_gudang_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penjualan
    ADD CONSTRAINT penjualan_id_gudang_fkey FOREIGN KEY (id_gudang) REFERENCES public.gudang(id_gudang);


--
-- Name: penjualan penjualan_id_pelanggan_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penjualan
    ADD CONSTRAINT penjualan_id_pelanggan_fkey FOREIGN KEY (id_pelanggan) REFERENCES public.pelanggan(id_pelanggan);


--
-- Name: penjualan penjualan_id_pengguna_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penjualan
    ADD CONSTRAINT penjualan_id_pengguna_fkey FOREIGN KEY (id_pengguna) REFERENCES public.pengguna(id_pengguna);


--
-- Name: penyesuaian_stok penyesuaian_stok_id_gudang_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penyesuaian_stok
    ADD CONSTRAINT penyesuaian_stok_id_gudang_fkey FOREIGN KEY (id_gudang) REFERENCES public.gudang(id_gudang);


--
-- Name: penyesuaian_stok penyesuaian_stok_id_pengguna_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penyesuaian_stok
    ADD CONSTRAINT penyesuaian_stok_id_pengguna_fkey FOREIGN KEY (id_pengguna) REFERENCES public.pengguna(id_pengguna);


--
-- Name: penyesuaian_stok penyesuaian_stok_id_produk_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penyesuaian_stok
    ADD CONSTRAINT penyesuaian_stok_id_produk_fkey FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: perangkat_iot perangkat_iot_id_gudang_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.perangkat_iot
    ADD CONSTRAINT perangkat_iot_id_gudang_fkey FOREIGN KEY (id_gudang) REFERENCES public.gudang(id_gudang);


--
-- Name: pergerakan_stok pergerakan_stok_id_detail_pembelian_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT pergerakan_stok_id_detail_pembelian_fkey FOREIGN KEY (id_detail_pembelian) REFERENCES public.detail_pembelian(id_detail_pembelian);


--
-- Name: pergerakan_stok pergerakan_stok_id_detail_penjualan_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT pergerakan_stok_id_detail_penjualan_fkey FOREIGN KEY (id_detail_penjualan) REFERENCES public.detail_penjualan(id_detail_penjualan);


--
-- Name: pergerakan_stok pergerakan_stok_id_gudang_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT pergerakan_stok_id_gudang_fkey FOREIGN KEY (id_gudang) REFERENCES public.gudang(id_gudang);


--
-- Name: pergerakan_stok pergerakan_stok_id_pengguna_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT pergerakan_stok_id_pengguna_fkey FOREIGN KEY (id_pengguna) REFERENCES public.pengguna(id_pengguna);


--
-- Name: pergerakan_stok pergerakan_stok_id_produk_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT pergerakan_stok_id_produk_fkey FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: peringatan_sensor peringatan_sensor_ditangani_oleh_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.peringatan_sensor
    ADD CONSTRAINT peringatan_sensor_ditangani_oleh_fkey FOREIGN KEY (ditangani_oleh) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: peringatan_sensor peringatan_sensor_id_sensor_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.peringatan_sensor
    ADD CONSTRAINT peringatan_sensor_id_sensor_fkey FOREIGN KEY (id_sensor) REFERENCES public.sensor(id_sensor);


--
-- Name: produk produk_id_kategori_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.produk
    ADD CONSTRAINT produk_id_kategori_fkey FOREIGN KEY (id_kategori) REFERENCES public.kategori_produk(id_kategori);


--
-- Name: produk produk_id_satuan_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.produk
    ADD CONSTRAINT produk_id_satuan_fkey FOREIGN KEY (id_satuan) REFERENCES public.satuan(id_satuan);


--
-- Name: proses_prediksi proses_prediksi_id_model_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proses_prediksi
    ADD CONSTRAINT proses_prediksi_id_model_fkey FOREIGN KEY (id_model) REFERENCES public.model_prediksi(id_model);


--
-- Name: proses_prediksi proses_prediksi_id_pengguna_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proses_prediksi
    ADD CONSTRAINT proses_prediksi_id_pengguna_fkey FOREIGN KEY (id_pengguna) REFERENCES public.pengguna(id_pengguna);


--
-- Name: rekomendasi_restok rekomendasi_restok_id_hasil_prediksi_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rekomendasi_restok
    ADD CONSTRAINT rekomendasi_restok_id_hasil_prediksi_fkey FOREIGN KEY (id_hasil_prediksi) REFERENCES public.hasil_prediksi(id_hasil_prediksi);


--
-- Name: rekomendasi_restok rekomendasi_restok_id_supplier_produk_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rekomendasi_restok
    ADD CONSTRAINT rekomendasi_restok_id_supplier_produk_fkey FOREIGN KEY (id_supplier_produk) REFERENCES public.supplier_produk(id_supplier_produk);


--
-- Name: riwayat_backup_database riwayat_backup_database_id_pengguna_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.riwayat_backup_database
    ADD CONSTRAINT riwayat_backup_database_id_pengguna_fkey FOREIGN KEY (id_pengguna) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: role_permission role_permission_id_permission_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permission
    ADD CONSTRAINT role_permission_id_permission_fkey FOREIGN KEY (id_permission) REFERENCES public.permission(id_permission) ON DELETE CASCADE;


--
-- Name: role_permission role_permission_id_role_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permission
    ADD CONSTRAINT role_permission_id_role_fkey FOREIGN KEY (id_role) REFERENCES public.role(id_role) ON DELETE CASCADE;


--
-- Name: sensor sensor_id_jenis_sensor_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor
    ADD CONSTRAINT sensor_id_jenis_sensor_fkey FOREIGN KEY (id_jenis_sensor) REFERENCES public.jenis_sensor(id_jenis_sensor);


--
-- Name: sensor sensor_id_perangkat_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor
    ADD CONSTRAINT sensor_id_perangkat_fkey FOREIGN KEY (id_perangkat) REFERENCES public.perangkat_iot(id_perangkat);


--
-- Name: sensor sensor_id_produk_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor
    ADD CONSTRAINT sensor_id_produk_fkey FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: supplier_produk supplier_produk_id_produk_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_produk
    ADD CONSTRAINT supplier_produk_id_produk_fkey FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: supplier_produk supplier_produk_id_supplier_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_produk
    ADD CONSTRAINT supplier_produk_id_supplier_fkey FOREIGN KEY (id_supplier) REFERENCES public.supplier(id_supplier);


--
-- PostgreSQL database dump complete
--

\unrestrict 3bJljjcxNqlO3ixcuZolmxeIQaGjKAdRP6QOJPqzcOfgB1gRfwwV4awlzF5t6YA

