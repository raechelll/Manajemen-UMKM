-- SIMPAS_BACKUP_SCOPE: FULL
--
-- PostgreSQL database dump
--

\restrict u4g5NfXFVd85RKG1LyQ8CuJ23KAz0UIjmPFCFDlkaG4wgaesR9XQbB5kRJeCkho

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

ALTER TABLE IF EXISTS ONLY public.role_permission DROP CONSTRAINT IF EXISTS role_permission_id_role_fkey;
ALTER TABLE IF EXISTS ONLY public.role_permission DROP CONSTRAINT IF EXISTS role_permission_id_permission_fkey;
ALTER TABLE IF EXISTS ONLY public.riwayat_backup_database DROP CONSTRAINT IF EXISTS riwayat_backup_database_id_pengguna_fkey;
ALTER TABLE IF EXISTS ONLY public.peringatan_sensor DROP CONSTRAINT IF EXISTS peringatan_sensor_id_sensor_fkey;
ALTER TABLE IF EXISTS ONLY public.peringatan_sensor DROP CONSTRAINT IF EXISTS peringatan_sensor_ditangani_oleh_fkey;
ALTER TABLE IF EXISTS ONLY public.penyesuaian_stok DROP CONSTRAINT IF EXISTS penyesuaian_stok_id_produk_fkey;
ALTER TABLE IF EXISTS ONLY public.penyesuaian_stok DROP CONSTRAINT IF EXISTS penyesuaian_stok_id_pengguna_fkey;
ALTER TABLE IF EXISTS ONLY public.penyesuaian_stok DROP CONSTRAINT IF EXISTS penyesuaian_stok_id_gudang_fkey;
ALTER TABLE IF EXISTS ONLY public.penerimaan_barang DROP CONSTRAINT IF EXISTS penerimaan_barang_id_pengguna_fkey;
ALTER TABLE IF EXISTS ONLY public.penerimaan_barang DROP CONSTRAINT IF EXISTS penerimaan_barang_id_pembelian_fkey;
ALTER TABLE IF EXISTS ONLY public.log_aktivitas DROP CONSTRAINT IF EXISTS log_aktivitas_id_pengguna_fkey;
ALTER TABLE IF EXISTS ONLY public.supplier_produk DROP CONSTRAINT IF EXISTS fk_supplier_produk_supplier;
ALTER TABLE IF EXISTS ONLY public.supplier_produk DROP CONSTRAINT IF EXISTS fk_supplier_produk_produk;
ALTER TABLE IF EXISTS ONLY public.supplier DROP CONSTRAINT IF EXISTS fk_supplier_deleted_by;
ALTER TABLE IF EXISTS ONLY public.sensor DROP CONSTRAINT IF EXISTS fk_sensor_produk;
ALTER TABLE IF EXISTS ONLY public.sensor DROP CONSTRAINT IF EXISTS fk_sensor_perangkat;
ALTER TABLE IF EXISTS ONLY public.sensor DROP CONSTRAINT IF EXISTS fk_sensor_jenis;
ALTER TABLE IF EXISTS ONLY public.sensor DROP CONSTRAINT IF EXISTS fk_sensor_deleted_by;
ALTER TABLE IF EXISTS ONLY public.satuan DROP CONSTRAINT IF EXISTS fk_satuan_deleted_by;
ALTER TABLE IF EXISTS ONLY public.rekomendasi_restok DROP CONSTRAINT IF EXISTS fk_rekomendasi_supplier_produk;
ALTER TABLE IF EXISTS ONLY public.rekomendasi_restok DROP CONSTRAINT IF EXISTS fk_rekomendasi_hasil;
ALTER TABLE IF EXISTS ONLY public.proses_prediksi DROP CONSTRAINT IF EXISTS fk_proses_prediksi_produk;
ALTER TABLE IF EXISTS ONLY public.proses_prediksi DROP CONSTRAINT IF EXISTS fk_proses_prediksi_pengguna;
ALTER TABLE IF EXISTS ONLY public.proses_prediksi DROP CONSTRAINT IF EXISTS fk_proses_prediksi_model;
ALTER TABLE IF EXISTS ONLY public.produk DROP CONSTRAINT IF EXISTS fk_produk_satuan;
ALTER TABLE IF EXISTS ONLY public.produk DROP CONSTRAINT IF EXISTS fk_produk_kategori;
ALTER TABLE IF EXISTS ONLY public.produk DROP CONSTRAINT IF EXISTS fk_produk_deleted_by;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS fk_pergerakan_produk;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS fk_pergerakan_penyesuaian;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS fk_pergerakan_pengguna;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS fk_pergerakan_gudang;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS fk_pergerakan_detail_penjualan;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS fk_pergerakan_detail_penerimaan;
ALTER TABLE IF EXISTS ONLY public.pergerakan_stok DROP CONSTRAINT IF EXISTS fk_pergerakan_detail_pembelian;
ALTER TABLE IF EXISTS ONLY public.perangkat_iot DROP CONSTRAINT IF EXISTS fk_perangkat_iot_deleted_by;
ALTER TABLE IF EXISTS ONLY public.perangkat_iot DROP CONSTRAINT IF EXISTS fk_perangkat_gudang;
ALTER TABLE IF EXISTS ONLY public.penjualan DROP CONSTRAINT IF EXISTS fk_penjualan_pengguna;
ALTER TABLE IF EXISTS ONLY public.penjualan DROP CONSTRAINT IF EXISTS fk_penjualan_pelanggan;
ALTER TABLE IF EXISTS ONLY public.penjualan DROP CONSTRAINT IF EXISTS fk_penjualan_gudang;
ALTER TABLE IF EXISTS ONLY public.pengguna DROP CONSTRAINT IF EXISTS fk_pengguna_role;
ALTER TABLE IF EXISTS ONLY public.pengguna DROP CONSTRAINT IF EXISTS fk_pengguna_deleted_by;
ALTER TABLE IF EXISTS ONLY public.pembelian DROP CONSTRAINT IF EXISTS fk_pembelian_supplier;
ALTER TABLE IF EXISTS ONLY public.pembelian DROP CONSTRAINT IF EXISTS fk_pembelian_pengguna;
ALTER TABLE IF EXISTS ONLY public.pembelian DROP CONSTRAINT IF EXISTS fk_pembelian_gudang;
ALTER TABLE IF EXISTS ONLY public.pembacaan_sensor DROP CONSTRAINT IF EXISTS fk_pembacaan_sensor;
ALTER TABLE IF EXISTS ONLY public.pelanggan DROP CONSTRAINT IF EXISTS fk_pelanggan_deleted_by;
ALTER TABLE IF EXISTS ONLY public.model_prediksi DROP CONSTRAINT IF EXISTS fk_model_prediksi_deleted_by;
ALTER TABLE IF EXISTS ONLY public.kategori_produk DROP CONSTRAINT IF EXISTS fk_kategori_produk_deleted_by;
ALTER TABLE IF EXISTS ONLY public.hasil_prediksi DROP CONSTRAINT IF EXISTS fk_hasil_prediksi_proses;
ALTER TABLE IF EXISTS ONLY public.hasil_prediksi DROP CONSTRAINT IF EXISTS fk_hasil_prediksi_produk;
ALTER TABLE IF EXISTS ONLY public.gudang DROP CONSTRAINT IF EXISTS fk_gudang_deleted_by;
ALTER TABLE IF EXISTS ONLY public.detail_penjualan DROP CONSTRAINT IF EXISTS fk_detail_penjualan_produk;
ALTER TABLE IF EXISTS ONLY public.detail_penjualan DROP CONSTRAINT IF EXISTS fk_detail_penjualan_penjualan;
ALTER TABLE IF EXISTS ONLY public.detail_pembelian DROP CONSTRAINT IF EXISTS fk_detail_pembelian_produk;
ALTER TABLE IF EXISTS ONLY public.detail_pembelian DROP CONSTRAINT IF EXISTS fk_detail_pembelian_pembelian;
ALTER TABLE IF EXISTS ONLY public.ambang_sensor DROP CONSTRAINT IF EXISTS fk_ambang_sensor_deleted_by;
ALTER TABLE IF EXISTS ONLY public.ambang_sensor DROP CONSTRAINT IF EXISTS fk_ambang_sensor;
ALTER TABLE IF EXISTS ONLY public.detail_penerimaan_barang DROP CONSTRAINT IF EXISTS detail_penerimaan_barang_id_penerimaan_fkey;
ALTER TABLE IF EXISTS ONLY public.detail_penerimaan_barang DROP CONSTRAINT IF EXISTS detail_penerimaan_barang_id_detail_pembelian_fkey;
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
ALTER TABLE IF EXISTS public.permission ALTER COLUMN id_permission DROP DEFAULT;
ALTER TABLE IF EXISTS public.peringatan_sensor ALTER COLUMN id_peringatan DROP DEFAULT;
ALTER TABLE IF EXISTS public.penyesuaian_stok ALTER COLUMN id_penyesuaian DROP DEFAULT;
ALTER TABLE IF EXISTS public.penerimaan_barang ALTER COLUMN id_penerimaan DROP DEFAULT;
ALTER TABLE IF EXISTS public.log_aktivitas ALTER COLUMN id_log DROP DEFAULT;
ALTER TABLE IF EXISTS public.detail_penerimaan_barang ALTER COLUMN id_detail_penerimaan DROP DEFAULT;
DROP VIEW IF EXISTS public.v_stok_saat_ini;
DROP TABLE IF EXISTS public.supplier_produk;
DROP TABLE IF EXISTS public.supplier;
DROP TABLE IF EXISTS public.sensor;
DROP TABLE IF EXISTS public.satuan;
DROP SEQUENCE IF EXISTS public.sale_number_seq;
DROP TABLE IF EXISTS public.role_permission;
DROP TABLE IF EXISTS public.role;
DROP TABLE IF EXISTS public.riwayat_backup_database;
DROP TABLE IF EXISTS public.rekomendasi_restok;
DROP SEQUENCE IF EXISTS public.receipt_number_seq;
DROP SEQUENCE IF EXISTS public.purchase_number_seq;
DROP TABLE IF EXISTS public.proses_prediksi;
DROP TABLE IF EXISTS public.produk;
DROP SEQUENCE IF EXISTS public.permission_id_permission_seq;
DROP TABLE IF EXISTS public.permission;
DROP SEQUENCE IF EXISTS public.peringatan_sensor_id_peringatan_seq;
DROP TABLE IF EXISTS public.peringatan_sensor;
DROP TABLE IF EXISTS public.pergerakan_stok;
DROP TABLE IF EXISTS public.perangkat_iot;
DROP SEQUENCE IF EXISTS public.penyesuaian_stok_id_penyesuaian_seq;
DROP TABLE IF EXISTS public.penyesuaian_stok;
DROP TABLE IF EXISTS public.penjualan;
DROP TABLE IF EXISTS public.pengguna;
DROP TABLE IF EXISTS public.pengaturan_sistem;
DROP SEQUENCE IF EXISTS public.penerimaan_barang_id_penerimaan_seq;
DROP TABLE IF EXISTS public.penerimaan_barang;
DROP TABLE IF EXISTS public.pembelian;
DROP TABLE IF EXISTS public.pembacaan_sensor;
DROP TABLE IF EXISTS public.pelanggan;
DROP TABLE IF EXISTS public.model_prediksi;
DROP TABLE IF EXISTS public.log_ingest_iot;
DROP SEQUENCE IF EXISTS public.log_aktivitas_id_log_seq;
DROP TABLE IF EXISTS public.log_aktivitas;
DROP TABLE IF EXISTS public.kategori_produk;
DROP TABLE IF EXISTS public.jenis_sensor;
DROP TABLE IF EXISTS public.hasil_prediksi;
DROP TABLE IF EXISTS public.gudang;
DROP TABLE IF EXISTS public.detail_penjualan;
DROP SEQUENCE IF EXISTS public.detail_penerimaan_barang_id_detail_penerimaan_seq;
DROP TABLE IF EXISTS public.detail_penerimaan_barang;
DROP TABLE IF EXISTS public.detail_pembelian;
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

ALTER TABLE public.ambang_sensor ALTER COLUMN id_ambang ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.ambang_sensor_id_ambang_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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

ALTER TABLE public.detail_pembelian ALTER COLUMN id_detail_pembelian ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.detail_pembelian_id_detail_pembelian_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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

ALTER TABLE public.detail_penjualan ALTER COLUMN id_detail_penjualan ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.detail_penjualan_id_detail_penjualan_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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

ALTER TABLE public.gudang ALTER COLUMN id_gudang ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.gudang_id_gudang_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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

ALTER TABLE public.hasil_prediksi ALTER COLUMN id_hasil_prediksi ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.hasil_prediksi_id_hasil_prediksi_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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

ALTER TABLE public.jenis_sensor ALTER COLUMN id_jenis_sensor ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.jenis_sensor_id_jenis_sensor_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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

ALTER TABLE public.kategori_produk ALTER COLUMN id_kategori ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.kategori_produk_id_kategori_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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
    tanggal_dibuat timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone,
    deleted_by integer,
    CONSTRAINT chk_model_algoritma CHECK (((algoritma)::text = ANY ((ARRAY['LINEAR_REGRESSION'::character varying, 'RANDOM_FOREST'::character varying, 'ARIMA'::character varying])::text[])))
);


--
-- Name: model_prediksi_id_model_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.model_prediksi ALTER COLUMN id_model ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.model_prediksi_id_model_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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

ALTER TABLE public.pelanggan ALTER COLUMN id_pelanggan ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.pelanggan_id_pelanggan_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: pembacaan_sensor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pembacaan_sensor (
    id_pembacaan bigint NOT NULL,
    id_sensor integer NOT NULL,
    nilai numeric(15,4),
    waktu_baca timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    sumber_data character varying(20) DEFAULT 'IOT'::character varying NOT NULL,
    nilai_raw numeric(20,4),
    message_id character varying(160),
    waktu_diterima timestamp with time zone DEFAULT now() NOT NULL,
    status_pembacaan character varying(20) DEFAULT 'OK'::character varying NOT NULL,
    CONSTRAINT chk_pembacaan_nilai_status CHECK (((((status_pembacaan)::text = 'OK'::text) AND (nilai IS NOT NULL)) OR ((status_pembacaan)::text <> 'OK'::text))),
    CONSTRAINT chk_pembacaan_status CHECK (((status_pembacaan)::text = ANY ((ARRAY['OK'::character varying, 'ERROR'::character varying, 'NO_DATA'::character varying])::text[]))),
    CONSTRAINT chk_pembacaan_sumber CHECK (((sumber_data)::text = ANY ((ARRAY['IOT'::character varying, 'SIMULASI'::character varying, 'MANUAL'::character varying])::text[])))
);


--
-- Name: pembacaan_sensor_id_pembacaan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.pembacaan_sensor ALTER COLUMN id_pembacaan ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.pembacaan_sensor_id_pembacaan_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: pembelian; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pembelian (
    id_pembelian integer NOT NULL,
    id_supplier integer NOT NULL,
    id_gudang integer NOT NULL,
    id_pengguna integer NOT NULL,
    nomor_pembelian character varying(50) NOT NULL,
    tanggal_pembelian timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    status character varying(20) DEFAULT 'DRAFT'::character varying NOT NULL,
    catatan text,
    CONSTRAINT chk_pembelian_status CHECK (((status)::text = ANY ((ARRAY['DRAFT'::character varying, 'DIPESAN'::character varying, 'DITERIMA'::character varying, 'DIBATALKAN'::character varying])::text[])))
);


--
-- Name: pembelian_id_pembelian_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.pembelian ALTER COLUMN id_pembelian ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.pembelian_id_pembelian_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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
    nama character varying(100) NOT NULL,
    email character varying(100) NOT NULL,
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

ALTER TABLE public.pengguna ALTER COLUMN id_pengguna ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.pengguna_id_pengguna_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: penjualan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.penjualan (
    id_penjualan integer NOT NULL,
    id_pelanggan integer,
    id_gudang integer NOT NULL,
    id_pengguna integer NOT NULL,
    nomor_penjualan character varying(50) NOT NULL,
    tanggal_penjualan timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    status character varying(20) DEFAULT 'DRAFT'::character varying NOT NULL,
    catatan text,
    CONSTRAINT chk_penjualan_status CHECK (((status)::text = ANY ((ARRAY['DRAFT'::character varying, 'SELESAI'::character varying, 'DIBATALKAN'::character varying])::text[])))
);


--
-- Name: penjualan_id_penjualan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.penjualan ALTER COLUMN id_penjualan ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.penjualan_id_penjualan_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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
    CONSTRAINT chk_penyesuaian_jenis CHECK (((jenis_penyesuaian)::text = ANY ((ARRAY['PENYESUAIAN_MASUK'::character varying, 'PENYESUAIAN_KELUAR'::character varying])::text[]))),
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
    CONSTRAINT chk_perangkat_status CHECK (((status)::text = ANY ((ARRAY['ONLINE'::character varying, 'OFFLINE'::character varying, 'GANGGUAN'::character varying, 'NONAKTIF'::character varying])::text[])))
);


--
-- Name: perangkat_iot_id_perangkat_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.perangkat_iot ALTER COLUMN id_perangkat ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.perangkat_iot_id_perangkat_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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
    waktu_pergerakan timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    keterangan text,
    id_detail_penerimaan integer,
    id_penyesuaian integer,
    CONSTRAINT chk_pergerakan_jenis CHECK (((jenis_pergerakan)::text = ANY ((ARRAY['MASUK'::character varying, 'KELUAR'::character varying, 'PENYESUAIAN_MASUK'::character varying, 'PENYESUAIAN_KELUAR'::character varying])::text[]))),
    CONSTRAINT chk_pergerakan_jumlah CHECK ((jumlah > (0)::numeric)),
    CONSTRAINT chk_pergerakan_referensi CHECK ((num_nonnulls(id_detail_pembelian, id_detail_penjualan, id_penyesuaian) <= 1))
);


--
-- Name: pergerakan_stok_id_pergerakan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.pergerakan_stok ALTER COLUMN id_pergerakan ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.pergerakan_stok_id_pergerakan_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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
    CONSTRAINT chk_peringatan_jenis CHECK (((jenis_peringatan)::text = ANY ((ARRAY['DI_BAWAH_MINIMUM'::character varying, 'DI_ATAS_MAKSIMUM'::character varying])::text[]))),
    CONSTRAINT chk_peringatan_status CHECK (((status)::text = ANY ((ARRAY['BARU'::character varying, 'DITANGANI'::character varying, 'SELESAI'::character varying])::text[])))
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
    stok_minimum numeric(15,2) DEFAULT 0 NOT NULL,
    is_aktif boolean DEFAULT true NOT NULL,
    deleted_at timestamp with time zone,
    deleted_by integer,
    toleransi_iot_persen numeric(6,2),
    batas_kritis_iot_persen numeric(6,2),
    CONSTRAINT chk_produk_jenis CHECK (((jenis_produk)::text = ANY ((ARRAY['BAHAN_BAKU'::character varying, 'BARANG_JADI'::character varying, 'KEMASAN'::character varying])::text[]))),
    CONSTRAINT chk_produk_kritis_iot CHECK (((batas_kritis_iot_persen IS NULL) OR ((batas_kritis_iot_persen > (0)::numeric) AND (batas_kritis_iot_persen <= (100)::numeric)))),
    CONSTRAINT chk_produk_stok_minimum CHECK ((stok_minimum >= (0)::numeric)),
    CONSTRAINT chk_produk_toleransi_iot CHECK (((toleransi_iot_persen IS NULL) OR ((toleransi_iot_persen > (0)::numeric) AND (toleransi_iot_persen <= (100)::numeric)))),
    CONSTRAINT chk_produk_toleransi_order CHECK (((toleransi_iot_persen IS NULL) OR (batas_kritis_iot_persen IS NULL) OR (batas_kritis_iot_persen > toleransi_iot_persen)))
);


--
-- Name: produk_id_produk_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.produk ALTER COLUMN id_produk ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.produk_id_produk_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: proses_prediksi; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.proses_prediksi (
    id_proses_prediksi bigint NOT NULL,
    id_model integer NOT NULL,
    id_pengguna integer,
    tanggal_proses timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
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
    CONSTRAINT chk_proses_status CHECK (((status)::text = ANY ((ARRAY['SELESAI'::character varying, 'GAGAL'::character varying])::text[])))
);


--
-- Name: proses_prediksi_id_proses_prediksi_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.proses_prediksi ALTER COLUMN id_proses_prediksi ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.proses_prediksi_id_proses_prediksi_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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
    tanggal_rekomendasi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_rekomendasi_jumlah CHECK ((jumlah_disarankan > (0)::numeric)),
    CONSTRAINT chk_rekomendasi_status CHECK (((status)::text = ANY ((ARRAY['BARU'::character varying, 'DISETUJUI'::character varying, 'DITOLAK'::character varying, 'DIPROSES'::character varying])::text[])))
);


