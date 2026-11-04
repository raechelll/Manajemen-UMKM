-- SIMPAS_BACKUP_SCOPE: FULL
--
-- PostgreSQL database dump
--

\restrict NIMx7GVbYlMEqJ8uoBXz1cEMayQCPaVRKOnEu6djhlmVakoauag8GTdobaC679D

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
DROP INDEX IF EXISTS public.idx_sensor_waktu;
DROP INDEX IF EXISTS public.idx_prediksi_produk_tanggal;
DROP INDEX IF EXISTS public.idx_pergerakan_waktu;
DROP INDEX IF EXISTS public.idx_pergerakan_produk_gudang;
DROP INDEX IF EXISTS public.idx_pembacaan_diterima;
DROP INDEX IF EXISTS public.idx_log_ingest_iot_waktu;
DROP INDEX IF EXISTS public.idx_log_ingest_iot_code;
DROP INDEX IF EXISTS public.idx_hasil_prediksi_produk_tanggal;
DROP INDEX IF EXISTS public.idx_backup_dibuat;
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
    CONSTRAINT chk_model_algoritma CHECK (((algoritma)::text = ANY (ARRAY[('LINEAR_REGRESSION'::character varying)::text, ('RANDOM_FOREST'::character varying)::text, ('ARIMA'::character varying)::text])))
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
    CONSTRAINT chk_pembacaan_status CHECK (((status_pembacaan)::text = ANY (ARRAY[('OK'::character varying)::text, ('ERROR'::character varying)::text, ('NO_DATA'::character varying)::text]))),
    CONSTRAINT chk_pembacaan_sumber CHECK (((sumber_data)::text = ANY (ARRAY[('IOT'::character varying)::text, ('SIMULASI'::character varying)::text, ('MANUAL'::character varying)::text])))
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
    CONSTRAINT chk_pembelian_status CHECK (((status)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('DIPESAN'::character varying)::text, ('DITERIMA'::character varying)::text, ('DIBATALKAN'::character varying)::text])))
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
    is_superadmin boolean NOT NULL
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
    CONSTRAINT chk_penjualan_status CHECK (((status)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('SELESAI'::character varying)::text, ('DIBATALKAN'::character varying)::text])))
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
    CONSTRAINT chk_pergerakan_jenis CHECK (((jenis_pergerakan)::text = ANY (ARRAY[('MASUK'::character varying)::text, ('KELUAR'::character varying)::text, ('PENYESUAIAN_MASUK'::character varying)::text, ('PENYESUAIAN_KELUAR'::character varying)::text]))),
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
    stok_minimum numeric(15,2) DEFAULT 0 NOT NULL,
    is_aktif boolean DEFAULT true NOT NULL,
    deleted_at timestamp with time zone,
    deleted_by integer,
    toleransi_iot_persen numeric(6,2),
    batas_kritis_iot_persen numeric(6,2),
    CONSTRAINT chk_produk_jenis CHECK (((jenis_produk)::text = ANY (ARRAY[('BAHAN_BAKU'::character varying)::text, ('BARANG_JADI'::character varying)::text, ('KEMASAN'::character varying)::text]))),
    CONSTRAINT chk_produk_kritis_iot CHECK (((batas_kritis_iot_persen IS NULL) OR ((batas_kritis_iot_persen > (0)::numeric) AND (batas_kritis_iot_persen <= (100)::numeric)))),
    CONSTRAINT chk_produk_stok_minimum CHECK ((stok_minimum >= (0)::numeric)),
    CONSTRAINT chk_produk_toleransi_iot CHECK (((toleransi_iot_persen IS NULL) OR ((toleransi_iot_persen > (0)::numeric) AND (toleransi_iot_persen <= (100)::numeric))))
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
    CONSTRAINT chk_proses_status CHECK (((status)::text = ANY (ARRAY[('SELESAI'::character varying)::text, ('GAGAL'::character varying)::text])))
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
    CONSTRAINT chk_rekomendasi_status CHECK (((status)::text = ANY (ARRAY[('BARU'::character varying)::text, ('DISETUJUI'::character varying)::text, ('DITOLAK'::character varying)::text, ('DIPROSES'::character varying)::text])))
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
            WHEN ((ps.jenis_pergerakan)::text = ANY (ARRAY[('MASUK'::character varying)::text, ('PENYESUAIAN_MASUK'::character varying)::text])) THEN ps.jumlah
            WHEN ((ps.jenis_pergerakan)::text = ANY (ARRAY[('KELUAR'::character varying)::text, ('PENYESUAIAN_KELUAR'::character varying)::text])) THEN (- ps.jumlah)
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
\.


--
-- Data for Name: detail_pembelian; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.detail_pembelian (id_detail_pembelian, id_pembelian, id_produk, jumlah, harga_satuan) FROM stdin;
3	3	1	1.00	12000.00
4	4	27	10.00	1000.00
5	5	28	5.00	1000.00
6	6	29	10.00	1000.00
7	7	30	10.00	1000.00
8	8	31	5.00	1000.00
9	9	32	10.00	1000.00
10	10	33	10.00	1000.00
11	11	34	5.00	1000.00
12	12	35	10.00	1000.00
13	13	36	50.00	1000.00
14	14	36	37.00	1000.00
15	15	37	2.00	1000.00
\.


--
-- Data for Name: detail_penerimaan_barang; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.detail_penerimaan_barang (id_detail_penerimaan, id_penerimaan, id_detail_pembelian, jumlah_diterima) FROM stdin;
3	3	3	1.00
4	4	4	4.00
5	5	4	6.00
6	6	5	3.00
7	7	6	10.00
8	8	7	4.00
9	9	7	6.00
10	10	8	3.00
11	11	9	10.00
12	12	10	4.00
13	13	10	6.00
14	14	11	3.00
15	15	12	10.00
16	16	13	50.00
\.