--
-- Name: rekomendasi_restok_id_rekomendasi_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.rekomendasi_restok ALTER COLUMN id_rekomendasi ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.rekomendasi_restok_id_rekomendasi_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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
    CONSTRAINT chk_backup_format CHECK (((format)::text = ANY ((ARRAY['postgresql'::character varying, 'mysql'::character varying])::text[]))),
    CONSTRAINT chk_backup_status CHECK (((status)::text = ANY ((ARRAY['BERHASIL'::character varying, 'GAGAL'::character varying])::text[])))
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

ALTER TABLE public.role ALTER COLUMN id_role ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.role_id_role_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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

ALTER TABLE public.satuan ALTER COLUMN id_satuan ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.satuan_id_satuan_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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

ALTER TABLE public.sensor ALTER COLUMN id_sensor ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.sensor_id_sensor_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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

ALTER TABLE public.supplier ALTER COLUMN id_supplier ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.supplier_id_supplier_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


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

ALTER TABLE public.supplier_produk ALTER COLUMN id_supplier_produk ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.supplier_produk_id_supplier_produk_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: v_stok_saat_ini; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_stok_saat_ini AS
 SELECT p.id_produk,
    p.kode_produk,
    p.nama_produk,
    g.id_gudang,
    g.nama_gudang,
    sum(
        CASE
            WHEN ((ps.jenis_pergerakan)::text = ANY ((ARRAY['MASUK'::character varying, 'PENYESUAIAN_MASUK'::character varying])::text[])) THEN ps.jumlah
            WHEN ((ps.jenis_pergerakan)::text = ANY ((ARRAY['KELUAR'::character varying, 'PENYESUAIAN_KELUAR'::character varying])::text[])) THEN (- ps.jumlah)
            ELSE (0)::numeric
        END) AS stok_saat_ini
   FROM ((public.pergerakan_stok ps
     JOIN public.produk p ON ((p.id_produk = ps.id_produk)))
     JOIN public.gudang g ON ((g.id_gudang = ps.id_gudang)))
  GROUP BY p.id_produk, p.kode_produk, p.nama_produk, g.id_gudang, g.nama_gudang;


--
-- Name: detail_penerimaan_barang id_detail_penerimaan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_penerimaan_barang ALTER COLUMN id_detail_penerimaan SET DEFAULT nextval('public.detail_penerimaan_barang_id_detail_penerimaan_seq'::regclass);


--
-- Name: log_aktivitas id_log; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_aktivitas ALTER COLUMN id_log SET DEFAULT nextval('public.log_aktivitas_id_log_seq'::regclass);


--
-- Name: penerimaan_barang id_penerimaan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penerimaan_barang ALTER COLUMN id_penerimaan SET DEFAULT nextval('public.penerimaan_barang_id_penerimaan_seq'::regclass);


--
-- Name: penyesuaian_stok id_penyesuaian; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penyesuaian_stok ALTER COLUMN id_penyesuaian SET DEFAULT nextval('public.penyesuaian_stok_id_penyesuaian_seq'::regclass);


--
-- Name: peringatan_sensor id_peringatan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.peringatan_sensor ALTER COLUMN id_peringatan SET DEFAULT nextval('public.peringatan_sensor_id_peringatan_seq'::regclass);


--
-- Name: permission id_permission; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permission ALTER COLUMN id_permission SET DEFAULT nextval('public.permission_id_permission_seq'::regclass);


--
-- Data for Name: ambang_sensor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ambang_sensor (id_ambang, id_sensor, nilai_minimum, nilai_maksimum, berlaku_mulai, berlaku_sampai, deleted_at, deleted_by) FROM stdin;
4	4	60.0000	90.0000	2026-11-04 21:56:00+00	2026-11-05 21:56:00+00	\N	\N
5	2	20.0000	90.0000	2026-11-04 22:19:00+00	2026-11-07 22:19:00+00	\N	\N
\.


--
-- Data for Name: detail_pembelian; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.detail_pembelian (id_detail_pembelian, id_pembelian, id_produk, jumlah, harga_satuan) FROM stdin;
3	3	1	1.00	12000.00
4	4	2	10.00	80000.00
5	4	1	10.00	100000.00
\.


--
-- Data for Name: detail_penerimaan_barang; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.detail_penerimaan_barang (id_detail_penerimaan, id_penerimaan, id_detail_pembelian, jumlah_diterima) FROM stdin;
3	3	3	1.00
4	4	4	9.00
5	4	5	10.00
6	5	4	1.00
\.


--
-- Data for Name: detail_penjualan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.detail_penjualan (id_detail_penjualan, id_penjualan, id_produk, jumlah, harga_satuan) FROM stdin;
1	1	2	1.00	90000.00
\.


--
-- Data for Name: gudang; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.gudang (id_gudang, nama_gudang, alamat, keterangan, deleted_at, deleted_by) FROM stdin;
1	Gudang Utama	Jakarta Timur	Pusat penyimpanan dan IoT monitoring	\N	\N
2	hhshshsaa	Batam	Dibatam	\N	\N
\.


--
-- Data for Name: hasil_prediksi; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.hasil_prediksi (id_hasil_prediksi, id_proses_prediksi, id_produk, tanggal_prediksi, jumlah_prediksi, batas_bawah, batas_atas) FROM stdin;
\.


--
-- Data for Name: jenis_sensor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.jenis_sensor (id_jenis_sensor, nama_jenis, satuan_ukur) FROM stdin;
3	Gas VOC	ppm
4	Getaran	mm/s
1	Suhu	°C
2	Kelembapan	%
31	Berat	kg
\.


--
-- Data for Name: kategori_produk; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.kategori_produk (id_kategori, nama_kategori, deleted_at, deleted_by) FROM stdin;
1	Bahan Pangan	\N	\N
2	Kemasan	\N	\N
32	Minuman	\N	\N
\.


--
-- Data for Name: log_aktivitas; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.log_aktivitas (id_log, id_pengguna, aksi, entitas, detail, alamat_ip, dibuat_pada, latitude, longitude) FROM stdin;
1	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-04 17:47:57.838835+00	\N	\N
2	1	RESET_PASSWORD	pengguna	Mereset password owner@iotumkm.local	172.25.0.1	2026-10-04 17:47:58.30676+00	\N	\N
3	2	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-04 17:47:58.468218+00	\N	\N
4	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-04 17:48:38.009136+00	\N	\N
5	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-04 17:49:49.581763+00	\N	\N
6	1	UPDATE	pengaturan_sistem	Memperbarui identitas dan preferensi aplikasi	172.25.0.1	2026-10-04 17:49:49.872216+00	\N	\N
7	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-04 17:51:43.271687+00	\N	\N
8	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 02:31:49.324809+00	\N	\N
9	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 02:43:16.989984+00	\N	\N
10	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 02:44:24.161278+00	\N	\N
11	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 03:07:34.981218+00	\N	\N
12	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 03:15:10.953404+00	\N	\N
13	1	CREATE	satuan	Menambah satuan QA Satuan 20261005	172.25.0.1	2026-10-05 03:15:11.392005+00	\N	\N
14	1	UPDATE	satuan	Memperbarui satuan QA Satuan 20261005 Edit	172.25.0.1	2026-10-05 03:15:11.424375+00	\N	\N
15	1	DELETE	satuan	Menghapus satuan QA Satuan 20261005 Edit	172.25.0.1	2026-10-05 03:15:11.45217+00	\N	\N
16	2	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 03:15:30.049314+00	\N	\N
17	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 03:21:10.554813+00	\N	\N
18	1	CREATE	supplier_produk	Menambahkan produk 2 ke supplier 1	172.25.0.1	2026-10-05 03:21:11.090792+00	\N	\N
19	1	DELETE	supplier_produk	Menghapus produk supplier 1	172.25.0.1	2026-10-05 03:21:11.127188+00	\N	\N
20	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 03:35:14.765928+00	\N	\N
25	2	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 03:35:17.514436+00	\N	\N
26	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 03:35:37.418338+00	\N	\N
30	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 03:35:49.628335+00	\N	\N
31	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 04:12:10.655599+00	\N	\N
32	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 04:19:41.759233+00	\N	\N
35	2	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 04:19:43.099189+00	\N	\N
36	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 04:20:05.500866+00	\N	\N
37	1	ADJUST	penyesuaian_stok	Mencatat ADJ-20261005-0003 untuk PRD-BB-002	172.25.0.1	2026-10-05 04:29:01.702446+00	\N	\N
38	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 04:44:15.689234+00	\N	\N
42	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 04:44:32.007062+00	\N	\N
44	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 15:31:07.219347+00	\N	\N
45	1	CREATE	pelanggan	Create PB	172.25.0.1	2026-10-05 15:47:33.470311+00	\N	\N
46	1	CREATE	pembelian	Membuat pembelian PO-20261005-0003	172.25.0.1	2026-10-05 15:48:04.955884+00	\N	\N
47	1	SUBMIT	pembelian	Mengirim pesanan PO-20261005-0003	172.25.0.1	2026-10-05 15:48:20.637391+00	\N	\N
48	1	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261005-0003 untuk PO-20261005-0003	172.25.0.1	2026-10-05 15:48:28.855633+00	\N	\N
49	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 17:05:13.086284+00	\N	\N
50	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 17:06:02.358726+00	\N	\N
57	2	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-05 17:06:02.815241+00	\N	\N
58	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-06 02:16:20.070697+00	\N	\N
59	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-06 02:31:27.701159+00	\N	\N
60	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-06 02:44:02.976955+00	\N	\N
61	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-06 03:17:00.884255+00	\N	\N
62	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-06 03:17:17.703691+00	\N	\N
63	1	DATABASE_BACKUP	database	Membuat backup postgresql untuk 1 tabel: kategori_produk	172.25.0.1	2026-10-06 03:17:17.931809+00	\N	\N
64	1	DATABASE_BACKUP	database	Membuat backup mysql untuk 1 tabel: kategori_produk	172.25.0.1	2026-10-06 03:17:18.327329+00	\N	\N
65	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-06 03:20:11.151234+00	\N	\N
66	1	UPDATE	pengaturan_sistem	Memperbarui identitas dan preferensi aplikasi	172.25.0.1	2026-10-06 03:20:11.3987+00	\N	\N
67	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-06 03:21:42.382755+00	\N	\N
68	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-06 03:21:42.953819+00	-6.200000	106.816666
69	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-06 14:42:52.750768+00	\N	\N
70	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-06 14:42:53.974988+00	\N	\N
71	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-06 14:42:54.034047+00	\N	\N
72	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-06 14:43:49.141009+00	\N	\N
73	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-06 14:53:05.178696+00	\N	\N
74	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-06 14:53:05.990705+00	\N	\N
75	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-06 14:53:06.009247+00	\N	\N
76	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-06 14:53:22.273214+00	\N	\N
77	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-10-06 14:53:41.152616+00	\N	\N
78	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-06 14:53:51.381653+00	\N	\N
79	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-06 14:54:15.296542+00	1.133532	104.032726
80	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-06 14:54:16.791222+00	1.133532	104.032726
81	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-06 14:54:16.897588+00	1.133532	104.032726
82	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-06 14:54:23.868878+00	1.133532	104.032726
83	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-10-06 15:05:51.540773+00	\N	\N
84	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-10-06 15:08:12.981024+00	\N	\N
85	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-10-06 15:08:17.751505+00	\N	\N
86	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-10-06 15:08:27.468764+00	\N	\N
87	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-10-06 15:09:01.323056+00	\N	\N
88	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-10-06 15:09:05.027+00	\N	\N
89	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-06 15:09:07.128219+00	\N	\N
90	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-10-06 15:09:10.441039+00	\N	\N
98	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-10-06 15:11:02.217195+00	\N	\N
91	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-06 15:09:13.480907+00	\N	\N
94	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-06 15:10:46.434299+00	\N	\N
100	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-06 15:11:05.375462+00	\N	\N
101	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-06 15:11:06.972578+00	\N	\N
102	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-10-06 15:12:19.320725+00	\N	\N
92	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-06 15:09:41.06758+00	\N	\N
95	1	VIEW	halaman	Membuka halaman /customers · Input: {"path":"/customers"}	172.25.0.1	2026-10-06 15:10:48.129346+00	\N	\N
96	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-06 15:10:54.767134+00	\N	\N
99	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-10-06 15:11:03.298158+00	\N	\N
93	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-10-06 15:09:43.70871+00	\N	\N
97	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-10-06 15:10:59.440865+00	\N	\N
103	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-06 15:31:02.09824+00	\N	\N
104	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-06 15:33:47.73238+00	\N	\N
105	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-06 15:34:53.16594+00	\N	\N
106	1	UPDATE	pengaturan_sistem	Memperbarui identitas dan preferensi aplikasi	172.25.0.1	2026-10-06 15:34:53.456149+00	\N	\N
107	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-10-06 15:37:46.320518+00	\N	\N
108	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-10-06 15:37:46.990512+00	\N	\N
109	1	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-10-06 15:38:07.959806+00	\N	\N
110	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-06 15:41:03.739206+00	\N	\N
111	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-06 15:41:05.162343+00	\N	\N
112	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-06 15:41:05.188284+00	\N	\N
113	1	VIEW	halaman	Membuka halaman /customers · Input: {"path":"/customers"}	172.25.0.1	2026-10-06 16:16:21.203278+00	\N	\N
114	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-06 16:16:23.150977+00	\N	\N
115	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-06 16:20:56.185892+00	1.133532	104.032726
116	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-06 16:20:56.231217+00	1.133532	104.032726
117	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-06 16:25:36.431298+00	\N	\N
118	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-06 16:25:36.502943+00	\N	\N
119	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-06 16:25:36.869868+00	1.133532	104.032726
120	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-06 16:25:36.889964+00	1.133532	104.032726
121	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-06 16:28:07.469733+00	\N	\N
122	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-06 16:28:07.515875+00	\N	\N
123	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-06 16:28:07.751828+00	1.133532	104.032726
124	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-06 16:28:07.799131+00	1.133532	104.032726
125	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-06 16:31:56.778518+00	\N	\N
126	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-06 16:34:43.41475+00	\N	\N
127	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-06 16:36:14.799319+00	\N	\N
128	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-06 16:36:14.875387+00	\N	\N
129	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-06 16:36:15.155641+00	1.133532	104.032726
130	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-06 16:36:15.207643+00	1.133532	104.032726
160	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-07 01:38:14.657316+00	1.123384	104.015620
161	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-07 01:38:15.74651+00	1.123384	104.015620
162	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-07 01:38:15.806379+00	1.123384	104.015620
163	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-07 01:39:23.274843+00	1.123384	104.015620
164	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-07 01:39:32.476258+00	1.123384	104.015620
165	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-10-07 01:39:36.884612+00	1.123384	104.015620
166	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-10-07 01:39:45.334539+00	1.123384	104.015620
167	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-07 01:39:47.788155+00	1.123384	104.015620
168	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-07 01:56:17.549834+00	1.123384	104.015620
169	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-07 01:56:17.60252+00	1.123384	104.015620
170	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-10-07 01:56:24.228401+00	1.123384	104.015620
171	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-07 01:56:25.495998+00	1.123384	104.015620
172	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-10-07 01:56:30.261539+00	1.123384	104.015620
173	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-07 01:56:34.087583+00	1.123384	104.015620
174	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-07 01:56:42.534781+00	1.123384	104.015620
175	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-10-07 01:56:45.11012+00	1.123384	104.015620
176	1	VIEW	halaman	Membuka halaman /customers · Input: {"path":"/customers"}	172.25.0.1	2026-10-07 01:57:12.665643+00	1.123384	104.015620
177	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-07 01:57:16.756404+00	1.123384	104.015620
178	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-10-07 01:57:18.158874+00	1.123384	104.015620
179	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-10-07 01:57:19.248211+00	1.123384	104.015620
180	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-10-07 01:57:20.199281+00	1.123384	104.015620
181	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-07 01:57:21.159263+00	1.123384	104.015620
182	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-07 01:57:23.576607+00	1.123384	104.015620
183	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-10-07 01:57:24.290548+00	1.123384	104.015620
184	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-07 01:57:26.453005+00	1.123384	104.015620
185	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-07 01:58:15.391724+00	1.123384	104.015620
186	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-07 02:51:39.724404+00	\N	\N
187	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-07 02:51:41.317392+00	\N	\N
188	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-07 02:51:41.337865+00	\N	\N
189	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-09 05:13:48.750343+00	\N	\N
190	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 05:13:49.755887+00	\N	\N
191	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 05:13:49.79461+00	\N	\N
192	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-09 05:14:01.131055+00	\N	\N
194	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 05:14:01.96689+00	1.136334	104.025690
193	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 05:14:01.965649+00	1.136334	104.025690
195	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 05:31:23.783222+00	\N	\N
196	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 05:31:41.796083+00	\N	\N
197	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 05:33:58.58147+00	\N	\N
198	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 05:33:58.809275+00	\N	\N
199	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 05:33:58.859148+00	1.136334	104.025690
200	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 05:33:58.940221+00	1.136334	104.025690
201	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 05:34:24.753654+00	\N	\N
202	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 05:34:55.176293+00	\N	\N
203	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 06:15:03.69326+00	1.136334	104.025690
204	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 06:15:03.815372+00	1.136334	104.025690
205	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 07:52:02.244201+00	\N	\N
206	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 07:52:02.369905+00	\N	\N
207	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 08:01:05.19279+00	\N	\N
208	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 08:01:05.409687+00	\N	\N
209	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-09 08:01:36.051505+00	\N	\N
210	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-10-09 08:01:37.691074+00	\N	\N
211	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-10-09 08:01:38.869717+00	\N	\N
212	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-10-09 08:01:39.955017+00	\N	\N
213	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-09 08:01:42.883077+00	\N	\N
214	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 08:19:51.036367+00	\N	\N
215	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 08:19:51.079848+00	\N	\N
216	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 08:42:08.446881+00	\N	\N
217	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 08:42:27.579313+00	\N	\N
218	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-09 08:43:21.458449+00	\N	\N
219	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-09 08:43:21.57806+00	\N	\N
220	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 08:43:21.665168+00	\N	\N
221	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 08:43:21.802996+00	\N	\N
222	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 08:43:25.180551+00	\N	\N
223	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-09 08:45:06.860053+00	\N	\N
224	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-09 08:45:06.902826+00	\N	\N
225	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 08:45:07.308131+00	\N	\N
226	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-09 08:45:07.306496+00	\N	\N
227	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 15:33:09.044843+00	\N	\N
228	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 15:37:47.687449+00	\N	\N
229	1	EXPORT	reports	Ekspor laporan inventory (CSV) sebanyak 2 baris	172.25.0.1	2026-10-09 15:37:48.682987+00	\N	\N
230	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 15:38:11.951847+00	\N	\N
231	1	EXPORT	reports	Ekspor laporan inventory (CSV) sebanyak 2 baris	172.25.0.1	2026-10-09 15:38:12.990558+00	\N	\N
232	1	EXPORT	reports	Ekspor laporan iot (XLSX) sebanyak 4 baris	172.25.0.1	2026-10-09 15:38:13.050796+00	\N	\N
233	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 15:40:31.429919+00	\N	\N
234	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 15:42:40.755277+00	\N	\N
235	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 15:43:17.599067+00	\N	\N
236	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 15:45:14.788341+00	\N	\N
237	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 15:58:06.326963+00	\N	\N
238	5	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 15:58:06.620142+00	\N	\N
239	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 16:01:08.084622+00	\N	\N
240	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 16:01:22.236312+00	\N	\N
241	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-09 16:01:31.510683+00	\N	\N
242	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-10 09:08:32.881135+00	\N	\N
243	1	LOGIN	auth	Berhasil masuk ke sistem	127.0.0.1	2026-10-10 09:10:31.842938+00	\N	\N
244	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-10 09:11:03.939992+00	\N	\N
245	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-10 09:39:19.223575+00	\N	\N
246	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 09:39:21.145839+00	\N	\N
247	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 09:39:21.184513+00	\N	\N
248	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 09:39:24.115411+00	\N	\N
249	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-10-10 09:39:25.394566+00	\N	\N
250	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-10-10 09:39:53.080536+00	\N	\N
251	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-10-10 09:39:55.765528+00	\N	\N
252	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-10 09:39:56.630107+00	\N	\N
259	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 09:40:25.194953+00	\N	\N
262	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-10-10 09:40:27.371551+00	\N	\N
265	1	VIEW	halaman	Membuka halaman /customers · Input: {"path":"/customers"}	172.25.0.1	2026-10-10 09:40:39.639553+00	\N	\N
266	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-10-10 09:40:43.749942+00	\N	\N
253	1	VIEW	halaman	Membuka halaman /customers · Input: {"path":"/customers"}	172.25.0.1	2026-10-10 09:39:57.770577+00	\N	\N
267	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 09:41:05.560686+00	\N	\N
254	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 09:40:01.149477+00	\N	\N
255	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-10-10 09:40:02.923905+00	\N	\N
256	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-10-10 09:40:20.484662+00	\N	\N
260	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-10-10 09:40:25.978996+00	\N	\N
261	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-10-10 09:40:26.622514+00	\N	\N
264	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 09:40:30.318952+00	\N	\N
268	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-10-10 09:41:32.173723+00	\N	\N
257	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 09:40:21.409328+00	\N	\N
258	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-10-10 09:40:22.237224+00	\N	\N
263	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-10 09:40:29.003701+00	\N	\N
269	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-10 09:51:56.223727+00	\N	\N
270	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-10 09:52:17.326474+00	\N	\N
271	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-10 09:52:55.56888+00	\N	\N
272	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-10 10:03:03.937666+00	\N	\N
273	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 10:03:04.910027+00	\N	\N
274	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:03:05.31537+00	\N	\N
275	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:03:05.368816+00	\N	\N
276	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:03:07.745362+00	\N	\N
277	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:03:07.77849+00	\N	\N
278	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-10-10 10:03:09.226444+00	\N	\N
279	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-10-10 10:03:09.263959+00	\N	\N
280	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 10:03:10.697855+00	\N	\N
281	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 10:03:10.745896+00	\N	\N
282	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 10:03:12.013613+00	\N	\N
283	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 10:03:12.04118+00	\N	\N
284	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-10-10 10:03:13.510198+00	\N	\N
285	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-10-10 10:03:13.542923+00	\N	\N
286	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 10:03:16.259014+00	\N	\N
287	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 10:03:16.298172+00	\N	\N
288	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 10:03:17.591692+00	\N	\N
289	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 10:03:17.671927+00	\N	\N
290	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:03:18.865471+00	\N	\N
291	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:03:18.90089+00	\N	\N
292	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:03:20.379428+00	\N	\N
293	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:03:20.418863+00	\N	\N
294	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:03:21.877385+00	\N	\N
295	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:03:21.913056+00	\N	\N
296	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 10:03:56.618028+00	\N	\N
297	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 10:03:56.737876+00	\N	\N
298	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:03:57.888077+00	\N	\N
299	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:03:57.927336+00	\N	\N
300	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:03:59.232763+00	\N	\N
301	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:03:59.267813+00	\N	\N
302	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-10-10 10:04:00.568844+00	\N	\N
303	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-10-10 10:04:00.601158+00	\N	\N
304	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 10:04:01.882085+00	\N	\N
305	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 10:04:01.92559+00	\N	\N
306	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 10:04:03.222411+00	\N	\N
307	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 10:04:03.260673+00	\N	\N
308	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-10-10 10:04:04.548035+00	\N	\N
309	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-10-10 10:04:04.579787+00	\N	\N
310	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 10:04:05.811312+00	\N	\N
311	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 10:04:05.853257+00	\N	\N
312	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 10:04:07.056181+00	\N	\N
313	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 10:04:07.12296+00	\N	\N
314	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:04:08.229564+00	\N	\N
315	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:04:08.259958+00	\N	\N
316	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:04:09.759086+00	\N	\N
317	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:04:09.797525+00	\N	\N
318	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:04:11.289686+00	\N	\N
319	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:04:11.318775+00	\N	\N
320	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:04:43.650337+00	\N	\N
321	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:04:43.69642+00	\N	\N
322	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-10-10 10:04:43.976595+00	\N	\N
323	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-10-10 10:04:43.990287+00	\N	\N
324	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 10:04:46.245773+00	\N	\N
327	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:04:47.453702+00	\N	\N
328	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:04:48.773428+00	\N	\N
332	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 10:04:51.415666+00	\N	\N
325	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 10:04:46.266228+00	\N	\N
326	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:04:47.418129+00	\N	\N
330	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-10-10 10:04:50.135343+00	\N	\N
337	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-10-10 10:04:55.601965+00	\N	\N
339	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 10:04:57.986201+00	\N	\N
341	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 10:04:59.383105+00	\N	\N
329	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:04:48.808545+00	\N	\N
331	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-10-10 10:04:50.174146+00	\N	\N
333	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 10:04:51.449823+00	\N	\N
334	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 10:04:52.645375+00	\N	\N
335	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 10:04:52.688403+00	\N	\N
336	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-10-10 10:04:55.570932+00	\N	\N
338	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 10:04:57.95669+00	\N	\N
340	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 10:04:59.321279+00	\N	\N
342	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:05:00.572+00	\N	\N
343	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:05:00.608654+00	\N	\N
344	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:05:02.001958+00	\N	\N
345	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:05:02.03222+00	\N	\N
346	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:05:03.446707+00	\N	\N
347	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:05:03.474331+00	\N	\N
348	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 10:05:36.61481+00	\N	\N
349	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 10:05:36.679101+00	\N	\N
350	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:05:37.869523+00	\N	\N
351	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:05:37.904915+00	\N	\N
352	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:05:39.269317+00	\N	\N
353	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:05:39.311376+00	\N	\N
354	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-10-10 10:05:40.544847+00	\N	\N
355	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-10-10 10:05:40.577975+00	\N	\N
356	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 10:05:41.801275+00	\N	\N
357	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 10:05:41.838856+00	\N	\N
358	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 10:05:43.035762+00	\N	\N
359	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 10:05:43.071549+00	\N	\N
360	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-10-10 10:05:44.329443+00	\N	\N
361	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-10-10 10:05:44.361225+00	\N	\N
362	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 10:05:45.615113+00	\N	\N
363	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 10:05:45.647982+00	\N	\N
364	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 10:05:46.911387+00	\N	\N
365	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 10:05:46.970972+00	\N	\N
366	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:05:48.100475+00	\N	\N
367	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:05:48.134214+00	\N	\N
368	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:05:49.838224+00	\N	\N
369	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:05:49.872076+00	\N	\N
370	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:05:51.345511+00	\N	\N
371	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:05:51.371568+00	\N	\N
372	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 10:06:20.096112+00	\N	\N
373	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 10:06:20.158322+00	\N	\N
374	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:06:21.357718+00	\N	\N
375	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:06:21.405964+00	\N	\N
376	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:06:22.67198+00	\N	\N
377	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:06:22.712354+00	\N	\N
378	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-10-10 10:06:23.967268+00	\N	\N
379	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-10-10 10:06:24.00095+00	\N	\N
380	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 10:06:25.243576+00	\N	\N
381	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 10:06:25.282502+00	\N	\N
382	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 10:06:26.485917+00	\N	\N
383	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 10:06:26.527927+00	\N	\N
384	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-10-10 10:06:27.801374+00	\N	\N
385	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-10-10 10:06:27.83534+00	\N	\N
386	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 10:06:29.081222+00	\N	\N
387	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 10:06:29.118689+00	\N	\N
388	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 10:06:30.282343+00	\N	\N
389	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 10:06:30.350848+00	\N	\N
390	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:06:31.434283+00	\N	\N
391	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:06:31.4658+00	\N	\N
392	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:06:33.54233+00	\N	\N
393	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-10 10:06:33.577857+00	\N	\N
394	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:06:35.067892+00	\N	\N
395	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-10 10:06:35.096712+00	\N	\N
396	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-10-10 10:14:33.348721+00	\N	\N
397	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-10-10 10:14:33.363258+00	\N	\N
398	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 10:14:39.949596+00	\N	\N
399	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 10:14:49.250157+00	\N	\N
400	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 10:14:49.28705+00	\N	\N
410	1	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-10-10 10:17:25.898173+00	\N	\N
411	1	VIEW	halaman	Membuka halaman /analytics/restock · Input: {"path":"/analytics/restock"}	172.25.0.1	2026-10-10 10:17:28.893054+00	\N	\N
413	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 10:17:37.594558+00	\N	\N
414	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-10-10 10:18:51.9777+00	\N	\N
416	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-10-10 10:19:22.509829+00	\N	\N
418	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-10 10:19:43.959339+00	\N	\N
419	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 10:20:15.105409+00	\N	\N
401	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 10:15:35.533196+00	\N	\N
402	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-10-10 10:16:20.367112+00	\N	\N
406	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-10-10 10:17:01.942134+00	\N	\N
409	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-10-10 10:17:10.937631+00	\N	\N
420	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-10-10 10:20:35.98061+00	\N	\N
403	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-10-10 10:16:32.909623+00	\N	\N
405	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-10-10 10:16:58.340462+00	\N	\N
404	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-10-10 10:16:54.545119+00	\N	\N
407	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-10-10 10:17:04.811169+00	\N	\N
408	1	VIEW	halaman	Membuka halaman /analytics · Input: {"path":"/analytics"}	172.25.0.1	2026-10-10 10:17:08.388267+00	\N	\N
412	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-10-10 10:17:33.886592+00	\N	\N
415	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-10-10 10:19:10.582909+00	\N	\N
417	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-10-10 10:19:25.859109+00	\N	\N
421	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-10-10 10:20:43.161538+00	\N	\N
422	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-10 13:40:03.856435+00	\N	\N
423	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 13:40:05.339168+00	\N	\N
424	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 13:40:05.371815+00	\N	\N
425	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 13:40:05.900345+00	\N	\N
426	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 13:40:05.94725+00	\N	\N
427	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 13:40:07.38775+00	\N	\N
428	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 13:40:07.408231+00	\N	\N
429	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-10-10 13:40:08.99665+00	\N	\N
430	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-10-10 13:40:09.035708+00	\N	\N
431	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:40:11.609266+00	\N	\N
432	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:40:11.628747+00	\N	\N
433	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-10-10 13:40:12.693648+00	\N	\N
434	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-10-10 13:40:12.712491+00	\N	\N
435	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-10-10 13:40:13.996212+00	\N	\N
436	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-10-10 13:40:14.01875+00	\N	\N
437	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-10-10 13:40:15.246473+00	\N	\N
438	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-10-10 13:40:15.268883+00	\N	\N
439	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-10-10 13:40:16.498101+00	\N	\N
440	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-10-10 13:40:16.517291+00	\N	\N
441	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-10 13:40:18.107367+00	\N	\N
442	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-10 13:40:18.135508+00	\N	\N
443	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 13:40:19.448449+00	\N	\N
444	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 13:40:19.496349+00	\N	\N
445	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:40:20.484212+00	\N	\N
446	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:40:20.507982+00	\N	\N
447	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 13:40:21.65716+00	\N	\N
448	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 13:40:21.676103+00	\N	\N
449	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-10 13:40:22.872558+00	\N	\N
450	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-10 13:40:22.903642+00	\N	\N
451	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-10 13:41:07.788366+00	\N	\N
452	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:41:08.769415+00	\N	\N
453	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:41:08.789742+00	\N	\N
454	1	EXPORT	reports	Export laporan purchases (PDF) sebanyak 1 baris	172.25.0.1	2026-10-10 13:41:09.609538+00	\N	\N
455	1	PRINT	reports	Print laporan purchases (PDF) sebanyak 1 baris	172.25.0.1	2026-10-10 13:41:10.840248+00	\N	\N
456	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-10-10 13:41:15.828512+00	\N	\N
457	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-10-10 13:41:15.886262+00	\N	\N
458	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-10 13:41:45.31402+00	\N	\N
459	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:41:46.312016+00	\N	\N
460	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:41:46.334341+00	\N	\N
461	1	EXPORT	reports	Export laporan purchases (PDF) sebanyak 1 baris	172.25.0.1	2026-10-10 13:41:47.13208+00	\N	\N
462	1	PRINT	reports	Print laporan purchases (PDF) sebanyak 1 baris	172.25.0.1	2026-10-10 13:41:47.704045+00	\N	\N
463	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-10 13:42:02.808526+00	\N	\N
464	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:42:03.690066+00	\N	\N
465	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:42:03.710858+00	\N	\N
466	1	PRINT	reports	Print laporan purchases (PDF) sebanyak 1 baris	172.25.0.1	2026-10-10 13:42:04.458946+00	\N	\N
467	1	EXPORT	reports	Export laporan purchases (PDF) sebanyak 1 baris	172.25.0.1	2026-10-10 13:42:04.662985+00	\N	\N
468	1	PRINT	reports	Print laporan purchases (PDF) sebanyak 1 baris	172.25.0.1	2026-10-10 13:42:05.22279+00	\N	\N
473	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 13:42:33.783273+00	\N	\N
469	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-10 13:42:31.805889+00	\N	\N
470	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 13:42:32.594782+00	\N	\N
471	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-10 13:42:32.612296+00	\N	\N
472	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 13:42:33.763768+00	\N	\N
475	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-10-10 13:42:35.088026+00	\N	\N
477	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:42:36.244632+00	\N	\N
478	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-10-10 13:42:37.432574+00	\N	\N
481	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-10-10 13:42:38.649321+00	\N	\N
483	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-10-10 13:42:39.96239+00	\N	\N
484	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-10-10 13:42:41.155067+00	\N	\N
486	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-10 13:42:42.322354+00	\N	\N
489	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 13:42:43.302075+00	\N	\N
492	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 13:42:45.429034+00	\N	\N
496	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 13:42:47.61202+00	\N	\N
498	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:42:48.868319+00	\N	\N
499	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:42:48.890254+00	\N	\N
501	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-10 13:42:49.978517+00	\N	\N
474	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-10-10 13:42:35.06216+00	\N	\N
487	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-10 13:42:42.362753+00	\N	\N
491	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:42:44.314772+00	\N	\N
493	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 13:42:45.44865+00	\N	\N
500	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-10 13:42:49.950246+00	\N	\N
504	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 13:51:23.988426+00	\N	\N
506	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-10-10 13:51:33.724023+00	\N	\N
507	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 13:51:37.547539+00	\N	\N
476	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:42:36.221685+00	\N	\N
479	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-10-10 13:42:37.459505+00	\N	\N
480	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-10-10 13:42:38.633992+00	\N	\N
482	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-10-10 13:42:39.941771+00	\N	\N
485	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-10-10 13:42:41.174693+00	\N	\N
488	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-10 13:42:43.264254+00	\N	\N
495	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-10 13:42:46.681014+00	\N	\N
503	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-10-10 13:45:47.384734+00	\N	\N
490	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-10 13:42:44.293013+00	\N	\N
494	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-10 13:42:46.643668+00	\N	\N
497	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-10 13:42:47.632028+00	\N	\N
502	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-10-10 13:45:47.348166+00	\N	\N
505	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-10-10 13:51:27.985887+00	\N	\N
508	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-10 14:10:30.817065+00	\N	\N
509	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:10:32.539824+00	\N	\N
510	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:10:32.671558+00	\N	\N
511	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:11:15.52785+00	\N	\N
512	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:11:15.597845+00	\N	\N
513	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:11:55.280228+00	\N	\N
514	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:11:55.311939+00	\N	\N
515	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:12:09.356783+00	\N	\N
516	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:12:09.512843+00	\N	\N
517	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:12:10.981176+00	\N	\N
518	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:12:11.065364+00	\N	\N
519	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:12:18.062354+00	\N	\N
520	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:12:18.206227+00	\N	\N
521	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:13:04.139972+00	\N	\N
522	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:13:04.219167+00	\N	\N
523	2	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"owner@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-10 14:13:27.023273+00	\N	\N
524	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:13:27.815339+00	\N	\N
525	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:13:27.855038+00	\N	\N
526	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:13:57.965566+00	\N	\N
527	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:13:58.091064+00	\N	\N
528	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:14:42.954633+00	\N	\N
529	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:14:43.083445+00	\N	\N
530	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:14:43.137597+00	\N	\N
531	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:14:43.174873+00	\N	\N
532	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:14:43.641639+00	\N	\N
533	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:14:43.725425+00	\N	\N
534	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:14:54.954298+00	\N	\N
535	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:14:55.06872+00	\N	\N
536	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:16:03.946936+00	\N	\N
537	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-10 14:16:03.960397+00	\N	\N
538	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-11 17:49:55.093143+00	\N	\N
539	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-11 17:49:56.511209+00	\N	\N
540	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-11 17:49:56.573219+00	\N	\N
541	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-22 04:36:21.423917+00	\N	\N
542	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-22 04:36:22.496696+00	\N	\N
543	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-22 04:36:22.521742+00	\N	\N
544	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-22 04:36:25.26331+00	\N	\N
545	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-22 04:36:33.211026+00	\N	\N
546	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-10-22 04:36:34.892597+00	\N	\N
547	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-10-22 04:36:36.900176+00	\N	\N
548	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-10-22 04:37:11.543249+00	\N	\N
549	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-10-22 04:37:12.489438+00	\N	\N
550	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-10-22 04:38:14.755726+00	\N	\N
551	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-10-22 04:38:15.19063+00	\N	\N
552	1	EXPORT	reports	Export laporan iot (CSV) sebanyak 4 baris	172.25.0.1	2026-10-22 04:38:23.281815+00	\N	\N
553	1	EXPORT	reports	Export laporan iot (PDF) sebanyak 4 baris	172.25.0.1	2026-10-22 04:38:25.774545+00	\N	\N
554	1	PRINT	reports	Print laporan iot (PDF) sebanyak 4 baris	172.25.0.1	2026-10-22 04:38:56.665605+00	\N	\N
555	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-10-22 04:39:09.35479+00	\N	\N
556	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-22 04:39:36.799276+00	\N	\N
557	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-10-22 04:39:39.999273+00	\N	\N
558	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-10-22 04:40:06.673385+00	\N	\N
559	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-10-22 04:40:09.43133+00	\N	\N
560	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-10-22 04:40:13.411312+00	\N	\N
561	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-22 04:40:45.403667+00	\N	\N
562	1	VIEW	halaman	Membuka halaman /customers · Input: {"path":"/customers"}	172.25.0.1	2026-10-22 04:40:52.079336+00	\N	\N
563	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-22 04:40:57.455541+00	\N	\N
564	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-22 04:45:31.589155+00	\N	\N
565	1	UPDATE	pengaturan_sistem	Memperbarui identitas dan preferensi aplikasi	172.25.0.1	2026-10-22 04:45:31.970202+00	\N	\N
566	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-22 04:47:18.776795+00	\N	\N
567	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-22 04:47:18.813555+00	\N	\N
568	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-22 04:47:23.445142+00	\N	\N
569	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-22 04:47:28.387278+00	\N	\N
570	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-22 04:47:29.388341+00	\N	\N
571	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-10-22 04:47:30.743126+00	\N	\N
572	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-10-22 04:47:31.609779+00	\N	\N
573	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-10-22 04:47:32.493475+00	\N	\N
574	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-10-22 04:47:35.710206+00	\N	\N
575	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-10-22 04:47:38.372137+00	\N	\N
576	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-10-22 04:47:39.97931+00	\N	\N
577	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-22 04:47:41.206656+00	\N	\N
578	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-22 04:47:56.735046+00	\N	\N
579	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-10-22 04:48:22.117767+00	\N	\N
580	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-10-22 04:48:23.273577+00	\N	\N
581	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-22 04:48:26.001111+00	\N	\N
582	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-22 04:48:26.616136+00	\N	\N
583	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-10-22 04:48:36.19408+00	\N	\N
584	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-22 04:48:37.071054+00	\N	\N
585	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-22 04:48:37.137105+00	\N	\N
586	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-10-22 04:48:47.406426+00	1.136270	104.025618
587	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-10-22 04:48:48.023127+00	1.136270	104.025618
588	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-10-22 04:48:49.727888+00	1.136270	104.025618
589	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-22 04:52:47.929247+00	\N	\N
590	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-22 04:53:04.98649+00	\N	\N
591	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-10-22 04:53:04.987402+00	1.136270	104.025618
592	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-22 04:53:05.060777+00	\N	\N
593	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-10-22 04:53:05.096098+00	1.136270	104.025618
594	1	VIEW	halaman	Membuka halaman /profile · Input: {"path":"/profile"}	172.25.0.1	2026-10-22 04:53:33.605321+00	\N	\N
595	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-10-22 04:53:57.61277+00	\N	\N
596	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-10-22 04:54:36.677713+00	\N	\N
597	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-10-22 04:55:02.24403+00	\N	\N
598	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-10-22 04:55:04.260552+00	\N	\N
599	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-10-22 04:55:27.546042+00	\N	\N
600	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-10-22 04:55:33.562967+00	\N	\N
601	1	VIEW	halaman	Membuka halaman /analytics · Input: {"path":"/analytics"}	172.25.0.1	2026-10-22 04:55:38.801289+00	\N	\N
602	1	VIEW	halaman	Membuka halaman /analytics/models · Input: {"path":"/analytics/models"}	172.25.0.1	2026-10-22 04:55:40.263754+00	\N	\N
603	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-10-22 04:55:43.001017+00	\N	\N
604	1	VIEW	halaman	Membuka halaman /analytics/models · Input: {"path":"/analytics/models"}	172.25.0.1	2026-10-22 04:55:43.840033+00	\N	\N
605	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-10-22 04:56:03.054954+00	\N	\N
606	1	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-10-22 04:56:13.257265+00	\N	\N
607	1	VIEW	halaman	Membuka halaman /analytics/restock · Input: {"path":"/analytics/restock"}	172.25.0.1	2026-10-22 04:56:15.233011+00	\N	\N
608	1	VIEW	halaman	Membuka halaman /analytics · Input: {"path":"/analytics"}	172.25.0.1	2026-10-22 04:56:16.415751+00	\N	\N
609	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-10-22 04:56:19.539062+00	\N	\N
610	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-10-22 04:56:22.284789+00	\N	\N
611	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-10-22 04:56:30.831753+00	\N	\N
612	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-10-22 04:56:42.395756+00	\N	\N
613	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-10-22 04:56:44.738494+00	\N	\N
614	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-10-22 04:56:46.946256+00	\N	\N
615	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-10-22 04:56:48.366806+00	\N	\N
616	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-10-22 04:56:49.775611+00	\N	\N
619	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-10-22 04:56:58.734906+00	\N	\N
622	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-10-22 04:57:20.99197+00	\N	\N
625	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-10-22 04:57:50.178715+00	\N	\N
626	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-10-22 04:58:02.07788+00	\N	\N
629	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-10-22 04:58:07.033331+00	\N	\N
617	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-10-22 04:56:52.298156+00	\N	\N
621	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-10-22 04:57:19.282613+00	\N	\N
623	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-10-22 04:57:36.047061+00	\N	\N
632	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-22 05:00:00.854759+00	\N	\N
618	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-10-22 04:56:56.385269+00	\N	\N
620	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-10-22 04:57:02.260327+00	\N	\N
627	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-10-22 04:58:03.933588+00	\N	\N
630	1	VIEW	halaman	Membuka halaman /customers · Input: {"path":"/customers"}	172.25.0.1	2026-10-22 04:58:08.132948+00	\N	\N
635	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-10-22 05:00:01.954659+00	1.136270	104.025618
624	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-10-22 04:57:37.77836+00	\N	\N
628	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-10-22 04:58:05.638733+00	\N	\N
631	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-22 04:58:10.013432+00	\N	\N
633	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-10-22 05:00:00.861045+00	\N	\N
634	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-10-22 05:00:01.883456+00	1.136270	104.025618
636	1	VIEW	halaman	Membuka halaman /profile · Input: {"path":"/profile"}	172.25.0.1	2026-10-22 05:01:46.971544+00	\N	\N
637	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-10-22 05:04:20.209214+00	\N	\N
638	1	UPDATE_PROFILE	pengguna	Memperbarui profil akun sendiri	172.25.0.1	2026-10-22 05:04:20.699767+00	\N	\N
639	1	VIEW	halaman	Membuka halaman /profile · Input: {"path":"/profile"}	172.25.0.1	2026-10-22 05:04:28.747964+00	\N	\N
640	1	VIEW	halaman	Membuka halaman /profile · Input: {"path":"/profile"}	172.25.0.1	2026-10-22 05:04:28.796703+00	\N	\N
641	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-10-22 05:04:30.07094+00	1.136270	104.025618
642	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-02 03:01:08.823053+00	1.136365	104.025775
643	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 03:01:10.142283+00	1.136365	104.025775
644	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 03:01:10.176161+00	1.136365	104.025775
645	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-02 03:01:13.745942+00	1.136365	104.025775
646	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-02 03:08:26.312555+00	1.136365	104.025775
647	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-02 03:08:26.419851+00	1.136365	104.025775
648	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 03:08:29.922254+00	1.136365	104.025775
649	1	UPLOAD	pengaturan_sistem	Mengganti logo aplikasi	172.25.0.1	2026-11-02 03:08:47.490244+00	1.136365	104.025775
650	1	UPLOAD	pengaturan_sistem	Mengganti favicon aplikasi	172.25.0.1	2026-11-02 03:08:52.819009+00	1.136365	104.025775
651	1	UPDATE	pengaturan_sistem	Memperbarui identitas dan preferensi aplikasi · Input: {"site_name":"Sistem Manajemen Rantai Pasok UMKM","site_short_name":"SIMPAS UMKM","site_tagline":"Kendali stok, sensor, dan keputusan usaha dalam satu sistem.","support_email":"admin@iotumkm.local","timezone":"Asia/Jakarta","manager_name":"","company_address":"","contact_phone":"","logo_url":"/uploads/logo-43cea468321f41a3a956e82da418e2c7.png","favicon_url":"/uploads/favicon-b6e998e7828f49f9bd5f2ec8c9ed36a5.png","notification_email_enabled":"true","notify_low_stock":"true","notify_iot_alerts":"true","daily_digest":"false","security_session_minutes":"480","security_min_password_length":"[DIRAHASIAKAN]","security_location_audit":"true","iot_stock_tolerance_percent":"5","iot_stock_critical_percent":"10","iot_device_offline_minutes":"5","iot_validation_temperature_min":"-100","iot_validation_temperature_max":"150","iot_validation_humidity_min":"0","iot_validation_humidity_max":"100","iot_validation_weight_min":"0","iot_validation_weight_max":"1000000"}	172.25.0.1	2026-11-02 03:08:54.818588+00	1.136365	104.025775
652	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 03:36:19.809039+00	1.136365	104.025775
653	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 03:36:19.948549+00	1.136365	104.025775
654	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 03:36:21.700618+00	1.136365	104.025775
655	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-02 03:36:26.929174+00	1.136365	104.025775
656	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-11-02 03:36:30.219323+00	1.136365	104.025775
657	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-11-02 03:36:31.600771+00	1.136365	104.025775
658	1	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-02 08:04:11.01332+00	1.136365	104.025775
659	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-02 08:23:12.726787+00	\N	\N
660	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 08:23:14.133421+00	\N	\N
661	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 08:23:14.262459+00	\N	\N
662	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 08:23:18.417276+00	\N	\N
663	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 08:28:01.964806+00	\N	\N
664	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 08:28:02.001887+00	\N	\N
665	1	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-02 08:28:17.766965+00	\N	\N
666	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-02 08:34:10.26415+00	\N	\N
667	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 08:34:11.737333+00	\N	\N
668	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 08:34:11.763407+00	\N	\N
669	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 08:34:16.398496+00	\N	\N
670	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-02 08:34:19.074489+00	\N	\N
671	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-11-02 08:35:15.223025+00	\N	\N
672	1	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-11-02 08:36:08.157169+00	\N	\N
673	2	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-11-02 08:36:08.507246+00	\N	\N
674	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-02 08:36:08.897187+00	\N	\N
675	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-02 08:36:08.973042+00	\N	\N
676	3	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-11-02 08:36:08.829863+00	\N	\N
677	4	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-11-02 08:36:09.030869+00	\N	\N
678	5	LOGIN	auth	Berhasil masuk ke sistem	172.25.0.1	2026-11-02 08:36:09.184764+00	\N	\N
679	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-02 08:37:12.142335+00	\N	\N
680	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-02 08:37:12.168555+00	\N	\N
681	1	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-02 08:37:15.25566+00	\N	\N
682	3	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"purchasing@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-02 08:38:53.547612+00	\N	\N
683	3	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 08:38:54.539492+00	\N	\N
690	3	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-02 08:39:19.607503+00	\N	\N
699	2	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"owner@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-02 08:39:33.675936+00	\N	\N
703	2	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"owner@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-02 08:40:06.859992+00	\N	\N
710	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:40:27.57965+00	\N	\N
684	3	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 08:38:54.57497+00	\N	\N
685	3	VIEW	halaman	Membuka halaman /analytics · Input: {"path":"/analytics"}	172.25.0.1	2026-11-02 08:39:12.346071+00	\N	\N
686	3	VIEW	halaman	Membuka halaman /analytics/models · Input: {"path":"/analytics/models"}	172.25.0.1	2026-11-02 08:39:14.420908+00	\N	\N
687	3	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-02 08:39:15.159179+00	\N	\N
688	3	VIEW	halaman	Membuka halaman /analytics/models · Input: {"path":"/analytics/models"}	172.25.0.1	2026-11-02 08:39:16.667686+00	\N	\N
689	3	VIEW	halaman	Membuka halaman /analytics · Input: {"path":"/analytics"}	172.25.0.1	2026-11-02 08:39:18.31773+00	\N	\N
691	3	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-11-02 08:39:20.233735+00	\N	\N
692	3	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-02 08:39:20.914127+00	\N	\N
694	3	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-11-02 08:39:23.383358+00	\N	\N
696	3	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-02 08:39:25.975327+00	\N	\N
697	3	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-11-02 08:39:26.752325+00	\N	\N
700	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 08:39:34.52561+00	\N	\N
702	2	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-02 08:39:39.771987+00	\N	\N
704	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 08:40:07.766349+00	\N	\N
705	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 08:40:07.90865+00	\N	\N
693	3	VIEW	halaman	Membuka halaman /analytics/restock · Input: {"path":"/analytics/restock"}	172.25.0.1	2026-11-02 08:39:21.639107+00	\N	\N
695	3	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-02 08:39:24.143769+00	\N	\N
698	3	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-02 08:39:28.928268+00	\N	\N
701	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 08:39:34.566728+00	\N	\N
706	2	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-02 08:40:10.008515+00	\N	\N
707	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-02 08:40:12.494445+00	\N	\N
708	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 08:40:13.33512+00	\N	\N
709	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 08:40:13.374034+00	\N	\N
711	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-02 08:43:43.678705+00	\N	\N
712	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-02 08:44:39.675345+00	\N	\N
713	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-02 08:44:39.694259+00	\N	\N
714	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-02 08:44:54.163951+00	\N	\N
715	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-02 08:44:54.289229+00	\N	\N
716	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-02 08:45:13.098523+00	\N	\N
717	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-02 08:45:13.100711+00	\N	\N
718	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-02 08:45:28.576997+00	\N	\N
719	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-02 08:45:28.581767+00	\N	\N
720	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-02 08:47:36.951799+00	\N	\N
721	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-02 08:47:37.027447+00	\N	\N
722	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-02 08:47:42.413808+00	\N	\N
723	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 08:48:19.70859+00	\N	\N
724	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:21.282819+00	\N	\N
725	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:36.997396+00	\N	\N
726	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:37.063325+00	\N	\N
727	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:38.295477+00	\N	\N
728	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:38.341884+00	\N	\N
729	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:39.115168+00	\N	\N
730	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:39.158573+00	\N	\N
731	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:39.939451+00	\N	\N
732	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:39.984116+00	\N	\N
733	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:40.617172+00	\N	\N
734	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:40.691+00	\N	\N
735	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:41.357738+00	\N	\N
736	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:41.391171+00	\N	\N
737	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:41.932236+00	\N	\N
738	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:41.959455+00	\N	\N
739	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:42.759277+00	\N	\N
740	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:42.797094+00	\N	\N
741	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:43.492451+00	\N	\N
742	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:43.543324+00	\N	\N
743	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:43.929202+00	\N	\N
744	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:44.005321+00	\N	\N
745	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:44.443549+00	\N	\N
746	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:44.493532+00	\N	\N
747	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:44.938899+00	\N	\N
748	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:44.993258+00	\N	\N
749	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:46.063569+00	\N	\N
750	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:46.125139+00	\N	\N
751	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:46.93189+00	\N	\N
752	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:46.985479+00	\N	\N
753	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:47.703564+00	\N	\N
754	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:48:47.746946+00	\N	\N
755	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 08:49:14.823147+00	\N	\N
756	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:50:32.882995+00	\N	\N
757	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-11-02 08:51:28.879613+00	\N	\N
758	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 08:51:34.93655+00	\N	\N
759	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 08:52:01.685163+00	\N	\N
760	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 08:52:01.736264+00	\N	\N
761	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 08:52:40.184234+00	\N	\N
762	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 08:52:40.260895+00	\N	\N
765	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-02 08:54:53.556477+00	\N	\N
767	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-02 08:55:55.659749+00	\N	\N
769	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-02 08:56:46.342342+00	\N	\N
771	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-02 08:56:50.97215+00	\N	\N
772	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:56:52.298058+00	\N	\N
776	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 08:58:12.034079+00	\N	\N
779	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:58:14.980381+00	\N	\N
783	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 09:02:38.285857+00	\N	\N
763	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-02 08:53:27.29202+00	\N	\N
768	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 08:55:58.765507+00	\N	\N
764	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-02 08:54:53.531558+00	\N	\N
775	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-02 08:58:10.942172+00	\N	\N
778	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-02 08:58:14.334219+00	\N	\N
781	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:59:10.778627+00	\N	\N
766	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-02 08:55:55.614314+00	\N	\N
770	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-02 08:56:46.769894+00	\N	\N
773	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-02 08:56:53.138395+00	\N	\N
774	1	UPDATE	pengguna	Memperbarui pengguna superamdin@iotumkm.local · Input: {"nama":"Superadmin SIMPAS","email":"superamdin@iotumkm.local","id_role":6,"status_aktif":true}	172.25.0.1	2026-11-02 08:57:07.011878+00	\N	\N
777	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-02 08:58:13.271233+00	\N	\N
780	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 08:59:10.688171+00	\N	\N
782	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 09:02:38.17877+00	\N	\N
784	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 09:02:41.006178+00	\N	\N
785	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 09:02:41.06457+00	\N	\N
786	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 09:02:42.889442+00	\N	\N
787	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 09:02:42.907764+00	\N	\N
815	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-02 09:56:08.563775+00	\N	\N
816	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-02 09:56:08.617152+00	\N	\N
817	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-02 09:57:14.841391+00	\N	\N
818	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-02 09:57:39.023663+00	\N	\N
819	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 09:57:43.227826+00	\N	\N
820	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 10:00:21.194848+00	\N	\N
821	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-02 10:00:21.222558+00	\N	\N
853	6	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"staff@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-03 15:22:22.186379+00	\N	\N
854	6	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 15:22:23.237082+00	\N	\N
855	6	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 15:22:23.295079+00	\N	\N
856	6	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-03 15:22:29.479003+00	\N	\N
857	6	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-03 15:22:36.150273+00	\N	\N
858	6	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-03 15:23:38.601081+00	\N	\N
859	6	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"staff@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-03 15:42:24.636365+00	\N	\N
860	6	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 15:42:25.793551+00	\N	\N
861	6	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 15:42:25.900588+00	\N	\N
862	6	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-03 15:42:28.807802+00	\N	\N
863	6	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-03 15:42:59.489155+00	\N	\N
864	6	DATABASE_BACKUP	database	Membuat backup mysql untuk 33 tabel: ambang_sensor, detail_pembelian, detail_penerimaan_barang, detail_penjualan, gudang, hasil_prediksi, jenis_sensor, kategori_produk, log_aktivitas, log_ingest_iot, model_prediksi, pelanggan, pembacaan_sensor, pembelian, penerimaan_barang, pengaturan_sistem, pengguna, penjualan, penyesuaian_stok, perangkat_iot, pergerakan_stok, peringatan_sensor, permission, produk, proses_prediksi, rekomendasi_restok, riwayat_backup_database, role, role_permission, satuan, sensor, supplier, supplier_produk · Input: {"format":"mysql","tables":["ambang_sensor","detail_pembelian","detail_penerimaan_barang","detail_penjualan","gudang","hasil_prediksi","jenis_sensor","kategori_produk","log_aktivitas","log_ingest_iot","model_prediksi","pelanggan","pembacaan_sensor","pembelian","penerimaan_barang","pengaturan_sistem","pengguna","penjualan","penyesuaian_stok","perangkat_iot","pergerakan_stok","peringatan_sensor","permission","produk","proses_prediksi","rekomendasi_restok","riwayat_backup_database","role","role_permission","satuan","sensor","supplier","supplier_produk"]}	172.25.0.1	2026-11-03 15:43:06.122366+00	\N	\N
865	6	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-03 15:43:18.440541+00	\N	\N
866	6	UPDATE	pengaturan_sistem	Memperbarui identitas dan preferensi aplikasi · Input: {"site_name":"Sistem ","site_short_name":"SIMPAS UMKM","site_tagline":"Kendali stok, sensor, dan keputusan usaha dalam satu sistem.","support_email":"admin@iotumkm.local","timezone":"Asia/Jakarta","manager_name":"","company_address":"","contact_phone":"","logo_url":"/uploads/logo-43cea468321f41a3a956e82da418e2c7.png","favicon_url":"/uploads/favicon-b6e998e7828f49f9bd5f2ec8c9ed36a5.png","notification_email_enabled":"true","notify_low_stock":"true","notify_iot_alerts":"true","daily_digest":"false","security_session_minutes":"480","security_min_password_length":"[DIRAHASIAKAN]","security_location_audit":"true","iot_stock_tolerance_percent":"5","iot_stock_critical_percent":"10","iot_device_offline_minutes":"5","iot_validation_temperature_min":"-100","iot_validation_temperature_max":"150","iot_validation_humidity_min":"0","iot_validation_humidity_max":"100","iot_validation_weight_min":"0","iot_validation_weight_max":"1000000"}	172.25.0.1	2026-11-03 15:43:22.93674+00	\N	\N
867	6	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-03 15:43:26.115439+00	\N	\N
868	6	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-03 15:43:26.169458+00	\N	\N
869	6	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-03 15:43:28.333164+00	\N	\N
870	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-03 16:01:20.483914+00	\N	\N
871	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 16:01:21.3688+00	\N	\N
872	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 16:01:21.409581+00	\N	\N
873	1	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-03 16:01:29.331419+00	\N	\N
874	6	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"staff@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-03 16:01:34.219063+00	\N	\N
875	6	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 16:01:34.894069+00	\N	\N
876	6	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 16:01:34.963788+00	\N	\N
877	6	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-03 16:01:38.868936+00	\N	\N
878	6	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"staff@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-03 16:01:41.527655+00	\N	\N
879	6	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 16:01:42.199588+00	\N	\N
883	6	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-03 16:03:39.529134+00	\N	\N
880	6	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 16:01:42.270597+00	\N	\N
881	6	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-03 16:01:45.119235+00	\N	\N
882	6	UPDATE	role	Memperbarui hak akses ADMIN · Input: {"deskripsi":"Hak akses standar untuk Admin","permissions":["dashboard.read","inventory.read","inventory.update","purchases.read","purchases.update","sales.read","iot.read","iot.update","analytics.read","analytics.update","reports.read","master.read","master.update","purchases.create","purchases.submit","purchases.cancel","receipts.read","receipts.create","inventory.adjust","categories.deleted.read","warehouses.deleted.restore","sales.create","sales.update","sales.complete","sales.cancel","iot.devices.deleted.read","iot.sensors.deleted.read","iot.thresholds.deleted.read","users.reset_password","settings.update","users.read","users.update","logs.read"]}	172.25.0.1	2026-11-03 16:03:33.607512+00	\N	\N
884	6	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-03 16:03:39.598946+00	\N	\N
885	6	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 16:10:51.417307+00	\N	\N
886	6	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 16:10:53.360872+00	\N	\N
887	6	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-03 16:10:55.964349+00	\N	\N
888	6	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-03 16:10:56.045587+00	\N	\N
889	6	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 16:20:31.243881+00	\N	\N
890	6	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 16:20:37.107861+00	\N	\N
891	6	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-03 16:20:39.010416+00	\N	\N
892	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-03 16:20:41.663318+00	\N	\N
893	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 16:20:42.365031+00	\N	\N
894	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-03 16:20:44.896976+00	\N	\N
895	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-03 16:20:45.080747+00	\N	\N
896	1	UPDATE	role	Memperbarui hak akses OWNER · Input: {"deskripsi":"","permissions":["iot.read","analytics.read","reports.read","purchases.read","dashboard.read","inventory.read","master.read","receipts.read"]}	172.25.0.1	2026-11-03 16:21:32.135868+00	\N	\N
897	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-03 16:23:46.135315+00	\N	\N
898	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-03 16:24:04.099781+00	\N	\N
899	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-03 16:24:18.184561+00	\N	\N
900	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-03 16:24:18.289477+00	\N	\N
901	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-03 16:24:19.251488+00	\N	\N
902	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-03 16:24:19.365457+00	\N	\N
903	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-03 16:24:23.461777+00	\N	\N
904	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-03 16:24:23.557092+00	\N	\N
905	1	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-03 16:24:36.7939+00	\N	\N
906	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-03 17:17:34.221243+00	1.133540	104.032742
907	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 17:17:35.143847+00	1.133540	104.032742
908	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-03 17:17:37.600985+00	1.133540	104.032742
909	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-04 14:51:45.534571+00	1.133591	104.032718
910	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 14:51:46.506986+00	1.133591	104.032718
911	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 14:51:50.574412+00	1.133591	104.032718
912	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-04 14:51:51.453348+00	1.133591	104.032718
913	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-04 14:51:51.520573+00	1.133591	104.032718
914	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-04 14:52:52.526201+00	1.133591	104.032718
915	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-04 14:52:52.591182+00	1.133591	104.032718
916	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-04 14:52:53.595636+00	1.133591	104.032718
917	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-04 14:52:53.661602+00	1.133591	104.032718
918	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-04 14:53:11.36304+00	1.133591	104.032718
919	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-04 14:53:11.419122+00	1.133591	104.032718
920	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-04 14:53:43.154923+00	1.133591	104.032718
921	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-11-04 14:53:44.977695+00	1.133591	104.032718
922	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-11-04 14:53:45.048848+00	1.133591	104.032718
923	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-11-04 14:53:54.670138+00	1.133591	104.032718
924	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-11-04 14:53:54.734827+00	1.133591	104.032718
925	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-11-04 14:53:56.123851+00	1.133591	104.032718
926	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-11-04 14:53:56.174052+00	1.133591	104.032718
927	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-11-04 14:53:56.68116+00	1.133591	104.032718
928	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-11-04 14:53:56.75332+00	1.133591	104.032718
929	1	VIEW	halaman	Membuka halaman /analytics · Input: {"path":"/analytics"}	172.25.0.1	2026-11-04 14:54:02.127817+00	1.133591	104.032718
930	1	VIEW	halaman	Membuka halaman /analytics · Input: {"path":"/analytics"}	172.25.0.1	2026-11-04 14:54:02.180913+00	1.133591	104.032718
931	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-04 14:54:03.84024+00	1.133591	104.032718
937	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 14:54:34.744378+00	1.133591	104.032718
952	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-11-04 14:55:01.62654+00	1.133591	104.032718
953	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-11-04 14:55:02.799172+00	1.133591	104.032718
960	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-04 14:55:12.270242+00	1.133591	104.032718
932	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-04 14:54:03.908648+00	1.133591	104.032718
936	1	VIEW	halaman	Membuka halaman /analytics/restock · Input: {"path":"/analytics/restock"}	172.25.0.1	2026-11-04 14:54:24.780044+00	1.133591	104.032718
940	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 14:54:36.048304+00	1.133591	104.032718
941	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 14:54:36.799599+00	1.133591	104.032718
946	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-11-04 14:54:51.796555+00	1.133591	104.032718
947	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 14:54:53.844992+00	1.133591	104.032718
955	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-11-04 14:55:04.279826+00	1.133591	104.032718
963	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-04 14:55:18.495476+00	1.133591	104.032718
968	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-11-04 14:56:30.059325+00	1.133591	104.032718
973	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-04 14:56:35.76295+00	1.133591	104.032718
980	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 15:02:07.009131+00	1.133591	104.032718
982	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 15:02:39.016028+00	1.133591	104.032718
985	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 15:02:53.006167+00	1.133591	104.032718
989	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:02:58.208155+00	1.133591	104.032718
993	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-11-04 15:03:00.60551+00	1.133591	104.032718
997	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-11-04 15:03:26.517208+00	1.133591	104.032718
999	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-11-04 15:03:27.04377+00	1.133591	104.032718
1003	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-11-04 15:03:29.242125+00	1.133591	104.032718
1008	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-11-04 15:08:17.026699+00	1.133591	104.032718
1012	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:09:08.629319+00	1.133591	104.032718
1017	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:09:37.475647+00	1.133591	104.032718
933	1	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-11-04 14:54:21.08216+00	1.133591	104.032718
943	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-11-04 14:54:37.931157+00	1.133591	104.032718
950	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-11-04 14:55:00.986512+00	1.133591	104.032718
965	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-04 14:55:31.446209+00	1.133591	104.032718
967	1	CREATE	ambang_sensor	Menambah ambang SNS-004 · Input: {"id_sensor":4,"nilai_minimum":60,"nilai_maksimum":90,"berlaku_mulai":"2026-11-04T21:56","berlaku_sampai":"2026-11-05T21:56"}	172.25.0.1	2026-11-04 14:56:20.516581+00	1.133591	104.032718
971	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-11-04 14:56:33.295046+00	1.133591	104.032718
977	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 14:56:53.852694+00	1.133591	104.032718
979	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 14:58:13.137837+00	1.133591	104.032718
994	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-11-04 15:03:19.949169+00	1.133591	104.032718
996	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-11-04 15:03:24.985496+00	1.133591	104.032718
1005	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-11-04 15:03:30.018538+00	1.133591	104.032718
1010	1	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-04 15:08:34.900391+00	1.133591	104.032718
1014	1	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-11-04 15:09:34.772732+00	1.133591	104.032718
1016	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:09:37.276274+00	1.133591	104.032718
1018	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-04 15:10:06.534407+00	1.133591	104.032718
1022	1	CREATE	kategori_produk	Menambah kategori Minuman · Input: {"nama_kategori":"Minuman"}	172.25.0.1	2026-11-04 15:10:46.033374+00	1.133591	104.032718
1023	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-11-04 15:10:53.748736+00	1.133591	104.032718
934	1	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-11-04 14:54:21.140576+00	1.133591	104.032718
938	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 14:54:34.809398+00	1.133591	104.032718
939	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 14:54:35.910221+00	1.133591	104.032718
944	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-11-04 14:54:38.074873+00	1.133591	104.032718
945	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-11-04 14:54:49.013805+00	1.133591	104.032718
949	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-11-04 14:55:00.927912+00	1.133591	104.032718
954	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-11-04 14:55:02.857834+00	1.133591	104.032718
957	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-04 14:55:10.846881+00	1.133591	104.032718
958	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-04 14:55:10.913152+00	1.133591	104.032718
959	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-04 14:55:12.211272+00	1.133591	104.032718
961	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-04 14:55:15.075332+00	1.133591	104.032718
962	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-04 14:55:15.142174+00	1.133591	104.032718
966	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-04 14:55:42.963868+00	1.133591	104.032718
970	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-11-04 14:56:33.231381+00	1.133591	104.032718
986	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 15:02:54.393723+00	1.133591	104.032718
992	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-11-04 15:03:00.556102+00	1.133591	104.032718
995	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-11-04 15:03:24.933165+00	1.133591	104.032718
998	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-11-04 15:03:26.57052+00	1.133591	104.032718
1000	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-11-04 15:03:27.094556+00	1.133591	104.032718
1001	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-11-04 15:03:28.71305+00	1.133591	104.032718
1006	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-11-04 15:03:30.091094+00	1.133591	104.032718
935	1	VIEW	halaman	Membuka halaman /analytics/restock · Input: {"path":"/analytics/restock"}	172.25.0.1	2026-11-04 14:54:24.709945+00	1.133591	104.032718
942	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 14:54:36.912356+00	1.133591	104.032718
948	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 14:54:53.906508+00	1.133591	104.032718
951	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-11-04 14:55:01.575163+00	1.133591	104.032718
956	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-11-04 14:55:04.350917+00	1.133591	104.032718
964	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-04 14:55:18.562055+00	1.133591	104.032718
969	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-11-04 14:56:30.115232+00	1.133591	104.032718
972	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-04 14:56:35.705389+00	1.133591	104.032718
974	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 14:56:37.116084+00	1.133591	104.032718
975	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 14:56:37.201967+00	1.133591	104.032718
976	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 14:56:49.037525+00	1.133591	104.032718
978	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 14:57:59.867575+00	1.133591	104.032718
981	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 15:02:32.739321+00	1.133591	104.032718
983	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 15:02:40.477296+00	1.133591	104.032718
984	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 15:02:42.829126+00	1.133591	104.032718
987	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 15:02:56.625621+00	1.133591	104.032718
988	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:02:58.105573+00	1.133591	104.032718
990	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-04 15:02:59.815824+00	1.133591	104.032718
991	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-04 15:02:59.908674+00	1.133591	104.032718
1002	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-11-04 15:03:28.776888+00	1.133591	104.032718
1004	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-11-04 15:03:29.300575+00	1.133591	104.032718
1007	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-11-04 15:06:51.047961+00	1.133591	104.032718
1009	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-11-04 15:08:32.108712+00	1.133591	104.032718
1011	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-04 15:09:07.819964+00	1.133591	104.032718
1013	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:09:11.572419+00	1.133591	104.032718
1015	1	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-11-04 15:09:34.823464+00	1.133591	104.032718
1019	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-04 15:10:06.589109+00	1.133591	104.032718
1020	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-11-04 15:10:34.78836+00	1.133591	104.032718
1021	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-11-04 15:10:34.829062+00	1.133591	104.032718
1024	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-11-04 15:10:53.795966+00	1.133591	104.032718
1025	1	CREATE	satuan	Menambah satuan Box · Input: {"nama_satuan":"Box","simbol":"Box"}	172.25.0.1	2026-11-04 15:11:15.208249+00	1.133591	104.032718
1026	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-11-04 15:11:17.512446+00	1.133591	104.032718
1027	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-11-04 15:11:17.562986+00	1.133591	104.032718
1028	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-11-04 15:11:26.172936+00	1.133591	104.032718
1029	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-11-04 15:11:26.211521+00	1.133591	104.032718
1030	1	CREATE	gudang	Menambah gudang hhshshsaa · Input: {"nama_gudang":"hhshshsaa","alamat":"Batam","keterangan":"Dibatam"}	172.25.0.1	2026-11-04 15:11:56.825325+00	1.133591	104.032718
1031	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-04 15:12:01.54301+00	1.133591	104.032718
1032	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-04 15:12:01.683808+00	1.133591	104.032718
1033	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-11-04 15:12:08.322422+00	1.133591	104.032718
1034	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-11-04 15:12:08.418+00	1.133591	104.032718
1035	1	VIEW	halaman	Membuka halaman /customers · Input: {"path":"/customers"}	172.25.0.1	2026-11-04 15:12:13.269169+00	1.133591	104.032718
1036	1	VIEW	halaman	Membuka halaman /customers · Input: {"path":"/customers"}	172.25.0.1	2026-11-04 15:12:13.308727+00	1.133591	104.032718
1037	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-11-04 15:12:20.484824+00	1.133591	104.032718
1038	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-11-04 15:12:20.550911+00	1.133591	104.032718
1039	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-11-04 15:13:25.948298+00	1.133591	104.032718
1040	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-11-04 15:13:25.998688+00	1.133591	104.032718
1041	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-11-04 15:13:37.348693+00	1.133591	104.032718
1042	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-11-04 15:13:37.486136+00	1.133591	104.032718
1043	1	CREATE	pembelian	Membuat pembelian PO-20261104-0004 · Input: {"id_supplier":1,"id_gudang":2,"tanggal_pembelian":"2026-11-04","catatan":"","items":[{"id_produk":2,"jumlah":10,"harga_satuan":80000},{"id_produk":1,"jumlah":10,"harga_satuan":100000}]}	172.25.0.1	2026-11-04 15:14:27.161506+00	1.133591	104.032718
1044	1	SUBMIT	pembelian	Mengirim pesanan PO-20261104-0004	172.25.0.1	2026-11-04 15:14:48.643811+00	1.133591	104.032718
1045	1	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261104-0004 untuk PO-20261104-0004 · Input: {"id_pembelian":4,"tanggal_penerimaan":"2026-11-04","catatan":"","items":[{"id_detail_pembelian":4,"jumlah_diterima":9},{"id_detail_pembelian":5,"jumlah_diterima":10}]}	172.25.0.1	2026-11-04 15:15:13.008642+00	1.133591	104.032718
1046	1	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261104-0005 untuk PO-20261104-0004 · Input: {"id_pembelian":4,"tanggal_penerimaan":"2026-11-04","catatan":"","items":[{"id_detail_pembelian":4,"jumlah_diterima":1}]}	172.25.0.1	2026-11-04 15:15:35.348552+00	1.133591	104.032718
1049	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-11-04 15:15:44.881253+00	1.133591	104.032718
1054	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-11-04 15:16:13.268025+00	1.133591	104.032718
1057	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-11-04 15:16:48.424689+00	1.133591	104.032718
1060	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-11-04 15:16:53.642341+00	1.133591	104.032718
1065	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-04 15:18:19.903894+00	1.133591	104.032718
1069	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-04 15:18:42.14165+00	1.133591	104.032718
1081	1	VIEW	halaman	Membuka halaman /analytics/models · Input: {"path":"/analytics/models"}	172.25.0.1	2026-11-04 15:20:07.03026+00	1.133591	104.032718
1084	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-04 15:20:07.553925+00	1.133591	104.032718
1087	1	VIEW	halaman	Membuka halaman /analytics/restock · Input: {"path":"/analytics/restock"}	172.25.0.1	2026-11-04 15:20:10.404925+00	1.133591	104.032718
1089	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 15:20:19.705074+00	1.133591	104.032718
1091	1	PRINT	reports	Print laporan purchases (PDF) sebanyak 1 baris	172.25.0.1	2026-11-04 15:20:28.849921+00	\N	\N
1094	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:20:32.497736+00	1.133591	104.032718
1108	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-04 15:20:52.218924+00	1.133591	104.032718
1109	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-04 15:20:56.506368+00	1.133591	104.032718
1113	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 15:21:03.640678+00	1.133591	104.032718
1116	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:21:06.155026+00	1.133591	104.032718
1126	1	VIEW	halaman	Membuka halaman /analytics/restock · Input: {"path":"/analytics/restock"}	172.25.0.1	2026-11-04 15:21:18.653779+00	1.133591	104.032718
1130	3	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:21:34.815698+00	1.133591	104.032718
1047	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-11-04 15:15:41.012413+00	1.133591	104.032718
1052	1	COMPLETE	penjualan	Menyelesaikan SO-20261104-0001 dan mencatat stok keluar	172.25.0.1	2026-11-04 15:16:09.492991+00	1.133591	104.032718
1056	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-11-04 15:16:36.77142+00	1.133591	104.032718
1059	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-11-04 15:16:53.594368+00	1.133591	104.032718
1073	1	VIEW	halaman	Membuka halaman /analytics · Input: {"path":"/analytics"}	172.25.0.1	2026-11-04 15:19:51.487763+00	1.133591	104.032718
1080	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-04 15:20:05.498883+00	1.133591	104.032718
1082	1	VIEW	halaman	Membuka halaman /analytics/models · Input: {"path":"/analytics/models"}	172.25.0.1	2026-11-04 15:20:07.071785+00	1.133591	104.032718
1083	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-04 15:20:07.428321+00	1.133591	104.032718
1092	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 15:20:30.780559+00	1.133591	104.032718
1096	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:20:35.961404+00	1.133591	104.032718
1099	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-11-04 15:20:39.431127+00	1.133591	104.032718
1102	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-11-04 15:20:44.123443+00	1.133591	104.032718
1103	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-04 15:20:47.21835+00	1.133591	104.032718
1125	1	VIEW	halaman	Membuka halaman /analytics/restock · Input: {"path":"/analytics/restock"}	172.25.0.1	2026-11-04 15:21:18.539854+00	1.133591	104.032718
1132	3	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-04 15:21:45.255146+00	1.133591	104.032718
1134	4	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:21:48.742497+00	1.133591	104.032718
1143	5	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-04 15:21:58.811672+00	1.133591	104.032718
1145	2	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"owner@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-04 15:22:02.383087+00	1.133591	104.032718
1148	2	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:22:06.107567+00	1.133591	104.032718
1151	2	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:22:26.379404+00	1.133591	104.032718
1156	2	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:27:48.303783+00	1.133591	104.032718
1159	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:28:28.22734+00	1.133591	104.032718
1163	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-04 15:28:34.615801+00	1.133591	104.032718
1170	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-11-04 15:28:38.664761+00	1.133591	104.032718
1172	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-11-04 15:28:39.385934+00	1.133591	104.032718
1175	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-11-04 15:28:42.157485+00	1.133591	104.032718
1177	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-11-04 15:28:43.869001+00	1.133591	104.032718
1186	1	VIEW	halaman	Membuka halaman /customers · Input: {"path":"/customers"}	172.25.0.1	2026-11-04 15:28:49.046428+00	1.133591	104.032718
1048	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-11-04 15:15:41.121872+00	1.133591	104.032718
1062	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-04 15:17:22.363314+00	1.133591	104.032718
1050	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-11-04 15:15:44.945271+00	1.133591	104.032718
1051	1	CREATE	penjualan	Membuat penjualan SO-20261104-0001 · Input: {"id_pelanggan":null,"id_gudang":1,"tanggal_penjualan":"2026-11-04","catatan":null,"items":[{"id_produk":2,"jumlah":1,"harga_satuan":90000}]}	172.25.0.1	2026-11-04 15:16:01.680267+00	1.133591	104.032718
1058	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-11-04 15:16:48.473936+00	1.133591	104.032718
1061	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-04 15:17:22.290343+00	1.133591	104.032718
1064	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-04 15:18:11.221561+00	1.133591	104.032718
1066	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-04 15:18:19.971508+00	1.133591	104.032718
1076	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-04 15:19:53.606366+00	1.133591	104.032718
1077	1	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-11-04 15:20:02.289527+00	1.133591	104.032718
1079	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-04 15:20:05.374435+00	1.133591	104.032718
1085	1	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-11-04 15:20:07.795409+00	1.133591	104.032718
1093	1	PRINT	reports	Print laporan purchases (PDF) sebanyak 1 baris	172.25.0.1	2026-11-04 15:20:32.401282+00	\N	\N
1095	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:20:32.726239+00	1.133591	104.032718
1105	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 15:20:49.253659+00	1.133591	104.032718
1110	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-04 15:20:56.569723+00	1.133591	104.032718
1115	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:21:05.975588+00	1.133591	104.032718
1118	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-11-04 15:21:08.085818+00	1.133591	104.032718
1119	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:21:08.976859+00	1.133591	104.032718
1122	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 15:21:10.605371+00	1.133591	104.032718
1128	1	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-04 15:21:25.552042+00	1.133591	104.032718
1133	4	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"gudang@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-04 15:21:48.09758+00	1.133591	104.032718
1135	4	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:21:51.350428+00	1.133591	104.032718
1139	5	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:21:56.380552+00	1.133591	104.032718
1141	5	VIEW	halaman	Membuka halaman /analytics/models · Input: {"path":"/analytics/models"}	172.25.0.1	2026-11-04 15:21:58.03914+00	1.133591	104.032718
1142	5	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-04 15:21:58.695631+00	1.133591	104.032718
1144	5	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-04 15:22:00.246379+00	1.133591	104.032718
1161	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:28:33.749189+00	1.133591	104.032718
1164	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-04 15:28:34.650838+00	1.133591	104.032718
1167	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-11-04 15:28:37.080322+00	1.133591	104.032718
1173	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-11-04 15:28:41.293715+00	1.133591	104.032718
1176	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-11-04 15:28:42.199735+00	1.133591	104.032718
1178	1	VIEW	halaman	Membuka halaman /suppliers · Input: {"path":"/suppliers"}	172.25.0.1	2026-11-04 15:28:43.893945+00	1.133591	104.032718
1180	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-11-04 15:28:44.75374+00	1.133591	104.032718
1181	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-11-04 15:28:46.621662+00	1.133591	104.032718
1183	1	VIEW	halaman	Membuka halaman /customers · Input: {"path":"/customers"}	172.25.0.1	2026-11-04 15:28:47.412183+00	1.133591	104.032718
1053	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-11-04 15:16:13.216383+00	1.133591	104.032718
1055	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-11-04 15:16:36.703692+00	1.133591	104.032718
1063	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-04 15:18:11.164861+00	1.133591	104.032718
1067	1	UPDATE	sensor	Memperbarui sensor SNS-003 · Input: {"kode_sensor":"SNS-003","nama_sensor":"Sensor Gas VOC Zona A","id_perangkat":1,"id_jenis_sensor":3,"id_produk":2,"is_aktif":true}	172.25.0.1	2026-11-04 15:18:39.184226+00	1.133591	104.032718
1068	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-04 15:18:42.088648+00	1.133591	104.032718
1070	1	CREATE	ambang_sensor	Menambah ambang SNS-002 · Input: {"id_sensor":2,"nilai_minimum":20,"nilai_maksimum":90,"berlaku_mulai":"2026-11-04T22:19","berlaku_sampai":"2026-11-07T22:19"}	172.25.0.1	2026-11-04 15:19:22.078032+00	1.133591	104.032718
1071	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-11-04 15:19:34.891608+00	1.133591	104.032718
1072	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-11-04 15:19:34.945189+00	1.133591	104.032718
1074	1	VIEW	halaman	Membuka halaman /analytics · Input: {"path":"/analytics"}	172.25.0.1	2026-11-04 15:19:51.542774+00	1.133591	104.032718
1075	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-04 15:19:53.552341+00	1.133591	104.032718
1078	1	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-11-04 15:20:02.329266+00	1.133591	104.032718
1086	1	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-11-04 15:20:07.906636+00	1.133591	104.032718
1088	1	VIEW	halaman	Membuka halaman /analytics/restock · Input: {"path":"/analytics/restock"}	172.25.0.1	2026-11-04 15:20:10.458114+00	1.133591	104.032718
1090	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 15:20:19.758586+00	1.133591	104.032718
1097	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-11-04 15:20:36.995776+00	1.133591	104.032718
1098	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-11-04 15:20:37.180825+00	1.133591	104.032718
1100	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-11-04 15:20:39.635302+00	1.133591	104.032718
1101	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-11-04 15:20:43.921366+00	1.133591	104.032718
1104	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-04 15:20:47.259119+00	1.133591	104.032718
1106	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 15:20:49.315068+00	1.133591	104.032718
1107	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-04 15:20:52.169501+00	1.133591	104.032718
1111	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-04 15:20:59.715188+00	1.133591	104.032718
1112	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-04 15:20:59.777095+00	1.133591	104.032718
1114	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 15:21:03.815731+00	1.133591	104.032718
1117	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-11-04 15:21:07.863459+00	1.133591	104.032718
1120	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:21:09.163112+00	1.133591	104.032718
1121	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 15:21:10.425324+00	1.133591	104.032718
1123	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:21:15.875865+00	1.133591	104.032718
1124	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:21:16.072733+00	1.133591	104.032718
1127	1	VIEW	halaman	Membuka halaman /analytics/restock · Input: {"path":"/analytics/restock"}	172.25.0.1	2026-11-04 15:21:23.124477+00	1.133591	104.032718
1129	3	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"purchasing@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-04 15:21:34.219642+00	1.133591	104.032718
1131	3	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:21:39.941297+00	1.133591	104.032718
1136	4	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-04 15:21:52.202702+00	1.133591	104.032718
1137	5	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"analyst@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-04 15:21:54.096314+00	1.133591	104.032718
1138	5	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:21:54.667459+00	1.133591	104.032718
1140	5	VIEW	halaman	Membuka halaman /analytics/models · Input: {"path":"/analytics/models"}	172.25.0.1	2026-11-04 15:21:57.944788+00	1.133591	104.032718
1146	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:22:03.009789+00	1.133591	104.032718
1147	2	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:22:04.781505+00	1.133591	104.032718
1149	2	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:22:06.282747+00	1.133591	104.032718
1150	2	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:22:14.359873+00	1.133591	104.032718
1152	2	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:22:33.884784+00	1.133591	104.032718
1153	2	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:26:40.119541+00	1.133591	104.032718
1154	2	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:27:27.252852+00	1.133591	104.032718
1155	2	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:27:38.742059+00	1.133591	104.032718
1157	2	LOGOUT	auth	Keluar dari sistem	172.25.0.1	2026-11-04 15:27:52.888+00	1.133591	104.032718
1158	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-04 15:28:27.866908+00	1.133591	104.032718
1160	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:28:31.77457+00	1.133591	104.032718
1162	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-04 15:28:33.763608+00	1.133591	104.032718
1165	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-04 15:28:36.141829+00	1.133591	104.032718
1174	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-11-04 15:28:41.310771+00	1.133591	104.032718
1184	1	VIEW	halaman	Membuka halaman /customers · Input: {"path":"/customers"}	172.25.0.1	2026-11-04 15:28:47.465022+00	1.133591	104.032718
1166	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-04 15:28:36.157322+00	1.133591	104.032718
1168	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-11-04 15:28:37.118099+00	1.133591	104.032718
1169	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-11-04 15:28:38.652329+00	1.133591	104.032718
1179	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-11-04 15:28:44.705428+00	1.133591	104.032718
1185	1	VIEW	halaman	Membuka halaman /customers · Input: {"path":"/customers"}	172.25.0.1	2026-11-04 15:28:49.023143+00	1.133591	104.032718
1171	1	VIEW	halaman	Membuka halaman /units · Input: {"path":"/units"}	172.25.0.1	2026-11-04 15:28:39.341604+00	1.133591	104.032718
1182	1	VIEW	halaman	Membuka halaman /warehouses · Input: {"path":"/warehouses"}	172.25.0.1	2026-11-04 15:28:46.663955+00	1.133591	104.032718
1187	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-11-04 15:28:53.647243+00	1.133591	104.032718
1188	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-11-04 15:28:53.695329+00	1.133591	104.032718
1189	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-11-04 15:28:55.030867+00	1.133591	104.032718
1190	1	VIEW	halaman	Membuka halaman /purchases · Input: {"path":"/purchases"}	172.25.0.1	2026-11-04 15:28:55.043134+00	1.133591	104.032718
1191	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-11-04 15:28:55.761762+00	1.133591	104.032718
1192	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-11-04 15:28:55.804958+00	1.133591	104.032718
1193	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-11-04 15:28:57.236242+00	1.133591	104.032718
1194	1	VIEW	halaman	Membuka halaman /receipts · Input: {"path":"/receipts"}	172.25.0.1	2026-11-04 15:28:57.249949+00	1.133591	104.032718
1195	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-11-04 15:28:58.14834+00	1.133591	104.032718
1196	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-11-04 15:28:58.184107+00	1.133591	104.032718
1197	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-11-04 15:28:59.785547+00	1.133591	104.032718
1198	1	VIEW	halaman	Membuka halaman /sales · Input: {"path":"/sales"}	172.25.0.1	2026-11-04 15:28:59.800342+00	1.133591	104.032718
1199	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-11-04 15:29:01.840791+00	1.133591	104.032718
1200	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-11-04 15:29:01.900123+00	1.133591	104.032718
1201	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-11-04 15:29:03.46846+00	1.133591	104.032718
1202	1	VIEW	halaman	Membuka halaman /inventory · Input: {"path":"/inventory"}	172.25.0.1	2026-11-04 15:29:03.506103+00	1.133591	104.032718
1203	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-11-04 15:29:04.493442+00	1.133591	104.032718
1204	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-11-04 15:29:04.541591+00	1.133591	104.032718
1205	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-11-04 15:29:06.097228+00	1.133591	104.032718
1206	1	VIEW	halaman	Membuka halaman /inventory/movements · Input: {"path":"/inventory/movements"}	172.25.0.1	2026-11-04 15:29:06.126378+00	1.133591	104.032718
1207	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-11-04 15:29:06.793981+00	1.133591	104.032718
1208	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-11-04 15:29:06.853609+00	1.133591	104.032718
1209	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-11-04 15:29:08.469699+00	1.133591	104.032718
1210	1	VIEW	halaman	Membuka halaman /inventory/adjustments · Input: {"path":"/inventory/adjustments"}	172.25.0.1	2026-11-04 15:29:08.508187+00	1.133591	104.032718
1211	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-11-04 15:29:09.131109+00	1.133591	104.032718
1212	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-11-04 15:29:09.196353+00	1.133591	104.032718
1213	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-11-04 15:29:10.715995+00	1.133591	104.032718
1214	1	VIEW	halaman	Membuka halaman /inventory/iot-comparison · Input: {"path":"/inventory/iot-comparison"}	172.25.0.1	2026-11-04 15:29:10.736242+00	1.133591	104.032718
1215	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-04 15:29:11.987359+00	1.133591	104.032718
1216	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-04 15:29:12.040786+00	1.133591	104.032718
1217	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-04 15:29:13.779249+00	1.133591	104.032718
1218	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-04 15:29:13.803587+00	1.133591	104.032718
1219	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-04 15:29:14.492558+00	1.133591	104.032718
1220	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-04 15:29:14.533357+00	1.133591	104.032718
1221	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-04 15:29:16.007192+00	1.133591	104.032718
1222	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-04 15:29:16.032054+00	1.133591	104.032718
1223	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-04 15:29:17.009543+00	1.133591	104.032718
1224	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-04 15:29:17.06908+00	1.133591	104.032718
1225	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-04 15:29:18.924291+00	1.133591	104.032718
1226	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-04 15:29:18.947451+00	1.133591	104.032718
1227	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-04 15:29:19.827132+00	1.133591	104.032718
1228	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-04 15:29:19.878601+00	1.133591	104.032718
1229	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-04 15:29:21.314652+00	1.133591	104.032718
1230	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-04 15:29:21.336702+00	1.133591	104.032718
1231	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-11-04 15:29:22.523626+00	1.133591	104.032718
1232	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-11-04 15:29:22.566989+00	1.133591	104.032718
1233	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-11-04 15:29:24.028506+00	1.133591	104.032718
1234	1	VIEW	halaman	Membuka halaman /iot/alerts · Input: {"path":"/iot/alerts"}	172.25.0.1	2026-11-04 15:29:24.062517+00	1.133591	104.032718
1235	1	VIEW	halaman	Membuka halaman /analytics · Input: {"path":"/analytics"}	172.25.0.1	2026-11-04 15:29:26.064827+00	1.133591	104.032718
1239	1	VIEW	halaman	Membuka halaman /analytics/models · Input: {"path":"/analytics/models"}	172.25.0.1	2026-11-04 15:29:28.065054+00	1.133591	104.032718
1255	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 15:29:40.920687+00	1.133591	104.032718
1259	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:29:42.863583+00	1.133591	104.032718
1266	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-11-04 15:29:46.945964+00	1.133591	104.032718
1269	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-11-04 15:29:49.141513+00	1.133591	104.032718
1273	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-11-04 15:29:51.539805+00	1.133591	104.032718
1276	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-04 15:29:53.146916+00	1.133591	104.032718
1282	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 15:29:56.890178+00	1.133591	104.032718
1284	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-04 15:29:58.651331+00	1.133591	104.032718
1285	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-04 15:30:00.102903+00	1.133591	104.032718
1290	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-04 15:30:02.315357+00	1.133591	104.032718
1295	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-04 15:30:07.794066+00	1.133591	104.032718
1236	1	VIEW	halaman	Membuka halaman /analytics · Input: {"path":"/analytics"}	172.25.0.1	2026-11-04 15:29:26.105398+00	1.133591	104.032718
1237	1	VIEW	halaman	Membuka halaman /analytics · Input: {"path":"/analytics"}	172.25.0.1	2026-11-04 15:29:27.628151+00	1.133591	104.032718
1254	1	VIEW	halaman	Membuka halaman /analytics/restock · Input: {"path":"/analytics/restock"}	172.25.0.1	2026-11-04 15:29:39.044645+00	1.133591	104.032718
1256	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 15:29:40.974216+00	1.133591	104.032718
1263	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-11-04 15:29:45.271011+00	1.133591	104.032718
1270	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-11-04 15:29:49.159212+00	1.133591	104.032718
1272	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-11-04 15:29:50.055456+00	1.133591	104.032718
1275	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-04 15:29:53.102364+00	1.133591	104.032718
1279	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 15:29:55.2793+00	1.133591	104.032718
1289	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-04 15:30:02.290867+00	1.133591	104.032718
1293	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-04 15:30:06.192318+00	1.133591	104.032718
1296	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-04 15:30:07.809033+00	1.133591	104.032718
1297	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-04 15:32:19.728718+00	1.133591	104.032718
1299	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-04 16:23:49.661637+00	1.133591	104.032718
1238	1	VIEW	halaman	Membuka halaman /analytics · Input: {"path":"/analytics"}	172.25.0.1	2026-11-04 15:29:27.663481+00	1.133591	104.032718
1240	1	VIEW	halaman	Membuka halaman /analytics/models · Input: {"path":"/analytics/models"}	172.25.0.1	2026-11-04 15:29:28.11842+00	1.133591	104.032718
1243	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-04 15:29:31.903417+00	1.133591	104.032718
1247	1	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-11-04 15:29:34.246483+00	1.133591	104.032718
1251	1	VIEW	halaman	Membuka halaman /analytics/restock · Input: {"path":"/analytics/restock"}	172.25.0.1	2026-11-04 15:29:36.554401+00	1.133591	104.032718
1258	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 15:29:42.438774+00	1.133591	104.032718
1261	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:29:44.613887+00	1.133591	104.032718
1265	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-11-04 15:29:46.93048+00	1.133591	104.032718
1268	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-11-04 15:29:47.709069+00	1.133591	104.032718
1277	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-04 15:29:54.575446+00	1.133591	104.032718
1281	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 15:29:56.866019+00	1.133591	104.032718
1286	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-04 15:30:00.123959+00	1.133591	104.032718
1291	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-04 15:30:03.084503+00	1.133591	104.032718
1298	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-04 16:12:25.942785+00	1.133591	104.032718
1241	1	VIEW	halaman	Membuka halaman /analytics/models · Input: {"path":"/analytics/models"}	172.25.0.1	2026-11-04 15:29:31.075826+00	1.133591	104.032718
1244	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-04 15:29:31.958374+00	1.133591	104.032718
1245	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-04 15:29:33.431221+00	1.133591	104.032718
1248	1	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-11-04 15:29:34.298176+00	1.133591	104.032718
1249	1	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-11-04 15:29:35.921013+00	1.133591	104.032718
1253	1	VIEW	halaman	Membuka halaman /analytics/restock · Input: {"path":"/analytics/restock"}	172.25.0.1	2026-11-04 15:29:39.023026+00	1.133591	104.032718
1257	1	VIEW	halaman	Membuka halaman /reports/purchases · Input: {"path":"/reports/purchases"}	172.25.0.1	2026-11-04 15:29:42.422298+00	1.133591	104.032718
1260	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:29:43.041284+00	1.133591	104.032718
1267	1	VIEW	halaman	Membuka halaman /reports/iot · Input: {"path":"/reports/iot"}	172.25.0.1	2026-11-04 15:29:47.543598+00	1.133591	104.032718
1274	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-11-04 15:29:51.5584+00	1.133591	104.032718
1280	1	VIEW	halaman	Membuka halaman /roles · Input: {"path":"/roles"}	172.25.0.1	2026-11-04 15:29:55.341896+00	1.133591	104.032718
1283	1	VIEW	halaman	Membuka halaman /activity-logs · Input: {"path":"/activity-logs"}	172.25.0.1	2026-11-04 15:29:58.607161+00	1.133591	104.032718
1287	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-04 15:30:00.714541+00	1.133591	104.032718
1292	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-04 15:30:03.139695+00	1.133591	104.032718
1242	1	VIEW	halaman	Membuka halaman /analytics/models · Input: {"path":"/analytics/models"}	172.25.0.1	2026-11-04 15:29:31.09508+00	1.133591	104.032718
1246	1	VIEW	halaman	Membuka halaman /analytics/run · Input: {"path":"/analytics/run"}	172.25.0.1	2026-11-04 15:29:33.455832+00	1.133591	104.032718
1250	1	VIEW	halaman	Membuka halaman /analytics/results · Input: {"path":"/analytics/results"}	172.25.0.1	2026-11-04 15:29:35.937806+00	1.133591	104.032718
1252	1	VIEW	halaman	Membuka halaman /analytics/restock · Input: {"path":"/analytics/restock"}	172.25.0.1	2026-11-04 15:29:36.607011+00	1.133591	104.032718
1262	1	VIEW	halaman	Membuka halaman /reports/sales · Input: {"path":"/reports/sales"}	172.25.0.1	2026-11-04 15:29:44.629178+00	1.133591	104.032718
1264	1	VIEW	halaman	Membuka halaman /reports/inventory · Input: {"path":"/reports/inventory"}	172.25.0.1	2026-11-04 15:29:45.43713+00	1.133591	104.032718
1271	1	VIEW	halaman	Membuka halaman /reports/predictions · Input: {"path":"/reports/predictions"}	172.25.0.1	2026-11-04 15:29:49.885958+00	1.133591	104.032718
1278	1	VIEW	halaman	Membuka halaman /users · Input: {"path":"/users"}	172.25.0.1	2026-11-04 15:29:54.623685+00	1.133591	104.032718
1288	1	VIEW	halaman	Membuka halaman /database · Input: {"path":"/database"}	172.25.0.1	2026-11-04 15:30:00.77314+00	1.133591	104.032718
1294	1	VIEW	halaman	Membuka halaman /settings · Input: {"path":"/settings"}	172.25.0.1	2026-11-04 15:30:06.206687+00	1.133591	104.032718
1300	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-08 14:47:31.031236+00	1.133541	104.032727
1301	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-08 14:47:31.891463+00	1.133541	104.032727
1302	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-08 14:47:32.354913+00	1.133541	104.032727
1303	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-08 14:47:33.79361+00	1.133541	104.032727
1304	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-08 14:47:41.652285+00	1.133541	104.032727
1305	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-08 14:47:41.717919+00	1.133541	104.032727
1306	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 14:47:42.873553+00	1.133541	104.032727
1307	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 14:47:42.931925+00	1.133541	104.032727
1308	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 14:48:10.954901+00	1.133541	104.032727
1309	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 14:48:11.070241+00	1.133541	104.032727
1310	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 14:48:39.460223+00	1.133541	104.032727
1311	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 14:48:45.90735+00	1.133541	104.032727
1312	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 14:48:51.086087+00	1.133541	104.032727
1313	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 14:48:54.548579+00	1.133541	104.032727
1314	1	DELETE	perangkat_iot	Menghapus perangkat IOT-GW-002	172.25.0.1	2026-11-08 14:49:13.077963+00	1.133541	104.032727
1315	1	UPDATE	perangkat_iot	Memperbarui perangkat IOT-GW-001 · Input: {"kode_perangkat":"ESP32-GD001","nama_perangkat":"ESP32 Gudang Utama","tipe_perangkat":"ESP32 DevKit V1","id_gudang":1,"status":"OFFLINE"}	172.25.0.1	2026-11-08 14:49:35.130241+00	1.133541	104.032727
1316	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 14:49:42.047657+00	1.133541	104.032727
1317	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 14:49:49.957588+00	1.133541	104.032727
1318	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 14:52:54.139623+00	1.133541	104.032727
1319	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 15:27:01.258745+00	1.133541	104.032727
1320	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 15:27:03.550177+00	1.133541	104.032727
1321	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 15:52:49.235621+00	1.133541	104.032727
1322	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 16:09:03.358163+00	1.133541	104.032727
1323	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-08 16:09:08.614489+00	1.133541	104.032727
1324	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-08 16:09:08.682468+00	1.133541	104.032727
1325	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-08 16:09:19.125327+00	1.133541	104.032727
1326	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-08 16:09:21.770854+00	1.133541	104.032727
1327	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-08 16:09:21.819285+00	1.133541	104.032727
1328	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-08 16:09:36.068944+00	1.133541	104.032727
1329	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-08 16:09:57.135969+00	1.133541	104.032727
1330	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-08 16:14:08.217946+00	1.133541	104.032727
1331	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 16:14:11.82774+00	1.133541	104.032727
1332	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 16:14:11.902983+00	1.133541	104.032727
1333	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-08 16:14:13.606521+00	1.133541	104.032727
1334	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-08 16:14:13.66438+00	1.133541	104.032727
1335	1	UPDATE	sensor	Memperbarui sensor SNS-001	127.0.0.1	2026-11-08 16:14:46.974084+00	\N	\N
1336	1	UPDATE	sensor	Memperbarui sensor SNS-002	127.0.0.1	2026-11-08 16:14:47.006607+00	\N	\N
1337	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-08 16:18:35.47357+00	1.133541	104.032727
1338	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 16:18:42.257981+00	1.133541	104.032727
1339	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-08 16:18:42.39883+00	1.133541	104.032727
1340	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-08 16:18:58.919094+00	1.133541	104.032727
1341	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-08 16:18:58.998619+00	1.133541	104.032727
1342	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-08 16:19:30.831021+00	1.133541	104.032727
1343	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-08 16:19:52.308271+00	1.133541	104.032727
1344	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-21 14:06:15.253875+00	1.133552	104.032685
1345	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-21 14:06:16.148532+00	1.133552	104.032685
1346	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-21 14:06:19.122466+00	1.133552	104.032685
1347	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-21 14:09:11.517293+00	1.133552	104.032685
1348	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-21 14:09:15.231679+00	1.133552	104.032685
1349	1	VIEW	halaman	Membuka halaman /iot/sensors · Input: {"path":"/iot/sensors"}	172.25.0.1	2026-11-21 14:09:15.29321+00	1.133552	104.032685
1350	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:09:20.06922+00	1.133552	104.032685
1351	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:09:20.131717+00	1.133552	104.032685
1352	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:12:30.015456+00	1.133552	104.032685
1353	1	UPDATE	perangkat_iot	Memperbarui perangkat ESP32-GD001 · Input: {"kode_perangkat":"ESP32-GD001","nama_perangkat":"ESP32 Gudang Utama","tipe_perangkat":"ESP32 DevKit V1","id_gudang":1,"status":"OFFLINE"}	172.25.0.1	2026-11-21 14:12:37.121454+00	1.133552	104.032685
1354	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-21 14:12:44.088204+00	1.133552	104.032685
1355	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-21 14:12:44.149867+00	1.133552	104.032685
1356	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-21 14:12:59.143592+00	1.133552	104.032685
1357	1	VIEW	halaman	Membuka halaman /iot/thresholds · Input: {"path":"/iot/thresholds"}	172.25.0.1	2026-11-21 14:12:59.205146+00	1.133552	104.032685
1358	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-21 14:13:02.127135+00	1.133552	104.032685
1359	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-21 14:13:02.260852+00	1.133552	104.032685
1360	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-21 14:13:27.332754+00	1.133552	104.032685
1361	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-21 14:14:07.152744+00	1.133552	104.032685
1362	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-21 14:14:16.216298+00	1.133552	104.032685
1363	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-21 14:14:18.14031+00	1.133552	104.032685
1364	1	VIEW	halaman	Membuka halaman /iot/monitoring · Input: {"path":"/iot/monitoring"}	172.25.0.1	2026-11-21 14:14:22.384771+00	1.133552	104.032685
1365	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:14:23.924648+00	1.133552	104.032685
1366	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:14:23.975398+00	1.133552	104.032685
1367	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:14:31.810935+00	1.133552	104.032685
1368	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:14:31.823745+00	1.133552	104.032685
1369	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:14:34.035172+00	1.133552	104.032685
1370	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:23:35.72961+00	1.133552	104.032685
1371	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:27:16.805393+00	1.133552	104.032685
1372	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:27:20.621402+00	1.133552	104.032685
1373	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:29:49.894866+00	1.133552	104.032685
1374	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:29:53.13347+00	1.133552	104.032685
1375	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:29:57.893872+00	1.133552	104.032685
1376	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 14:55:19.174589+00	1.133552	104.032685
1377	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 15:32:36.864871+00	1.133552	104.032685
1378	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 15:32:41.780416+00	1.133552	104.032685
1379	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 15:32:44.431262+00	1.133552	104.032685
1380	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 15:32:57.201884+00	1.133552	104.032685
1381	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 15:42:40.694949+00	1.133552	104.032685
1382	1	VIEW	halaman	Membuka halaman /iot/devices · Input: {"path":"/iot/devices"}	172.25.0.1	2026-11-21 16:45:11.135764+00	1.133552	104.032685
1383	1	LOGIN	auth	Berhasil masuk ke sistem · Input: {"email":"admin@iotumkm.local","password":"[DIRAHASIAKAN]"}	172.25.0.1	2026-11-29 14:36:26.959137+00	1.133593	104.032857
1384	1	VIEW	halaman	Membuka halaman /dashboard · Input: {"path":"/dashboard"}	172.25.0.1	2026-11-29 14:36:27.935076+00	1.133593	104.032857
1385	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-29 14:36:39.817425+00	1.133593	104.032857
1386	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-29 14:36:40.085615+00	1.133593	104.032857
1387	1	VIEW	halaman	Membuka halaman /products · Input: {"path":"/products"}	172.25.0.1	2026-11-29 14:36:40.09253+00	1.133593	104.032857
1388	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-11-29 14:36:48.083229+00	1.133593	104.032857
1389	1	VIEW	halaman	Membuka halaman /categories · Input: {"path":"/categories"}	172.25.0.1	2026-11-29 14:36:48.157789+00	1.133593	104.032857
\.