--
-- Data for Name: detail_penjualan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.detail_penjualan (id_detail_penjualan, id_penjualan, id_produk, jumlah, harga_satuan) FROM stdin;
1	1	29	8.00	2000.00
2	2	29	8.00	2000.00
3	3	32	8.00	2000.00
4	4	32	8.00	2000.00
5	5	35	8.00	2000.00
6	6	35	8.00	2000.00
7	7	36	1.00	2000.00
8	8	36	1.00	2000.00
9	9	36	1.00	2000.00
10	10	36	1.00	2000.00
11	11	36	1.00	2000.00
12	12	36	1.00	2000.00
13	13	36	1.00	2000.00
14	14	36	1.00	2000.00
15	15	36	1.00	2000.00
16	16	36	1.00	2000.00
17	17	36	1.00	2000.00
18	18	36	1.00	2000.00
19	19	36	1.00	2000.00
20	20	36	1.00	2000.00
21	21	36	1.00	2000.00
22	22	36	1.00	2000.00
23	23	36	1.00	2000.00
24	24	36	1.00	2000.00
25	25	36	1.00	2000.00
26	26	36	1.00	2000.00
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
1	1	36	2026-10-11	1.00	0.85	1.15
2	1	36	2026-10-12	1.00	0.85	1.15
3	1	36	2026-10-13	1.00	0.85	1.15
4	1	36	2026-10-14	1.00	0.85	1.15
5	1	36	2026-10-15	1.00	0.85	1.15
6	1	36	2026-10-16	1.00	0.85	1.15
7	1	36	2026-10-17	1.00	0.85	1.15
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
56	Weight Test 91AACD49	kg
57	Weight Test D190B0DE	kg
58	Weight Test E49D356C	kg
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
538	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:25:49.718294+00	\N	\N
539	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:25:49.874179+00	\N	\N
540	3	CREATE	pembelian	Membuat pembelian PO-20261011-0004	testclient	2026-10-11 15:25:50.206079+00	\N	\N
541	3	SUBMIT	pembelian	Mengirim pesanan PO-20261011-0004	testclient	2026-10-11 15:25:50.246459+00	\N	\N
542	4	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261011-0004 untuk PO-20261011-0004	testclient	2026-10-11 15:25:50.30776+00	\N	\N
543	4	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261011-0005 untuk PO-20261011-0004	testclient	2026-10-11 15:25:50.347576+00	\N	\N
544	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:25:50.410613+00	\N	\N
545	3	CREATE	pembelian	Membuat pembelian PO-20261011-0005	testclient	2026-10-11 15:25:50.525496+00	\N	\N
546	3	SUBMIT	pembelian	Mengirim pesanan PO-20261011-0005	testclient	2026-10-11 15:25:50.55115+00	\N	\N
547	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:25:50.60264+00	\N	\N
548	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:25:50.6187+00	\N	\N
549	4	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261011-0006 untuk PO-20261011-0005	testclient	2026-10-11 15:25:50.744456+00	\N	\N
550	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:25:50.820913+00	\N	\N
551	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:25:50.94321+00	\N	\N
552	3	CREATE	pembelian	Membuat pembelian PO-20261011-0006	testclient	2026-10-11 15:25:51.058512+00	\N	\N
553	3	SUBMIT	pembelian	Mengirim pesanan PO-20261011-0006	testclient	2026-10-11 15:25:51.087608+00	\N	\N
554	4	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261011-0007 untuk PO-20261011-0006	testclient	2026-10-11 15:25:51.129865+00	\N	\N
555	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:25:51.157343+00	\N	\N
556	2	CREATE	penjualan	Membuat penjualan SO-20261011-0001	testclient	2026-10-11 15:25:51.321692+00	\N	\N
557	2	CREATE	penjualan	Membuat penjualan SO-20261011-0002	testclient	2026-10-11 15:25:51.349228+00	\N	\N
558	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:25:51.397686+00	\N	\N
559	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:25:51.401769+00	\N	\N
560	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0002 dan mencatat stok keluar	testclient	2026-10-11 15:25:51.591715+00	\N	\N
561	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:25:51.68804+00	\N	\N
562	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:25:51.841874+00	\N	\N
563	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:25:52.03705+00	\N	\N
564	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:25:52.21298+00	\N	\N
565	1	LOGOUT	auth	Keluar dari sistem	testclient	2026-10-11 15:25:52.364708+00	\N	\N
566	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:29:08.212375+00	\N	\N
567	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:29:08.362367+00	\N	\N
568	3	CREATE	pembelian	Membuat pembelian PO-20261011-0007	testclient	2026-10-11 15:29:08.677599+00	\N	\N
569	3	SUBMIT	pembelian	Mengirim pesanan PO-20261011-0007	testclient	2026-10-11 15:29:08.713087+00	\N	\N
570	4	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261011-0008 untuk PO-20261011-0007	testclient	2026-10-11 15:29:08.769849+00	\N	\N
571	4	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261011-0009 untuk PO-20261011-0007	testclient	2026-10-11 15:29:08.803729+00	\N	\N
572	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:29:08.866374+00	\N	\N
573	3	CREATE	pembelian	Membuat pembelian PO-20261011-0008	testclient	2026-10-11 15:29:08.983812+00	\N	\N
574	3	SUBMIT	pembelian	Mengirim pesanan PO-20261011-0008	testclient	2026-10-11 15:29:09.008168+00	\N	\N
575	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:29:09.055037+00	\N	\N
576	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:29:09.069009+00	\N	\N
577	4	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261011-0010 untuk PO-20261011-0008	testclient	2026-10-11 15:29:09.193805+00	\N	\N
578	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:29:09.261944+00	\N	\N
579	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:29:09.368635+00	\N	\N
580	3	CREATE	pembelian	Membuat pembelian PO-20261011-0009	testclient	2026-10-11 15:29:09.480474+00	\N	\N
581	3	SUBMIT	pembelian	Mengirim pesanan PO-20261011-0009	testclient	2026-10-11 15:29:09.508601+00	\N	\N
582	4	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261011-0011 untuk PO-20261011-0009	testclient	2026-10-11 15:29:09.54987+00	\N	\N
583	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:29:09.577636+00	\N	\N
584	2	CREATE	penjualan	Membuat penjualan SO-20261011-0003	testclient	2026-10-11 15:29:09.722615+00	\N	\N
586	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:29:09.784549+00	\N	\N
589	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:29:10.021808+00	\N	\N
591	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:29:10.291074+00	\N	\N
593	1	LOGOUT	auth	Keluar dari sistem	testclient	2026-10-11 15:29:10.613374+00	\N	\N
585	2	CREATE	penjualan	Membuat penjualan SO-20261011-0004	testclient	2026-10-11 15:29:09.750086+00	\N	\N
587	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:29:09.784975+00	\N	\N
588	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0004 dan mencatat stok keluar	testclient	2026-10-11 15:29:09.943022+00	\N	\N
590	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:29:10.14706+00	\N	\N
592	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:29:10.460046+00	\N	\N
594	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:22.548475+00	\N	\N
595	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:22.713429+00	\N	\N
596	3	CREATE	pembelian	Membuat pembelian PO-20261011-0010	testclient	2026-10-11 15:52:23.023095+00	\N	\N
597	3	SUBMIT	pembelian	Mengirim pesanan PO-20261011-0010	testclient	2026-10-11 15:52:23.064514+00	\N	\N
598	4	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261011-0012 untuk PO-20261011-0010	testclient	2026-10-11 15:52:23.118782+00	\N	\N
599	4	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261011-0013 untuk PO-20261011-0010	testclient	2026-10-11 15:52:23.155333+00	\N	\N
600	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:23.22144+00	\N	\N
601	3	CREATE	pembelian	Membuat pembelian PO-20261011-0011	testclient	2026-10-11 15:52:23.347119+00	\N	\N
602	3	SUBMIT	pembelian	Mengirim pesanan PO-20261011-0011	testclient	2026-10-11 15:52:23.371767+00	\N	\N
603	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:23.418737+00	\N	\N
604	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:23.432347+00	\N	\N
605	4	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261011-0014 untuk PO-20261011-0011	testclient	2026-10-11 15:52:23.574756+00	\N	\N
606	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:23.661242+00	\N	\N
607	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:23.778309+00	\N	\N
608	3	CREATE	pembelian	Membuat pembelian PO-20261011-0012	testclient	2026-10-11 15:52:23.889219+00	\N	\N
609	3	SUBMIT	pembelian	Mengirim pesanan PO-20261011-0012	testclient	2026-10-11 15:52:23.917784+00	\N	\N
610	4	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261011-0015 untuk PO-20261011-0012	testclient	2026-10-11 15:52:23.958499+00	\N	\N
611	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:23.984047+00	\N	\N
612	2	CREATE	penjualan	Membuat penjualan SO-20261011-0005	testclient	2026-10-11 15:52:24.132161+00	\N	\N
613	2	CREATE	penjualan	Membuat penjualan SO-20261011-0006	testclient	2026-10-11 15:52:24.161054+00	\N	\N
614	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:24.193959+00	\N	\N
615	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:24.19333+00	\N	\N
616	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0006 dan mencatat stok keluar	testclient	2026-10-11 15:52:24.330757+00	\N	\N
617	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:24.426714+00	\N	\N
618	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:24.553192+00	\N	\N
619	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:24.69828+00	\N	\N
620	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:24.881373+00	\N	\N
621	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:25.028678+00	\N	\N
622	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:25.166668+00	\N	\N
623	1	LOGOUT	auth	Keluar dari sistem	testclient	2026-10-11 15:52:25.30108+00	\N	\N
624	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:25.347763+00	\N	\N
625	4	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:25.471999+00	\N	\N
626	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:25.607973+00	\N	\N
627	5	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:25.740208+00	\N	\N
628	3	CREATE	pembelian	Membuat pembelian PO-20261011-0013	testclient	2026-10-11 15:52:25.873718+00	\N	\N
629	3	SUBMIT	pembelian	Mengirim pesanan PO-20261011-0013	testclient	2026-10-11 15:52:25.902238+00	\N	\N
630	4	RECEIVE	penerimaan_barang	Mencatat penerimaan GR-20261011-0016 untuk PO-20261011-0013	testclient	2026-10-11 15:52:25.953134+00	\N	\N
631	2	CREATE	penjualan	Membuat penjualan SO-20261011-0007	testclient	2026-10-11 15:52:25.988341+00	\N	\N
632	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0007 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.017524+00	\N	\N
633	2	CREATE	penjualan	Membuat penjualan SO-20261011-0008	testclient	2026-10-11 15:52:26.045797+00	\N	\N
634	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0008 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.073407+00	\N	\N
635	2	CREATE	penjualan	Membuat penjualan SO-20261011-0009	testclient	2026-10-11 15:52:26.101903+00	\N	\N
636	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0009 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.12833+00	\N	\N
637	2	CREATE	penjualan	Membuat penjualan SO-20261011-0010	testclient	2026-10-11 15:52:26.156166+00	\N	\N
638	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0010 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.183921+00	\N	\N
639	2	CREATE	penjualan	Membuat penjualan SO-20261011-0011	testclient	2026-10-11 15:52:26.208073+00	\N	\N
640	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0011 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.231494+00	\N	\N
641	2	CREATE	penjualan	Membuat penjualan SO-20261011-0012	testclient	2026-10-11 15:52:26.252938+00	\N	\N
642	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0012 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.277335+00	\N	\N
643	2	CREATE	penjualan	Membuat penjualan SO-20261011-0013	testclient	2026-10-11 15:52:26.302184+00	\N	\N
644	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0013 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.324997+00	\N	\N
645	2	CREATE	penjualan	Membuat penjualan SO-20261011-0014	testclient	2026-10-11 15:52:26.346479+00	\N	\N
646	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0014 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.367585+00	\N	\N
647	2	CREATE	penjualan	Membuat penjualan SO-20261011-0015	testclient	2026-10-11 15:52:26.389087+00	\N	\N
648	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0015 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.410538+00	\N	\N
649	2	CREATE	penjualan	Membuat penjualan SO-20261011-0016	testclient	2026-10-11 15:52:26.433218+00	\N	\N
650	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0016 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.45525+00	\N	\N
651	2	CREATE	penjualan	Membuat penjualan SO-20261011-0017	testclient	2026-10-11 15:52:26.479292+00	\N	\N
652	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0017 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.500642+00	\N	\N
653	2	CREATE	penjualan	Membuat penjualan SO-20261011-0018	testclient	2026-10-11 15:52:26.523958+00	\N	\N
654	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0018 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.547568+00	\N	\N
655	2	CREATE	penjualan	Membuat penjualan SO-20261011-0019	testclient	2026-10-11 15:52:26.568222+00	\N	\N
656	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0019 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.588033+00	\N	\N
657	2	CREATE	penjualan	Membuat penjualan SO-20261011-0020	testclient	2026-10-11 15:52:26.609093+00	\N	\N
659	2	CREATE	penjualan	Membuat penjualan SO-20261011-0021	testclient	2026-10-11 15:52:26.652529+00	\N	\N
661	2	CREATE	penjualan	Membuat penjualan SO-20261011-0022	testclient	2026-10-11 15:52:26.695579+00	\N	\N
663	2	CREATE	penjualan	Membuat penjualan SO-20261011-0023	testclient	2026-10-11 15:52:26.73898+00	\N	\N
665	2	CREATE	penjualan	Membuat penjualan SO-20261011-0024	testclient	2026-10-11 15:52:26.783454+00	\N	\N
667	2	CREATE	penjualan	Membuat penjualan SO-20261011-0025	testclient	2026-10-11 15:52:26.824824+00	\N	\N
669	2	CREATE	penjualan	Membuat penjualan SO-20261011-0026	testclient	2026-10-11 15:52:26.867829+00	\N	\N
671	5	RUN_PREDICTION	proses_prediksi	Menjalankan Demand Linear V1 untuk Acceptance end-to-end T-END--8b9045bd	testclient	2026-10-11 15:52:27.063175+00	\N	\N
676	3	SUBMIT	pembelian	Mengirim pesanan PO-20261011-0015	testclient	2026-10-11 15:52:27.469684+00	\N	\N
677	1	PRODUK_DELETE	produk	Memindahkan T-DELE-2d8d288e ke data dihapus	testclient	2026-10-11 15:52:27.526037+00	\N	\N
681	1	CREATE	kategori_produk	Menambah kategori Unused bdb6bf57	testclient	2026-10-11 15:52:27.643977+00	\N	\N
683	1	KATEGORI_PRODUK_DELETE_PERMANENT	kategori_produk	Menghapus permanen Unused bdb6bf57	testclient	2026-10-11 15:52:27.694316+00	\N	\N
684	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:27.804456+00	\N	\N
685	2	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:27.921952+00	\N	\N
686	1	DATABASE_BACKUP_FAILED	database	Backup PostgreSQL gagal: simulated pg_dump failure	testclient	2026-10-11 15:52:28.210371+00	\N	\N
687	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:28.2432+00	\N	\N
688	1	DATABASE_BACKUP	database	Membuat backup postgresql untuk 33 tabel: ambang_sensor, detail_pembelian, detail_penerimaan_barang, detail_penjualan, gudang, hasil_prediksi, jenis_sensor, kategori_produk, log_aktivitas, log_ingest_iot, model_prediksi, pelanggan, pembacaan_sensor, pembelian, penerimaan_barang, pengaturan_sistem, pengguna, penjualan, penyesuaian_stok, perangkat_iot, pergerakan_stok, peringatan_sensor, permission, produk, proses_prediksi, rekomendasi_restok, riwayat_backup_database, role, role_permission, satuan, sensor, supplier, supplier_produk	testclient	2026-10-11 15:52:28.362306+00	\N	\N
658	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0020 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.631212+00	\N	\N
660	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0021 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.674185+00	\N	\N
662	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0022 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.715975+00	\N	\N
664	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0023 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.762217+00	\N	\N
666	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0024 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.803945+00	\N	\N
668	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0025 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.845388+00	\N	\N
670	2	COMPLETE	penjualan	Menyelesaikan SO-20261011-0026 dan mencatat stok keluar	testclient	2026-10-11 15:52:26.887633+00	\N	\N
672	3	CREATE_PURCHASE	rekomendasi_restok	Membuat PO-20261011-0014 dari rekomendasi 1	testclient	2026-10-11 15:52:27.137256+00	\N	\N
673	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:27.190178+00	\N	\N
674	3	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:52:27.327399+00	\N	\N
675	3	CREATE	pembelian	Membuat pembelian PO-20261011-0015	testclient	2026-10-11 15:52:27.447162+00	\N	\N
679	1	PRODUK_DELETE	produk	Memindahkan T-REST-832802dd ke data dihapus	testclient	2026-10-11 15:52:27.589741+00	\N	\N
682	1	KATEGORI_PRODUK_DELETE	kategori_produk	Memindahkan Unused bdb6bf57 ke data dihapus	testclient	2026-10-11 15:52:27.668833+00	\N	\N
689	1	DATABASE_RESTORE	database	Restore database dari backup-20261011-155228.postgresql.sql; backup pengaman before-restore-20261011-155229.postgresql.sql	testclient	2026-10-11 15:52:29.94801+00	\N	\N
690	1	LOGIN	auth	Berhasil masuk ke sistem	testclient	2026-10-11 15:54:52.37051+00	\N	\N
691	1	DATABASE_BACKUP	database	Membuat backup postgresql untuk 33 tabel: ambang_sensor, detail_pembelian, detail_penerimaan_barang, detail_penjualan, gudang, hasil_prediksi, jenis_sensor, kategori_produk, log_aktivitas, log_ingest_iot, model_prediksi, pelanggan, pembacaan_sensor, pembelian, penerimaan_barang, pengaturan_sistem, pengguna, penjualan, penyesuaian_stok, perangkat_iot, pergerakan_stok, peringatan_sensor, permission, produk, proses_prediksi, rekomendasi_restok, riwayat_backup_database, role, role_permission, satuan, sensor, supplier, supplier_produk	testclient	2026-10-11 15:54:52.871037+00	\N	\N
\.