--
-- Data for Name: log_ingest_iot; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.log_ingest_iot (id_log, topic, kode_perangkat, kode_sensor, error_code, detail, payload_preview, dibuat_pada) FROM stdin;
1	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:07:08.335823+00
2	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:07:08.482011+00
3	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:07:39.114896+00
4	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:07:41.969391+00
5	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:08:27.403718+00
6	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:08:27.512504+00
7	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:08:57.613918+00
8	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:08:57.817633+00
9	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:09:27.556434+00
10	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:09:27.617527+00
11	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:09:57.637904+00
12	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:09:57.909709+00
13	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:10:27.520987+00
14	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:10:27.728905+00
15	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:10:57.472001+00
16	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:10:57.597822+00
17	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:11:27.458122+00
18	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:11:27.733804+00
19	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:11:57.840771+00
20	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:11:58.048165+00
21	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:12:27.422224+00
22	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:12:27.495866+00
23	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:12:57.434505+00
24	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:12:57.506898+00
25	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:13:27.472542+00
26	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:13:27.530534+00
27	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:13:57.49422+00
28	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:13:57.908521+00
29	iotumkm/ESP32-GD001/TEMP-001	ESP32-GD001	TEMP-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:14:27.461994+00
30	iotumkm/ESP32-GD001/HUM-001	ESP32-GD001	HUM-001	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-11-08 16:14:27.523964+00
\.


--
-- Data for Name: model_prediksi; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.model_prediksi (id_model, nama_model, algoritma, versi, parameter_model, is_aktif, tanggal_dibuat, deleted_at, deleted_by) FROM stdin;
1	Demand Linear V1	LINEAR_REGRESSION	v1.0	{}	t	2026-10-09 08:41:54.577354+00	\N	\N
2	Demand Forest V1	RANDOM_FOREST	v1.0	{"max_depth": 10, "n_estimators": 100}	t	2026-10-09 08:41:54.577354+00	\N	\N
3	Demand ARIMA V1	ARIMA	v1.0	{"order": [1, 1, 1]}	t	2026-10-09 08:41:54.577354+00	\N	\N
\.


--
-- Data for Name: pelanggan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pelanggan (id_pelanggan, nama_pelanggan, telepon, email, alamat, deleted_at, deleted_by) FROM stdin;
1	PB	082386339643	lopepb@gmail.com	di hati rae hweheheheheheheheheh 	\N	\N
\.


--
-- Data for Name: pembacaan_sensor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pembacaan_sensor (id_pembacaan, id_sensor, nilai, waktu_baca, sumber_data, nilai_raw, message_id, waktu_diterima, status_pembacaan) FROM stdin;
3	1	24.0000	2026-10-09 05:31:30.470529+00	SIMULASI	\N	\N	2026-10-10 15:36:38.025696+00	OK
10	1	26.0000	2026-11-08 16:14:57.453506+00	IOT	\N	\N	2026-11-08 16:14:57.445885+00	OK
11	2	58.0000	2026-11-08 16:14:57.527702+00	IOT	\N	\N	2026-11-08 16:14:57.522082+00	OK
12	1	26.0000	2026-11-08 16:15:27.46815+00	IOT	\N	\N	2026-11-08 16:15:27.464691+00	OK
13	2	59.5000	2026-11-08 16:15:27.536722+00	IOT	\N	\N	2026-11-08 16:15:27.532318+00	OK
14	1	26.0000	2026-11-08 16:15:57.481696+00	IOT	\N	\N	2026-11-08 16:15:57.471561+00	OK
15	2	61.1000	2026-11-08 16:15:57.711592+00	IOT	\N	\N	2026-11-08 16:15:57.708772+00	OK
16	1	26.1000	2026-11-08 16:16:27.489135+00	IOT	\N	\N	2026-11-08 16:16:27.485986+00	OK
17	2	62.0000	2026-11-08 16:16:27.783475+00	IOT	\N	\N	2026-11-08 16:16:27.780607+00	OK
18	1	26.2000	2026-11-08 16:16:57.502563+00	IOT	\N	\N	2026-11-08 16:16:57.499147+00	OK
19	2	62.5000	2026-11-08 16:16:57.561834+00	IOT	\N	\N	2026-11-08 16:16:57.558569+00	OK
20	1	26.2000	2026-11-08 16:17:27.470825+00	IOT	\N	\N	2026-11-08 16:17:27.46734+00	OK
21	2	62.7000	2026-11-08 16:17:27.819407+00	IOT	\N	\N	2026-11-08 16:17:27.815942+00	OK
22	1	26.3000	2026-11-08 16:17:57.48483+00	IOT	\N	\N	2026-11-08 16:17:57.48091+00	OK
23	2	62.6000	2026-11-08 16:17:57.542685+00	IOT	\N	\N	2026-11-08 16:17:57.539515+00	OK
24	1	26.3000	2026-11-08 16:18:27.539088+00	IOT	\N	\N	2026-11-08 16:18:27.536582+00	OK
25	2	61.9000	2026-11-08 16:18:27.782809+00	IOT	\N	\N	2026-11-08 16:18:27.779843+00	OK
26	1	26.4000	2026-11-08 16:18:57.694347+00	IOT	\N	\N	2026-11-08 16:18:57.691058+00	OK
27	2	61.8000	2026-11-08 16:18:57.755599+00	IOT	\N	\N	2026-11-08 16:18:57.751455+00	OK
28	1	26.6000	2026-11-08 16:19:27.589667+00	IOT	\N	\N	2026-11-08 16:19:27.586082+00	OK
29	2	61.0000	2026-11-08 16:19:27.992895+00	IOT	\N	\N	2026-11-08 16:19:27.98997+00	OK
30	1	26.7000	2026-11-08 16:19:57.657645+00	IOT	\N	\N	2026-11-08 16:19:57.654525+00	OK
31	2	60.3000	2026-11-08 16:19:58.107696+00	IOT	\N	\N	2026-11-08 16:19:58.10476+00	OK
32	1	26.7000	2026-11-08 16:20:27.608552+00	IOT	\N	\N	2026-11-08 16:20:27.604136+00	OK
33	2	59.2000	2026-11-08 16:20:27.795634+00	IOT	\N	\N	2026-11-08 16:20:27.791946+00	OK
34	1	26.7000	2026-11-08 16:20:57.699892+00	IOT	\N	\N	2026-11-08 16:20:57.69648+00	OK
35	2	57.7000	2026-11-08 16:20:57.922637+00	IOT	\N	\N	2026-11-08 16:20:57.919765+00	OK
36	1	26.4000	2026-11-08 16:21:27.602152+00	IOT	\N	\N	2026-11-08 16:21:27.598482+00	OK
37	2	57.2000	2026-11-08 16:21:27.669395+00	IOT	\N	\N	2026-11-08 16:21:27.664678+00	OK
38	1	26.2000	2026-11-08 16:21:57.704977+00	IOT	\N	\N	2026-11-08 16:21:57.70172+00	OK
39	2	58.4000	2026-11-08 16:21:57.954152+00	IOT	\N	\N	2026-11-08 16:21:57.950905+00	OK
40	1	26.1000	2026-11-08 16:22:27.508679+00	IOT	\N	\N	2026-11-08 16:22:27.504969+00	OK
41	2	59.8000	2026-11-08 16:22:27.851423+00	IOT	\N	\N	2026-11-08 16:22:27.847921+00	OK
42	1	26.0000	2026-11-08 16:22:57.528115+00	IOT	\N	\N	2026-11-08 16:22:57.524858+00	OK
43	2	62.0000	2026-11-08 16:22:57.717319+00	IOT	\N	\N	2026-11-08 16:22:57.714226+00	OK
44	1	25.9000	2026-11-08 16:23:28.073638+00	IOT	\N	\N	2026-11-08 16:23:28.070643+00	OK
45	2	62.5000	2026-11-08 16:23:28.657478+00	IOT	\N	\N	2026-11-08 16:23:28.654721+00	OK
46	1	25.9000	2026-11-08 16:23:58.214301+00	IOT	\N	\N	2026-11-08 16:23:58.211693+00	OK
47	2	62.7000	2026-11-08 16:23:58.964948+00	IOT	\N	\N	2026-11-08 16:23:58.961453+00	OK
48	1	26.0000	2026-11-08 16:24:27.547462+00	IOT	\N	\N	2026-11-08 16:24:27.544839+00	OK
49	2	62.9000	2026-11-08 16:24:27.854029+00	IOT	\N	\N	2026-11-08 16:24:27.851345+00	OK
50	1	26.0000	2026-11-08 16:24:57.540817+00	IOT	\N	\N	2026-11-08 16:24:57.538383+00	OK
51	2	63.3000	2026-11-08 16:24:57.598427+00	IOT	\N	\N	2026-11-08 16:24:57.59583+00	OK
52	1	26.0000	2026-11-08 16:25:27.634997+00	IOT	\N	\N	2026-11-08 16:25:27.632172+00	OK
53	2	62.7000	2026-11-08 16:25:27.830722+00	IOT	\N	\N	2026-11-08 16:25:27.824662+00	OK
54	1	25.9000	2026-11-08 16:25:57.563543+00	IOT	\N	\N	2026-11-08 16:25:57.560014+00	OK
55	2	62.3000	2026-11-08 16:25:57.932509+00	IOT	\N	\N	2026-11-08 16:25:57.928308+00	OK
56	1	25.8000	2026-11-08 16:26:27.608371+00	IOT	\N	\N	2026-11-08 16:26:27.602402+00	OK
57	2	61.8000	2026-11-08 16:26:27.845498+00	IOT	\N	\N	2026-11-08 16:26:27.841401+00	OK
\.