--
-- Data for Name: log_ingest_iot; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.log_ingest_iot (id_log, topic, kode_perangkat, kode_sensor, error_code, detail, payload_preview, dibuat_pada) FROM stdin;
1	iotumkm/ESP32-D190B0DE/WEIGHT-D190B0DE	ESP32-D190B0DE	WEIGHT-D190B0DE	MQTT_VALUE_OUT_OF_RANGE	Nilai 1000001 di luar rentang valid untuk Weight Test D190B0DE		2026-10-11 15:29:10.686898+00
2	iotumkm/ESP32-D190B0DE/UNKNOWN	ESP32-D190B0DE	UNKNOWN	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-10-11 15:29:10.696363+00
3	iotumkm/ESP32-D190B0DE/WEIGHT-D190B0DE	ESP32-D190B0DE	WEIGHT-D190B0DE	MQTT_PAYLOAD_INVALID	[<class 'decimal.ConversionSyntax'>]	not-a-number	2026-10-11 15:29:10.701072+00
4	iotumkm/ESP32-E49D356C/WEIGHT-E49D356C	ESP32-E49D356C	WEIGHT-E49D356C	MQTT_VALUE_OUT_OF_RANGE	Nilai 1000001 di luar rentang valid untuk Weight Test E49D356C		2026-10-11 15:52:27.773743+00
5	iotumkm/ESP32-E49D356C/UNKNOWN	ESP32-E49D356C	UNKNOWN	MQTT_SENSOR_UNKNOWN	Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok		2026-10-11 15:52:27.781171+00
6	iotumkm/ESP32-E49D356C/WEIGHT-E49D356C	ESP32-E49D356C	WEIGHT-E49D356C	MQTT_PAYLOAD_INVALID	[<class 'decimal.ConversionSyntax'>]	not-a-number	2026-10-11 15:52:27.785221+00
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
11	54	8.7000	2026-10-11 15:27:10.651875+00	IOT	12345.0000	msg-1f32e4eb-febc-4fb9-a1c7-05cc010d3f0b	2026-10-11 15:29:10.653053+00	OK
13	54	\N	2026-10-11 15:29:10.678562+00	IOT	\N	err-2a77c8fb-64c3-499a-8bc4-2d105c4a9979	2026-10-11 15:29:10.677347+00	ERROR
14	55	8.7000	2026-10-11 15:50:27.73507+00	IOT	12345.0000	msg-33b5c048-53da-4f5f-a990-3e183d578c30	2026-10-11 15:52:27.736211+00	OK
16	55	\N	2026-10-11 15:52:27.766323+00	IOT	\N	err-c96164be-60cd-4149-ad19-69e3581cd184	2026-10-11 15:52:27.764941+00	ERROR
\.


--
-- Data for Name: pembelian; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pembelian (id_pembelian, id_supplier, id_gudang, id_pengguna, nomor_pembelian, tanggal_pembelian, status, catatan) FROM stdin;
3	1	1	1	PO-20261005-0003	2026-10-05 00:00:00+00	DITERIMA	aaaa
4	1	1	3	PO-20261011-0004	2026-10-11 00:00:00+00	DITERIMA	Automated acceptance test
5	1	1	3	PO-20261011-0005	2026-10-11 00:00:00+00	DIPESAN	Automated acceptance test
6	1	1	3	PO-20261011-0006	2026-10-11 00:00:00+00	DITERIMA	Automated acceptance test
7	1	1	3	PO-20261011-0007	2026-10-11 00:00:00+00	DITERIMA	Automated acceptance test
8	1	1	3	PO-20261011-0008	2026-10-11 00:00:00+00	DIPESAN	Automated acceptance test
9	1	1	3	PO-20261011-0009	2026-10-11 00:00:00+00	DITERIMA	Automated acceptance test
10	1	1	3	PO-20261011-0010	2026-10-11 00:00:00+00	DITERIMA	Automated acceptance test
11	1	1	3	PO-20261011-0011	2026-10-11 00:00:00+00	DIPESAN	Automated acceptance test
12	1	1	3	PO-20261011-0012	2026-10-11 00:00:00+00	DITERIMA	Automated acceptance test
13	1	1	3	PO-20261011-0013	2026-10-11 00:00:00+00	DITERIMA	Automated acceptance test
14	1	1	3	PO-20261011-0014	2026-10-11 00:00:00+00	DRAFT	Dibuat dari rekomendasi restok #1
15	1	1	3	PO-20261011-0015	2026-10-11 00:00:00+00	DIPESAN	Automated acceptance test
\.