--
-- Data for Name: pembelian; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pembelian (id_pembelian, id_supplier, id_gudang, id_pengguna, nomor_pembelian, tanggal_pembelian, status, catatan) FROM stdin;
3	1	1	1	PO-20261005-0003	2026-10-05 00:00:00+00	DITERIMA	aaaa
4	1	2	1	PO-20261104-0004	2026-11-04 00:00:00+00	DITERIMA	
\.


--
-- Data for Name: penerimaan_barang; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.penerimaan_barang (id_penerimaan, id_pembelian, id_pengguna, nomor_penerimaan, tanggal_penerimaan, catatan) FROM stdin;
3	3	1	GR-20261005-0003	2026-10-05 00:00:00+00	
4	4	1	GR-20261104-0004	2026-11-04 00:00:00+00	
5	4	1	GR-20261104-0005	2026-11-04 00:00:00+00	
\.


--
-- Data for Name: pengaturan_sistem; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pengaturan_sistem (kunci, nilai, diperbarui_pada) FROM stdin;
site_short_name	SIMPAS UMKM	2026-10-04 17:46:48.541249+00
site_tagline	Kendali stok, sensor, dan keputusan usaha dalam satu sistem.	2026-10-04 17:46:48.541249+00
support_email	admin@iotumkm.local	2026-10-04 17:46:48.541249+00
timezone	Asia/Jakarta	2026-10-04 17:46:48.541249+00
manager_name		2026-10-06 03:20:11.3987+00
company_address		2026-10-06 03:20:11.3987+00
contact_phone		2026-10-06 03:20:11.3987+00
notification_email_enabled	true	2026-10-06 15:30:24.795728+00
notify_low_stock	true	2026-10-06 15:30:24.795728+00
notify_iot_alerts	true	2026-10-06 15:30:24.795728+00
daily_digest	false	2026-10-06 15:30:24.795728+00
security_session_minutes	480	2026-10-06 15:30:24.795728+00
security_min_password_length	8	2026-10-06 15:30:24.795728+00
security_location_audit	true	2026-10-06 15:30:24.795728+00
iot_stock_tolerance_percent	5	2026-10-09 09:23:12.605655+00
iot_stock_critical_percent	10	2026-10-09 09:23:12.605655+00
iot_device_offline_minutes	5	2026-10-09 15:44:50.585873+00
iot_validation_temperature_min	-100	2026-10-10 15:36:38.025696+00
iot_validation_temperature_max	150	2026-10-10 15:36:38.025696+00
iot_validation_humidity_min	0	2026-10-10 15:36:38.025696+00
iot_validation_humidity_max	100	2026-10-10 15:36:38.025696+00
iot_validation_weight_min	0	2026-10-10 15:36:38.025696+00
iot_validation_weight_max	1000000	2026-10-10 15:36:38.025696+00
logo_url	/uploads/logo-43cea468321f41a3a956e82da418e2c7.png	2026-11-02 03:08:47.490244+00
favicon_url	/uploads/favicon-b6e998e7828f49f9bd5f2ec8c9ed36a5.png	2026-11-02 03:08:52.819009+00
site_name	Sistem 	2026-11-03 15:43:22.93674+00
\.