--
-- Data for Name: penerimaan_barang; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.penerimaan_barang (id_penerimaan, id_pembelian, id_pengguna, nomor_penerimaan, tanggal_penerimaan, catatan) FROM stdin;
3	3	1	GR-20261005-0003	2026-10-05 00:00:00+00	
4	4	4	GR-20261011-0004	2026-10-11 00:00:00+00	Automated acceptance test
5	4	4	GR-20261011-0005	2026-10-11 00:00:00+00	Automated acceptance test
6	5	4	GR-20261011-0006	2026-10-11 00:00:00+00	Automated acceptance test
7	6	4	GR-20261011-0007	2026-10-11 00:00:00+00	Automated acceptance test
8	7	4	GR-20261011-0008	2026-10-11 00:00:00+00	Automated acceptance test
9	7	4	GR-20261011-0009	2026-10-11 00:00:00+00	Automated acceptance test
10	8	4	GR-20261011-0010	2026-10-11 00:00:00+00	Automated acceptance test
11	9	4	GR-20261011-0011	2026-10-11 00:00:00+00	Automated acceptance test
12	10	4	GR-20261011-0012	2026-10-11 00:00:00+00	Automated acceptance test
13	10	4	GR-20261011-0013	2026-10-11 00:00:00+00	Automated acceptance test
14	11	4	GR-20261011-0014	2026-10-11 00:00:00+00	Automated acceptance test
15	12	4	GR-20261011-0015	2026-10-11 00:00:00+00	Automated acceptance test
16	13	4	GR-20261011-0016	2026-10-11 00:00:00+00	Automated acceptance test
\.


--
-- Data for Name: pengaturan_sistem; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pengaturan_sistem (kunci, nilai, diperbarui_pada) FROM stdin;
site_name	Sistem Manajemen Rantai Pasok UMKM	2026-10-04 17:46:48.541249+00
site_short_name	SIMPAS UMKM	2026-10-04 17:46:48.541249+00
site_tagline	Kendali stok, sensor, dan keputusan usaha dalam satu sistem.	2026-10-04 17:46:48.541249+00
support_email	admin@iotumkm.local	2026-10-04 17:46:48.541249+00
timezone	Asia/Jakarta	2026-10-04 17:46:48.541249+00
manager_name		2026-10-06 03:20:11.3987+00
company_address		2026-10-06 03:20:11.3987+00
contact_phone		2026-10-06 03:20:11.3987+00
logo_url		2026-10-06 03:20:11.3987+00
favicon_url		2026-10-06 03:20:11.3987+00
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
restore-marker-5514afdd-bf1d-4e7d-8a36-0d7ee9c6909e	must disappear	2026-10-11 15:52:28.956882+00
restore-marker-3de915ee-7889-496a-a18b-8cc531fb6ce4	must disappear	2026-10-11 15:54:53.349372+00
\.


--
-- Data for Name: pengguna; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pengguna (id_pengguna, id_role, nama, email, password_hash, is_aktif, terakhir_login, dibuat_pada, diperbarui_pada, deleted_at, deleted_by, is_superadmin) FROM stdin;
5	5	Arif Data Analyst	analyst@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$d5/Cx5coXf4wYejYCcho+Q$sornQmDoe2fAWnGCzW03HjLmmmhAuYhRGbu0PgCzsNg	t	2026-10-11 15:52:25.844533+00	2026-10-04 17:46:48.541249+00	2026-10-11 15:52:25.740208+00	\N	\N	f
3	3	Bima Purchasing	purchasing@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$yYMYmoNQJ+aIPpfBWiJlxg$wM7LBIuBmpuCDIhoJ2X/zOyc5mKJnv1S7BBm5K1u8xs	t	2026-10-11 15:52:27.42891+00	2026-10-04 17:46:48.541249+00	2026-10-11 15:52:27.327399+00	\N	\N	f
2	2	Ratna Pemilik	owner@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$LjAIDX3oOQixcWpPvPQErA$fz2a1TAzkw74cuPAty46XlFRpShPEH9RJqmZMI4J1NE	t	2026-10-11 15:52:28.026449+00	2026-10-04 17:46:48.541249+00	2026-10-11 15:52:27.921952+00	\N	\N	f
1	6	Superadmin SIMPAS	admin@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$dISK9cW9xXjSdC0yFUPheA$FdIJiWu00bGGkwCj36v42yM54pFefRQ8j83ElNGUDyo	t	2026-10-11 15:54:52.490465+00	2026-10-04 17:46:48.541249+00	2026-10-11 15:54:52.37051+00	\N	\N	t
4	4	Dian Petugas Gudang	gudang@iotumkm.local	$argon2id$v=19$m=65536,t=3,p=4$LHUqnXxTbSCYQG1CBttiXw$gTDPvOS5jd+Y6jJTe/pwphTQZfSz3quTLGr6uFi4Cy8	t	2026-10-11 15:52:25.577166+00	2026-10-04 17:46:48.541249+00	2026-10-11 15:52:25.471999+00	\N	\N	f
\.


--
-- Data for Name: penjualan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.penjualan (id_penjualan, id_pelanggan, id_gudang, id_pengguna, nomor_penjualan, tanggal_penjualan, status, catatan) FROM stdin;
1	\N	1	2	SO-20261011-0001	2026-10-11 00:00:00+00	DRAFT	Concurrent sale acceptance test
2	\N	1	2	SO-20261011-0002	2026-10-11 00:00:00+00	SELESAI	Concurrent sale acceptance test
3	\N	1	2	SO-20261011-0003	2026-10-11 00:00:00+00	DRAFT	Concurrent sale acceptance test
4	\N	1	2	SO-20261011-0004	2026-10-11 00:00:00+00	SELESAI	Concurrent sale acceptance test
5	\N	1	2	SO-20261011-0005	2026-10-11 00:00:00+00	DRAFT	Concurrent sale acceptance test
6	\N	1	2	SO-20261011-0006	2026-10-11 00:00:00+00	SELESAI	Concurrent sale acceptance test
7	\N	1	2	SO-20261011-0007	2026-09-21 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
8	\N	1	2	SO-20261011-0008	2026-09-22 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
9	\N	1	2	SO-20261011-0009	2026-09-23 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
10	\N	1	2	SO-20261011-0010	2026-09-24 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
11	\N	1	2	SO-20261011-0011	2026-09-25 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
12	\N	1	2	SO-20261011-0012	2026-09-26 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
13	\N	1	2	SO-20261011-0013	2026-09-27 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
14	\N	1	2	SO-20261011-0014	2026-09-28 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
15	\N	1	2	SO-20261011-0015	2026-09-29 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
16	\N	1	2	SO-20261011-0016	2026-09-30 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
17	\N	1	2	SO-20261011-0017	2026-10-01 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
18	\N	1	2	SO-20261011-0018	2026-10-02 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
19	\N	1	2	SO-20261011-0019	2026-10-03 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
20	\N	1	2	SO-20261011-0020	2026-10-04 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
21	\N	1	2	SO-20261011-0021	2026-10-05 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
22	\N	1	2	SO-20261011-0022	2026-10-06 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
23	\N	1	2	SO-20261011-0023	2026-10-07 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
24	\N	1	2	SO-20261011-0024	2026-10-08 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
25	\N	1	2	SO-20261011-0025	2026-10-09 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
26	\N	1	2	SO-20261011-0026	2026-10-10 00:00:00+00	SELESAI	[AUTOMATED-ACCEPTANCE] chronological history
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
2	1	IOT-GW-002	Gateway Zona B	ESP32 Gateway	GANGGUAN	2026-10-04 17:39:40.310279+00	\N	\N	\N	\N	{}	\N
1	1	IOT-GW-001	Gateway Gudang Utama	ESP32 Gateway	OFFLINE	2026-10-09 05:31:30.470529+00	\N	\N	\N	\N	{}	\N
27	1	ESP32-91AACD49	ESP32-91AACD49	ESP32	OFFLINE	\N	\N	\N	\N	\N	{}	\N
28	1	ESP32-D190B0DE	ESP32-D190B0DE	ESP32	ONLINE	2026-10-11 15:29:10.677347+00	\N	\N	\N	\N	{"WEIGHT-D190B0DE": "ERROR"}	\N
29	1	ESP32-E49D356C	ESP32-E49D356C	ESP32	ONLINE	2026-10-11 15:52:27.764941+00	\N	\N	\N	\N	{"WEIGHT-E49D356C": "ERROR"}	\N
\.


--
-- Data for Name: pergerakan_stok; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pergerakan_stok (id_pergerakan, id_produk, id_gudang, id_pengguna, id_detail_pembelian, id_detail_penjualan, jenis_pergerakan, jumlah, waktu_pergerakan, keterangan, id_detail_penerimaan, id_penyesuaian) FROM stdin;
5	2	1	1	\N	\N	PENYESUAIAN_MASUK	10000.00	2026-10-05 04:29:01.702446+00	Stock Opname: sfefs	\N	3
7	1	1	1	3	\N	MASUK	1.00	2026-10-05 15:48:28.855633+00	Penerimaan GR-20261005-0003	3	\N
8	27	1	4	4	\N	MASUK	4.00	2026-10-11 15:25:50.30776+00	Penerimaan GR-20261011-0004	4	\N
9	27	1	4	4	\N	MASUK	6.00	2026-10-11 15:25:50.347576+00	Penerimaan GR-20261011-0005	5	\N
10	28	1	4	5	\N	MASUK	3.00	2026-10-11 15:25:50.744456+00	Penerimaan GR-20261011-0006	6	\N
11	29	1	4	6	\N	MASUK	10.00	2026-10-11 15:25:51.129865+00	Penerimaan GR-20261011-0007	7	\N
12	29	1	2	\N	2	KELUAR	8.00	2026-10-11 15:25:51.591715+00	Penjualan SO-20261011-0002	\N	\N
13	30	1	4	7	\N	MASUK	4.00	2026-10-11 15:29:08.769849+00	Penerimaan GR-20261011-0008	8	\N
14	30	1	4	7	\N	MASUK	6.00	2026-10-11 15:29:08.803729+00	Penerimaan GR-20261011-0009	9	\N
15	31	1	4	8	\N	MASUK	3.00	2026-10-11 15:29:09.193805+00	Penerimaan GR-20261011-0010	10	\N
16	32	1	4	9	\N	MASUK	10.00	2026-10-11 15:29:09.54987+00	Penerimaan GR-20261011-0011	11	\N
17	32	1	2	\N	4	KELUAR	8.00	2026-10-11 15:29:09.943022+00	Penjualan SO-20261011-0004	\N	\N
18	33	1	4	10	\N	MASUK	4.00	2026-10-11 15:52:23.118782+00	Penerimaan GR-20261011-0012	12	\N
19	33	1	4	10	\N	MASUK	6.00	2026-10-11 15:52:23.155333+00	Penerimaan GR-20261011-0013	13	\N
20	34	1	4	11	\N	MASUK	3.00	2026-10-11 15:52:23.574756+00	Penerimaan GR-20261011-0014	14	\N
21	35	1	4	12	\N	MASUK	10.00	2026-10-11 15:52:23.958499+00	Penerimaan GR-20261011-0015	15	\N
22	35	1	2	\N	6	KELUAR	8.00	2026-10-11 15:52:24.330757+00	Penjualan SO-20261011-0006	\N	\N
23	36	1	4	13	\N	MASUK	50.00	2026-10-11 15:52:25.953134+00	Penerimaan GR-20261011-0016	16	\N
24	36	1	2	\N	7	KELUAR	1.00	2026-10-11 15:52:26.017524+00	Penjualan SO-20261011-0007	\N	\N
25	36	1	2	\N	8	KELUAR	1.00	2026-10-11 15:52:26.073407+00	Penjualan SO-20261011-0008	\N	\N
26	36	1	2	\N	9	KELUAR	1.00	2026-10-11 15:52:26.12833+00	Penjualan SO-20261011-0009	\N	\N
27	36	1	2	\N	10	KELUAR	1.00	2026-10-11 15:52:26.183921+00	Penjualan SO-20261011-0010	\N	\N
28	36	1	2	\N	11	KELUAR	1.00	2026-10-11 15:52:26.231494+00	Penjualan SO-20261011-0011	\N	\N
29	36	1	2	\N	12	KELUAR	1.00	2026-10-11 15:52:26.277335+00	Penjualan SO-20261011-0012	\N	\N
30	36	1	2	\N	13	KELUAR	1.00	2026-10-11 15:52:26.324997+00	Penjualan SO-20261011-0013	\N	\N
31	36	1	2	\N	14	KELUAR	1.00	2026-10-11 15:52:26.367585+00	Penjualan SO-20261011-0014	\N	\N
32	36	1	2	\N	15	KELUAR	1.00	2026-10-11 15:52:26.410538+00	Penjualan SO-20261011-0015	\N	\N
33	36	1	2	\N	16	KELUAR	1.00	2026-10-11 15:52:26.45525+00	Penjualan SO-20261011-0016	\N	\N
34	36	1	2	\N	17	KELUAR	1.00	2026-10-11 15:52:26.500642+00	Penjualan SO-20261011-0017	\N	\N
35	36	1	2	\N	18	KELUAR	1.00	2026-10-11 15:52:26.547568+00	Penjualan SO-20261011-0018	\N	\N
36	36	1	2	\N	19	KELUAR	1.00	2026-10-11 15:52:26.588033+00	Penjualan SO-20261011-0019	\N	\N
37	36	1	2	\N	20	KELUAR	1.00	2026-10-11 15:52:26.631212+00	Penjualan SO-20261011-0020	\N	\N
38	36	1	2	\N	21	KELUAR	1.00	2026-10-11 15:52:26.674185+00	Penjualan SO-20261011-0021	\N	\N
39	36	1	2	\N	22	KELUAR	1.00	2026-10-11 15:52:26.715975+00	Penjualan SO-20261011-0022	\N	\N
40	36	1	2	\N	23	KELUAR	1.00	2026-10-11 15:52:26.762217+00	Penjualan SO-20261011-0023	\N	\N
41	36	1	2	\N	24	KELUAR	1.00	2026-10-11 15:52:26.803945+00	Penjualan SO-20261011-0024	\N	\N
42	36	1	2	\N	25	KELUAR	1.00	2026-10-11 15:52:26.845388+00	Penjualan SO-20261011-0025	\N	\N
43	36	1	2	\N	26	KELUAR	1.00	2026-10-11 15:52:26.887633+00	Penjualan SO-20261011-0026	\N	\N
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
\.