--
-- Data for Name: pengguna; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pengguna (id_pengguna, id_role, nama, email, password_hash, is_aktif, terakhir_login, dibuat_pada, diperbarui_pada, deleted_at, deleted_by, is_superadmin, telepon, is_demo) FROM stdin;
2	2	Ratna Pemilik	owner@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$LjAIDX3oOQixcWpPvPQErA$fz2a1TAzkw74cuPAty46XlFRpShPEH9RJqmZMI4J1NE	t	2026-11-04 15:22:02.494029+00	2026-10-04 17:46:48.541249+00	2026-11-04 15:22:02.383087+00	\N	\N	f	\N	t
6	1	Admin SIMPAS	staff@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$9J5mSH0otWcSxtZe6J3+Rw$jnDcL8HpybZvtWO5zVAwODuhx9JHDgjMF7wl3Kzk1yg	t	2026-11-03 16:01:41.652987+00	2026-11-02 08:42:13.736117+00	2026-11-03 16:01:41.527655+00	\N	\N	f	\N	t
3	3	Bima Purchasing	purchasing@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$yYMYmoNQJ+aIPpfBWiJlxg$wM7LBIuBmpuCDIhoJ2X/zOyc5mKJnv1S7BBm5K1u8xs	t	2026-11-04 15:21:34.33069+00	2026-10-04 17:46:48.541249+00	2026-11-04 15:21:34.219642+00	\N	\N	f	\N	t
4	4	Dian Petugas Gudang	gudang@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$LHUqnXxTbSCYQG1CBttiXw$gTDPvOS5jd+Y6jJTe/pwphTQZfSz3quTLGr6uFi4Cy8	t	2026-11-04 15:21:48.205602+00	2026-10-04 17:46:48.541249+00	2026-11-04 15:21:48.09758+00	\N	\N	f	\N	t
5	5	Arif Data Analyst	analyst@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$d5/Cx5coXf4wYejYCcho+Q$sornQmDoe2fAWnGCzW03HjLmmmhAuYhRGbu0PgCzsNg	t	2026-11-04 15:21:54.207356+00	2026-10-04 17:46:48.541249+00	2026-11-04 15:21:54.096314+00	\N	\N	f	\N	t
1	6	Superadmin SIMPAS	admin@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$dISK9cW9xXjSdC0yFUPheA$FdIJiWu00bGGkwCj36v42yM54pFefRQ8j83ElNGUDyo	t	2026-11-29 14:36:27.080057+00	2026-10-04 17:46:48.541249+00	2026-11-29 14:36:26.959137+00	\N	\N	t	\N	t
\.


--
-- Data for Name: penjualan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.penjualan (id_penjualan, id_pelanggan, id_gudang, id_pengguna, nomor_penjualan, tanggal_penjualan, status, catatan) FROM stdin;
1	\N	1	1	SO-20261104-0001	2026-11-04 00:00:00+00	SELESAI	\N
\.


--
-- Data for Name: penyesuaian_stok; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.penyesuaian_stok (id_penyesuaian, nomor_penyesuaian, id_produk, id_gudang, id_pengguna, jenis_penyesuaian, jumlah, alasan, catatan, dibuat_pada) FROM stdin;
3	ADJ-20261005-0003	2	1	1	PENYESUAIAN_MASUK	10000.00	STOCK_OPNAME	sfefs	2026-10-05 04:29:01.702446+00
\.


--
-- Data for Name: perangkat_iot; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.perangkat_iot (id_perangkat, id_gudang, kode_perangkat, nama_perangkat, tipe_perangkat, status, waktu_terakhir_online, deleted_at, deleted_by, firmware_version, alasan_boot, status_sensor, heartbeat_terakhir) FROM stdin;
1	1	ESP32-GD001	ESP32 Gudang Utama	ESP32 DevKit V1	OFFLINE	2026-11-21 14:59:43.100459+00	\N	\N	1.0.0	POWER_ON	{"HUM-001": "DISCONNECTED", "TEMP-001": "DISCONNECTED", "WEIGHT-001": "UNCALIBRATED"}	2026-11-21 15:00:28.356954+00
2	1	IOT-GW-002	Gateway Zona B	ESP32 Gateway	GANGGUAN	2026-10-04 17:39:40.310279+00	2026-11-08 14:49:13.077963+00	1	\N	\N	{}	\N
\.


--
-- Data for Name: pergerakan_stok; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pergerakan_stok (id_pergerakan, id_produk, id_gudang, id_pengguna, id_detail_pembelian, id_detail_penjualan, jenis_pergerakan, jumlah, waktu_pergerakan, keterangan, id_detail_penerimaan, id_penyesuaian) FROM stdin;
5	2	1	1	\N	\N	PENYESUAIAN_MASUK	10000.00	2026-10-05 04:29:01.702446+00	Stock Opname: sfefs	\N	3
7	1	1	1	3	\N	MASUK	1.00	2026-10-05 15:48:28.855633+00	Penerimaan GR-20261005-0003	3	\N
8	2	2	1	4	\N	MASUK	9.00	2026-11-04 15:15:13.008642+00	Penerimaan GR-20261104-0004	4	\N
9	1	2	1	5	\N	MASUK	10.00	2026-11-04 15:15:13.008642+00	Penerimaan GR-20261104-0004	5	\N
10	2	2	1	4	\N	MASUK	1.00	2026-11-04 15:15:35.348552+00	Penerimaan GR-20261104-0005	6	\N
11	2	1	1	\N	1	KELUAR	1.00	2026-11-04 15:16:09.492991+00	Penjualan SO-20261104-0001	\N	\N
\.


--
-- Data for Name: peringatan_sensor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.peringatan_sensor (id_peringatan, id_sensor, waktu_peringatan, nilai, nilai_minimum, nilai_maksimum, jenis_peringatan, pesan, status, ditangani_oleh, ditangani_pada, catatan) FROM stdin;
\.