--
-- Data for Name: produk; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.produk (id_produk, id_kategori, id_satuan, kode_produk, nama_produk, jenis_produk, stok_minimum, is_aktif, deleted_at, deleted_by, toleransi_iot_persen, batas_kritis_iot_persen) FROM stdin;
1	1	1	PRD-BB-001	Tepung Premium	BAHAN_BAKU	50.00	t	\N	\N	\N	\N
2	1	1	PRD-BB-002	Gula Kristal	BAHAN_BAKU	30.00	t	\N	\N	\N	\N
27	1	1	T-PART-5f88b7a4	Acceptance partial T-PART-5f88b7a4	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
28	1	1	T-RECE-678b4524	Acceptance receipt-race T-RECE-678b4524	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
29	1	1	T-SALE-c0f45db9	Acceptance sale-race T-SALE-c0f45db9	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
30	1	1	T-PART-edf9bebc	Acceptance partial T-PART-edf9bebc	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
31	1	1	T-RECE-62f5afd9	Acceptance receipt-race T-RECE-62f5afd9	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
32	1	1	T-SALE-d272a288	Acceptance sale-race T-SALE-d272a288	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
33	1	1	T-PART-36c0e8ed	Acceptance partial T-PART-36c0e8ed	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
34	1	1	T-RECE-41d6757a	Acceptance receipt-race T-RECE-41d6757a	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
35	1	1	T-SALE-abbb45c1	Acceptance sale-race T-SALE-abbb45c1	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
36	1	1	T-END--8b9045bd	Acceptance end-to-end T-END--8b9045bd	BAHAN_BAKU	60.00	t	\N	\N	\N	\N
37	1	1	T-DELE-2d8d288e	Acceptance delete-used T-DELE-2d8d288e	BAHAN_BAKU	0.00	t	2026-10-11 15:52:27.538088+00	1	\N	\N
38	1	1	T-REST-832802dd	Acceptance restore-conflict T-REST-832802dd	BAHAN_BAKU	0.00	t	2026-10-11 15:52:27.600232+00	1	\N	\N
39	1	1	T-REST-832802dd	Replacement active product	BAHAN_BAKU	0.00	t	\N	\N	\N	\N
\.


--
-- Data for Name: proses_prediksi; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.proses_prediksi (id_proses_prediksi, id_model, id_pengguna, tanggal_proses, data_mulai, data_sampai, horizon_hari, id_produk, metrik_evaluasi, status, pesan, jumlah_data, jumlah_training, jumlah_testing, training_start, training_end, testing_start, testing_end, evaluation_method, wape, data_quality, historical_points, active_sales_days, coverage_days, possible_outlier_count, model_snapshot, preprocessing_rule) FROM stdin;
1	1	5	2026-10-11 15:52:27.063175+00	2026-09-21	2026-10-10	7	36	{"36": {"r2": null, "mae": 0.0, "mape": 0.0, "rmse": 0.0, "wape": 0.0, "folds": [{"testing_end": "2026-10-10", "testing_size": 4, "training_end": "2026-10-06", "testing_start": "2026-10-07", "training_size": 16, "training_start": "2026-09-21"}], "fold_count": 1, "jumlah_data": 20, "testing_end": "2026-10-10", "data_quality": "MINIMAL", "training_end": "2026-10-06", "coverage_days": 20, "preprocessing": {"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}, "testing_start": "2026-10-07", "explanation_en": "Demand Linear V1 was evaluated on chronological testing data using chronological holdout and produced 0.00% WAPE.", "explanation_id": "Demand Linear V1 dievaluasi pada data testing kronologis dengan chronological holdout dan menghasilkan WAPE 0.00%.", "jumlah_testing": 4, "training_start": "2026-09-21", "jumlah_training": 16, "active_sales_days": 20, "evaluation_method": "CHRONOLOGICAL_HOLDOUT", "historical_points": 20, "possible_outlier_count": 0}}	SELESAI	\N	20	16	4	2026-09-21	2026-10-06	2026-10-07	2026-10-10	CHRONOLOGICAL_HOLDOUT	0.0000	MINIMAL	20	20	20	0	{"id_model": 1, "algoritma": "LINEAR_REGRESSION", "nama_model": "Demand Linear V1", "parameter_model": {}}	{"outliers": "IQR_FLAG_ONLY", "frequency": "DAILY", "missing_days": "ZERO_FILL", "negative_forecast": "CLIP_TO_ZERO"}
\.


--
-- Data for Name: rekomendasi_restok; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rekomendasi_restok (id_rekomendasi, id_hasil_prediksi, id_supplier_produk, jumlah_disarankan, status, alasan, tanggal_rekomendasi) FROM stdin;
1	7	33	37.00	DIPROSES	Forecast 7 hari 7.000 + stok minimum 60.000 - stok tersedia 30.000	2026-10-11 15:52:27.063175+00
\.


--
-- Data for Name: riwayat_backup_database; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.riwayat_backup_database (id_backup, id_pengguna, nama_file, format, ukuran_byte, status, jenis, pesan, dibuat_pada) FROM stdin;
1	1	backup-failed-20261011-155228.postgresql.sql	postgresql	\N	GAGAL	MANUAL	Backup PostgreSQL gagal: simulated pg_dump failure	2026-10-11 15:52:28.210371+00
2	1	backup-20261011-155228.postgresql.sql	postgresql	190052	BERHASIL	MANUAL	33 tabel	2026-10-11 15:52:28.362306+00
3	1	before-restore-20261011-155229.postgresql.sql	postgresql	190878	BERHASIL	SAFETY	Sebelum restore backup-20261011-155228.postgresql.sql	2026-10-11 15:52:28.974116+00
4	1	restore-20261011-155228.postgresql.sql	postgresql	190052	BERHASIL	RESTORE	Backup pengaman before-restore-20261011-155229.postgresql.sql	2026-10-11 15:52:29.94801+00
5	1	backup-20261011-155452-912162.postgresql.sql	postgresql	194039	BERHASIL	MANUAL	33 tabel	2026-10-11 15:54:52.871037+00
\.


--
-- Data for Name: role; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.role (id_role, nama_role, deskripsi) FROM stdin;
1	ADMIN	Hak akses standar untuk Admin
2	OWNER	Hak akses standar untuk Owner
3	PURCHASING	Hak akses standar untuk Purchasing
4	PETUGAS_GUDANG	Hak akses standar untuk Petugas Gudang
5	DATA_ANALYST	Hak akses standar untuk Data Analyst
6	SUPERADMIN	Akun utama sistem dengan akses penuh dan perlindungan permanen
\.


--
-- Data for Name: role_permission; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.role_permission (id_role, id_permission) FROM stdin;
1	5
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
2	13
1	15
4	15
1	4
1	17
5	17
1	6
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
1	46
1	39
1	32
1	47
1	40
1	38
1	41
1	33
1	27
1	42
1	34
1	28
1	43
1	35
1	29
1	44
1	36
1	30
1	45
1	37
1	31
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
2	48
2	49
2	50
2	51
1	53
6	53
1	54
6	54
1	55
6	55
1	56
6	56
1	57
6	57
1	58
6	58
1	59
6	59
1	60
6	60
1	61
6	61
1	62
6	62
1	63
6	63
1	64
6	64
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
3	1	3	\N	SNS-003	Sensor Gas VOC Zona A	t	\N	\N	\N	\N	\N	\N
4	1	4	\N	SNS-004	Sensor Getaran Zona A	t	\N	\N	\N	\N	\N	\N
53	27	56	\N	WEIGHT-91AACD49	WEIGHT-91AACD49	t	\N	\N	\N	\N	\N	\N
54	28	57	\N	WEIGHT-D190B0DE	WEIGHT-D190B0DE	t	\N	\N	\N	\N	\N	\N
55	29	58	\N	WEIGHT-E49D356C	WEIGHT-E49D356C	t	\N	\N	\N	\N	\N	\N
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
24	1	27	1000.00	1	t
25	1	28	1000.00	1	t
26	1	29	1000.00	1	t
27	1	30	1000.00	1	t
28	1	31	1000.00	1	t
29	1	32	1000.00	1	t
30	1	33	1000.00	1	t
31	1	34	1000.00	1	t
32	1	35	1000.00	1	t
33	1	36	1000.00	1	t
34	1	37	1000.00	1	t
35	1	38	1000.00	1	t
\.


--
-- Name: adjustment_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.adjustment_number_seq', 4, true);


--
-- Name: ambang_sensor_id_ambang_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ambang_sensor_id_ambang_seq', 3, true);


--
-- Name: detail_pembelian_id_detail_pembelian_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.detail_pembelian_id_detail_pembelian_seq', 15, true);


--
-- Name: detail_penerimaan_barang_id_detail_penerimaan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.detail_penerimaan_barang_id_detail_penerimaan_seq', 16, true);


--
-- Name: detail_penjualan_id_detail_penjualan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.detail_penjualan_id_detail_penjualan_seq', 26, true);


--
-- Name: gudang_id_gudang_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.gudang_id_gudang_seq', 1, true);


--
-- Name: hasil_prediksi_id_hasil_prediksi_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.hasil_prediksi_id_hasil_prediksi_seq', 7, true);


--
-- Name: jenis_sensor_id_jenis_sensor_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.jenis_sensor_id_jenis_sensor_seq', 58, true);


--
-- Name: kategori_produk_id_kategori_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.kategori_produk_id_kategori_seq', 28, true);


--
-- Name: log_aktivitas_id_log_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.log_aktivitas_id_log_seq', 691, true);


--
-- Name: log_ingest_iot_id_log_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.log_ingest_iot_id_log_seq', 6, true);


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

SELECT pg_catalog.setval('public.pembacaan_sensor_id_pembacaan_seq', 16, true);


--
-- Name: pembelian_id_pembelian_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pembelian_id_pembelian_seq', 15, true);


--
-- Name: penerimaan_barang_id_penerimaan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.penerimaan_barang_id_penerimaan_seq', 16, true);


--
-- Name: pengguna_id_pengguna_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pengguna_id_pengguna_seq', 5, true);


--
-- Name: penjualan_id_penjualan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.penjualan_id_penjualan_seq', 26, true);


--
-- Name: penyesuaian_stok_id_penyesuaian_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.penyesuaian_stok_id_penyesuaian_seq', 4, true);


--
-- Name: perangkat_iot_id_perangkat_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.perangkat_iot_id_perangkat_seq', 29, true);


--
-- Name: pergerakan_stok_id_pergerakan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pergerakan_stok_id_pergerakan_seq', 43, true);


--
-- Name: peringatan_sensor_id_peringatan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.peringatan_sensor_id_peringatan_seq', 3, true);


--
-- Name: permission_id_permission_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.permission_id_permission_seq', 64, true);


--
-- Name: produk_id_produk_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.produk_id_produk_seq', 39, true);


--
-- Name: proses_prediksi_id_proses_prediksi_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.proses_prediksi_id_proses_prediksi_seq', 1, true);


--
-- Name: purchase_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.purchase_number_seq', 15, true);


--
-- Name: receipt_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.receipt_number_seq', 16, true);


--
-- Name: rekomendasi_restok_id_rekomendasi_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.rekomendasi_restok_id_rekomendasi_seq', 1, true);


--
-- Name: riwayat_backup_database_id_backup_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.riwayat_backup_database_id_backup_seq', 5, true);


--
-- Name: role_id_role_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.role_id_role_seq', 6, true);


--
-- Name: sale_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sale_number_seq', 26, true);


--
-- Name: satuan_id_satuan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.satuan_id_satuan_seq', 3, true);


--
-- Name: sensor_id_sensor_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sensor_id_sensor_seq', 55, true);


--
-- Name: supplier_id_supplier_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.supplier_id_supplier_seq', 1, true);


--
-- Name: supplier_produk_id_supplier_produk_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.supplier_produk_id_supplier_produk_seq', 35, true);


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
-- Name: idx_backup_dibuat; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_backup_dibuat ON public.riwayat_backup_database USING btree (dibuat_pada DESC);


--
-- Name: idx_hasil_prediksi_produk_tanggal; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hasil_prediksi_produk_tanggal ON public.hasil_prediksi USING btree (id_produk, tanggal_prediksi);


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
-- Name: idx_sensor_waktu; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sensor_waktu ON public.pembacaan_sensor USING btree (id_sensor, waktu_baca);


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

\unrestrict NIMx7GVbYlMEqJ8uoBXz1cEMayQCPaVRKOnEu6djhlmVakoauag8GTdobaC679D