--
-- Data for Name: permission; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.permission (id_permission, kode, nama, grup) FROM stdin;
1	dashboard.read	Lihat dashboard	Dashboard
2	users.read	Lihat pengguna	Administrasi
3	users.update	Ubah pengguna	Administrasi
4	users.reset_password	Reset password pengguna	Administrasi
5	roles.read	Lihat role dan hak akses	Administrasi
6	roles.update	Ubah hak akses	Administrasi
7	logs.read	Lihat log aktivitas	Administrasi
8	settings.update	Ubah pengaturan aplikasi	Administrasi
9	inventory.read	Lihat persediaan	Persediaan
10	inventory.update	Kelola persediaan	Persediaan
11	purchases.read	Lihat pembelian	Transaksi
12	purchases.update	Kelola pembelian	Transaksi
13	sales.read	Lihat penjualan	Transaksi
14	iot.read	Lihat IoT monitoring	IoT
15	iot.update	Kelola perangkat dan sensor	IoT
16	analytics.read	Lihat predictive analytics	Analytics
17	analytics.update	Jalankan predictive analytics	Analytics
18	reports.read	Lihat dan ekspor laporan	Laporan
19	master.read	Lihat master data	Master Data
20	master.update	Kelola master data	Master Data
21	purchases.create	Buat pembelian	Transaksi
22	purchases.submit	Kirim pesanan pembelian	Transaksi
23	purchases.cancel	Batalkan pembelian	Transaksi
24	receipts.read	Lihat penerimaan barang	Transaksi
25	receipts.create	Catat penerimaan barang	Transaksi
26	inventory.adjust	Buat penyesuaian stok	Persediaan
27	products.deleted.read	Lihat produk dihapus	Produk
28	products.deleted.restore	Pulihkan produk	Produk
29	products.deleted.delete	Hapus permanen produk	Produk
30	categories.deleted.read	Lihat kategori dihapus	Kategori Produk
31	categories.deleted.restore	Pulihkan kategori	Kategori Produk
32	categories.deleted.delete	Hapus permanen kategori	Kategori Produk
33	units.deleted.read	Lihat satuan dihapus	Satuan
34	units.deleted.restore	Pulihkan satuan	Satuan
35	units.deleted.delete	Hapus permanen satuan	Satuan
36	suppliers.deleted.read	Lihat supplier dihapus	Supplier
37	suppliers.deleted.restore	Pulihkan supplier	Supplier
38	suppliers.deleted.delete	Hapus permanen supplier	Supplier
39	warehouses.deleted.read	Lihat gudang dihapus	Gudang
40	warehouses.deleted.restore	Pulihkan gudang	Gudang
41	warehouses.deleted.delete	Hapus permanen gudang	Gudang
42	customers.deleted.read	Lihat pelanggan dihapus	Pelanggan
43	customers.deleted.restore	Pulihkan pelanggan	Pelanggan
44	customers.deleted.delete	Hapus permanen pelanggan	Pelanggan
45	users.deleted.read	Lihat pengguna dihapus	Pengguna
46	users.deleted.restore	Pulihkan pengguna	Pengguna
47	users.deleted.delete	Hapus permanen pengguna	Pengguna
48	sales.create	Buat penjualan	Transaksi
49	sales.update	Ubah penjualan draft	Transaksi
50	sales.complete	Selesaikan penjualan dan keluarkan stok	Transaksi
51	sales.cancel	Batalkan penjualan	Transaksi
53	iot.devices.deleted.read	Lihat perangkat IoT dihapus	IoT - Perangkat
54	iot.devices.deleted.restore	Pulihkan perangkat IoT	IoT - Perangkat
55	iot.devices.deleted.delete	Hapus permanen perangkat IoT	IoT - Perangkat
56	iot.sensors.deleted.read	Lihat sensor dihapus	IoT - Sensor
57	iot.sensors.deleted.restore	Pulihkan sensor	IoT - Sensor
58	iot.sensors.deleted.delete	Hapus permanen sensor	IoT - Sensor
59	iot.thresholds.deleted.read	Lihat ambang sensor dihapus	IoT - Ambang Sensor
60	iot.thresholds.deleted.restore	Pulihkan ambang sensor	IoT - Ambang Sensor
61	iot.thresholds.deleted.delete	Hapus permanen ambang sensor	IoT - Ambang Sensor
62	analytics.models.deleted.read	Lihat model prediksi dihapus	Analitik - Model
63	analytics.models.deleted.restore	Pulihkan model prediksi	Analitik - Model
64	analytics.models.deleted.delete	Hapus permanen model prediksi	Analitik - Model
66	database.manage	Kelola backup dan pemulihan	Administrasi
\.


--
-- Data for Name: produk; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.produk (id_produk, id_kategori, id_satuan, kode_produk, nama_produk, jenis_produk, stok_minimum, is_aktif, deleted_at, deleted_by, toleransi_iot_persen, batas_kritis_iot_persen) FROM stdin;
1	1	1	PRD-BB-001	Tepung Premium	BAHAN_BAKU	50.00	t	\N	\N	\N	\N
2	1	1	PRD-BB-002	Gula Kristal	BAHAN_BAKU	30.00	t	\N	\N	\N	\N
\.


--
-- Data for Name: proses_prediksi; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.proses_prediksi (id_proses_prediksi, id_model, id_pengguna, tanggal_proses, data_mulai, data_sampai, horizon_hari, id_produk, metrik_evaluasi, status, pesan, jumlah_data, jumlah_training, jumlah_testing, training_start, training_end, testing_start, testing_end, evaluation_method, wape, data_quality, historical_points, active_sales_days, coverage_days, possible_outlier_count, model_snapshot, preprocessing_rule) FROM stdin;
\.


--
-- Data for Name: rekomendasi_restok; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rekomendasi_restok (id_rekomendasi, id_hasil_prediksi, id_supplier_produk, jumlah_disarankan, status, alasan, tanggal_rekomendasi) FROM stdin;
\.


--
-- Data for Name: riwayat_backup_database; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.riwayat_backup_database (id_backup, id_pengguna, nama_file, format, ukuran_byte, status, jenis, pesan, dibuat_pada) FROM stdin;
1	6	backup-20261103-154306-139368.mysql.sql	mysql	263095	BERHASIL	MANUAL	33 tabel	2026-11-03 15:43:06.122366+00
\.


--
-- Data for Name: role; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.role (id_role, nama_role, deskripsi) FROM stdin;
1	ADMIN	Hak akses standar untuk Admin
3	PURCHASING	Hak akses standar untuk Purchasing
4	PETUGAS_GUDANG	Hak akses standar untuk Petugas Gudang
5	DATA_ANALYST	Hak akses standar untuk Data Analyst
6	SUPERADMIN	Akun utama sistem dengan akses penuh dan perlindungan permanen
2	OWNER	
\.


--
-- Data for Name: role_permission; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.role_permission (id_role, id_permission) FROM stdin;
1	14
2	14
4	14
1	2
1	3
1	16
2	16
3	16
5	16
1	8
1	18
2	18
5	18
1	11
2	11
3	11
4	11
1	1
2	1
3	1
4	1
5	1
1	13
1	15
4	15
1	4
1	17
5	17
1	10
1	9
2	9
3	9
4	9
5	9
1	7
1	12
3	12
1	20
3	20
4	20
1	19
2	19
3	19
4	19
5	19
1	25
4	25
1	21
3	21
1	22
3	22
1	24
2	24
3	24
4	24
1	23
3	23
1	26
4	26
1	40
1	30
6	1
6	2
6	3
6	4
6	5
6	6
6	7
6	8
6	9
6	10
6	11
6	12
6	13
6	14
6	15
6	16
6	17
6	18
6	19
6	20
6	21
6	22
6	23
6	24
6	25
6	26
6	27
6	28
6	29
6	30
6	31
6	32
6	33
6	34
6	35
6	36
6	37
6	38
6	39
6	40
6	41
6	42
6	43
6	44
6	45
6	46
6	47
1	48
6	48
1	49
6	49
1	50
6	50
1	51
6	51
1	53
6	53
6	54
6	55
1	56
6	56
6	57
6	58
1	59
6	59
6	60
6	61
6	62
6	63
6	64
1	66
6	66
\.


--
-- Data for Name: satuan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.satuan (id_satuan, nama_satuan, simbol, deleted_at, deleted_by) FROM stdin;
1	Kilogram	kg	\N	\N
2	Pcs	pcs	\N	\N
4	Box	Box	\N	\N
\.


--
-- Data for Name: sensor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.sensor (id_sensor, id_perangkat, id_jenis_sensor, id_produk, kode_sensor, nama_sensor, is_aktif, deleted_at, deleted_by, calibrated_at, calibration_factor, calibration_reference, calibration_operator) FROM stdin;
4	1	4	\N	SNS-004	Sensor Getaran Zona A	t	\N	\N	\N	\N	\N	\N
3	1	3	2	SNS-003	Sensor Gas VOC Zona A	t	\N	\N	\N	\N	\N	\N
1	1	1	\N	TEMP-001	Sensor Suhu Zona A	t	\N	\N	\N	\N	\N	\N
2	1	2	\N	HUM-001	Sensor Kelembapan Zona A	t	\N	\N	\N	\N	\N	\N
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
2	1	1	12000.00	3	t
3	1	2	15000.00	3	t
\.


--
-- Name: adjustment_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.adjustment_number_seq', 4, true);


--
-- Name: ambang_sensor_id_ambang_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ambang_sensor_id_ambang_seq', 5, true);


--
-- Name: detail_pembelian_id_detail_pembelian_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.detail_pembelian_id_detail_pembelian_seq', 5, true);


--
-- Name: detail_penerimaan_barang_id_detail_penerimaan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.detail_penerimaan_barang_id_detail_penerimaan_seq', 6, true);


--
-- Name: detail_penjualan_id_detail_penjualan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.detail_penjualan_id_detail_penjualan_seq', 1, true);


--
-- Name: gudang_id_gudang_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.gudang_id_gudang_seq', 2, true);


--
-- Name: hasil_prediksi_id_hasil_prediksi_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.hasil_prediksi_id_hasil_prediksi_seq', 1, false);


--
-- Name: jenis_sensor_id_jenis_sensor_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.jenis_sensor_id_jenis_sensor_seq', 63, true);


--
-- Name: kategori_produk_id_kategori_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.kategori_produk_id_kategori_seq', 32, true);


--
-- Name: log_aktivitas_id_log_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.log_aktivitas_id_log_seq', 1389, true);


--
-- Name: log_ingest_iot_id_log_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.log_ingest_iot_id_log_seq', 30, true);


--
-- Name: model_prediksi_id_model_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.model_prediksi_id_model_seq', 3, true);


--
-- Name: pelanggan_id_pelanggan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pelanggan_id_pelanggan_seq', 1, true);


--
-- Name: pembacaan_sensor_id_pembacaan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pembacaan_sensor_id_pembacaan_seq', 57, true);


--
-- Name: pembelian_id_pembelian_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pembelian_id_pembelian_seq', 4, true);


--
-- Name: penerimaan_barang_id_penerimaan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.penerimaan_barang_id_penerimaan_seq', 5, true);


--
-- Name: pengguna_id_pengguna_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pengguna_id_pengguna_seq', 6, true);


--
-- Name: penjualan_id_penjualan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.penjualan_id_penjualan_seq', 1, true);


--
-- Name: penyesuaian_stok_id_penyesuaian_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.penyesuaian_stok_id_penyesuaian_seq', 4, true);


--
-- Name: perangkat_iot_id_perangkat_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.perangkat_iot_id_perangkat_seq', 30, true);


--
-- Name: pergerakan_stok_id_pergerakan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pergerakan_stok_id_pergerakan_seq', 11, true);


--
-- Name: peringatan_sensor_id_peringatan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.peringatan_sensor_id_peringatan_seq', 3, true);


--
-- Name: permission_id_permission_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.permission_id_permission_seq', 66, true);


--
-- Name: produk_id_produk_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.produk_id_produk_seq', 30, true);


--
-- Name: proses_prediksi_id_proses_prediksi_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.proses_prediksi_id_proses_prediksi_seq', 1, false);


--
-- Name: purchase_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.purchase_number_seq', 4, true);


--
-- Name: receipt_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.receipt_number_seq', 5, true);


--
-- Name: rekomendasi_restok_id_rekomendasi_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.rekomendasi_restok_id_rekomendasi_seq', 1, false);


--
-- Name: riwayat_backup_database_id_backup_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.riwayat_backup_database_id_backup_seq', 1, true);


--
-- Name: role_id_role_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.role_id_role_seq', 6, true);


--
-- Name: sale_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sale_number_seq', 1, true);


--
-- Name: satuan_id_satuan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.satuan_id_satuan_seq', 4, true);


--
-- Name: sensor_id_sensor_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sensor_id_sensor_seq', 60, true);


--
-- Name: supplier_id_supplier_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.supplier_id_supplier_seq', 1, true);


--
-- Name: supplier_produk_id_supplier_produk_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.supplier_produk_id_supplier_produk_seq', 27, true);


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
-- Name: ambang_sensor fk_ambang_sensor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ambang_sensor
    ADD CONSTRAINT fk_ambang_sensor FOREIGN KEY (id_sensor) REFERENCES public.sensor(id_sensor);


--
-- Name: ambang_sensor fk_ambang_sensor_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ambang_sensor
    ADD CONSTRAINT fk_ambang_sensor_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: detail_pembelian fk_detail_pembelian_pembelian; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_pembelian
    ADD CONSTRAINT fk_detail_pembelian_pembelian FOREIGN KEY (id_pembelian) REFERENCES public.pembelian(id_pembelian) ON DELETE CASCADE;


--
-- Name: detail_pembelian fk_detail_pembelian_produk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_pembelian
    ADD CONSTRAINT fk_detail_pembelian_produk FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: detail_penjualan fk_detail_penjualan_penjualan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_penjualan
    ADD CONSTRAINT fk_detail_penjualan_penjualan FOREIGN KEY (id_penjualan) REFERENCES public.penjualan(id_penjualan) ON DELETE CASCADE;


--
-- Name: detail_penjualan fk_detail_penjualan_produk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_penjualan
    ADD CONSTRAINT fk_detail_penjualan_produk FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: gudang fk_gudang_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gudang
    ADD CONSTRAINT fk_gudang_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: hasil_prediksi fk_hasil_prediksi_produk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hasil_prediksi
    ADD CONSTRAINT fk_hasil_prediksi_produk FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: hasil_prediksi fk_hasil_prediksi_proses; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hasil_prediksi
    ADD CONSTRAINT fk_hasil_prediksi_proses FOREIGN KEY (id_proses_prediksi) REFERENCES public.proses_prediksi(id_proses_prediksi);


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
-- Name: pembacaan_sensor fk_pembacaan_sensor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembacaan_sensor
    ADD CONSTRAINT fk_pembacaan_sensor FOREIGN KEY (id_sensor) REFERENCES public.sensor(id_sensor);


--
-- Name: pembelian fk_pembelian_gudang; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembelian
    ADD CONSTRAINT fk_pembelian_gudang FOREIGN KEY (id_gudang) REFERENCES public.gudang(id_gudang);


--
-- Name: pembelian fk_pembelian_pengguna; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembelian
    ADD CONSTRAINT fk_pembelian_pengguna FOREIGN KEY (id_pengguna) REFERENCES public.pengguna(id_pengguna);


--
-- Name: pembelian fk_pembelian_supplier; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembelian
    ADD CONSTRAINT fk_pembelian_supplier FOREIGN KEY (id_supplier) REFERENCES public.supplier(id_supplier);


--
-- Name: pengguna fk_pengguna_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengguna
    ADD CONSTRAINT fk_pengguna_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: pengguna fk_pengguna_role; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengguna
    ADD CONSTRAINT fk_pengguna_role FOREIGN KEY (id_role) REFERENCES public.role(id_role);


--
-- Name: penjualan fk_penjualan_gudang; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penjualan
    ADD CONSTRAINT fk_penjualan_gudang FOREIGN KEY (id_gudang) REFERENCES public.gudang(id_gudang);


--
-- Name: penjualan fk_penjualan_pelanggan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penjualan
    ADD CONSTRAINT fk_penjualan_pelanggan FOREIGN KEY (id_pelanggan) REFERENCES public.pelanggan(id_pelanggan);


--
-- Name: penjualan fk_penjualan_pengguna; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.penjualan
    ADD CONSTRAINT fk_penjualan_pengguna FOREIGN KEY (id_pengguna) REFERENCES public.pengguna(id_pengguna);


--
-- Name: perangkat_iot fk_perangkat_gudang; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.perangkat_iot
    ADD CONSTRAINT fk_perangkat_gudang FOREIGN KEY (id_gudang) REFERENCES public.gudang(id_gudang);


--
-- Name: perangkat_iot fk_perangkat_iot_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.perangkat_iot
    ADD CONSTRAINT fk_perangkat_iot_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: pergerakan_stok fk_pergerakan_detail_pembelian; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT fk_pergerakan_detail_pembelian FOREIGN KEY (id_detail_pembelian) REFERENCES public.detail_pembelian(id_detail_pembelian);


--
-- Name: pergerakan_stok fk_pergerakan_detail_penerimaan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT fk_pergerakan_detail_penerimaan FOREIGN KEY (id_detail_penerimaan) REFERENCES public.detail_penerimaan_barang(id_detail_penerimaan);


--
-- Name: pergerakan_stok fk_pergerakan_detail_penjualan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT fk_pergerakan_detail_penjualan FOREIGN KEY (id_detail_penjualan) REFERENCES public.detail_penjualan(id_detail_penjualan);


--
-- Name: pergerakan_stok fk_pergerakan_gudang; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT fk_pergerakan_gudang FOREIGN KEY (id_gudang) REFERENCES public.gudang(id_gudang);


--
-- Name: pergerakan_stok fk_pergerakan_pengguna; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT fk_pergerakan_pengguna FOREIGN KEY (id_pengguna) REFERENCES public.pengguna(id_pengguna);


--
-- Name: pergerakan_stok fk_pergerakan_penyesuaian; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT fk_pergerakan_penyesuaian FOREIGN KEY (id_penyesuaian) REFERENCES public.penyesuaian_stok(id_penyesuaian);


--
-- Name: pergerakan_stok fk_pergerakan_produk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pergerakan_stok
    ADD CONSTRAINT fk_pergerakan_produk FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: produk fk_produk_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.produk
    ADD CONSTRAINT fk_produk_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: produk fk_produk_kategori; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.produk
    ADD CONSTRAINT fk_produk_kategori FOREIGN KEY (id_kategori) REFERENCES public.kategori_produk(id_kategori);


--
-- Name: produk fk_produk_satuan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.produk
    ADD CONSTRAINT fk_produk_satuan FOREIGN KEY (id_satuan) REFERENCES public.satuan(id_satuan);


--
-- Name: proses_prediksi fk_proses_prediksi_model; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proses_prediksi
    ADD CONSTRAINT fk_proses_prediksi_model FOREIGN KEY (id_model) REFERENCES public.model_prediksi(id_model);


--
-- Name: proses_prediksi fk_proses_prediksi_pengguna; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proses_prediksi
    ADD CONSTRAINT fk_proses_prediksi_pengguna FOREIGN KEY (id_pengguna) REFERENCES public.pengguna(id_pengguna);


--
-- Name: proses_prediksi fk_proses_prediksi_produk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proses_prediksi
    ADD CONSTRAINT fk_proses_prediksi_produk FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: rekomendasi_restok fk_rekomendasi_hasil; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rekomendasi_restok
    ADD CONSTRAINT fk_rekomendasi_hasil FOREIGN KEY (id_hasil_prediksi) REFERENCES public.hasil_prediksi(id_hasil_prediksi);


--
-- Name: rekomendasi_restok fk_rekomendasi_supplier_produk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rekomendasi_restok
    ADD CONSTRAINT fk_rekomendasi_supplier_produk FOREIGN KEY (id_supplier_produk) REFERENCES public.supplier_produk(id_supplier_produk);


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
-- Name: sensor fk_sensor_jenis; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor
    ADD CONSTRAINT fk_sensor_jenis FOREIGN KEY (id_jenis_sensor) REFERENCES public.jenis_sensor(id_jenis_sensor);


--
-- Name: sensor fk_sensor_perangkat; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor
    ADD CONSTRAINT fk_sensor_perangkat FOREIGN KEY (id_perangkat) REFERENCES public.perangkat_iot(id_perangkat);


--
-- Name: sensor fk_sensor_produk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sensor
    ADD CONSTRAINT fk_sensor_produk FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: supplier fk_supplier_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier
    ADD CONSTRAINT fk_supplier_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


--
-- Name: supplier_produk fk_supplier_produk_produk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_produk
    ADD CONSTRAINT fk_supplier_produk_produk FOREIGN KEY (id_produk) REFERENCES public.produk(id_produk);


--
-- Name: supplier_produk fk_supplier_produk_supplier; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_produk
    ADD CONSTRAINT fk_supplier_produk_supplier FOREIGN KEY (id_supplier) REFERENCES public.supplier(id_supplier);


--
-- Name: log_aktivitas log_aktivitas_id_pengguna_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_aktivitas
    ADD CONSTRAINT log_aktivitas_id_pengguna_fkey FOREIGN KEY (id_pengguna) REFERENCES public.pengguna(id_pengguna) ON DELETE SET NULL;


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
-- PostgreSQL database dump complete
--

\unrestrict u4g5NfXFVd85RKG1LyQ8CuJ23KAz0UIjmPFCFDlkaG4wgaesR9XQbB5kRJeCkho

