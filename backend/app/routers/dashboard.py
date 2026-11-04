from fastapi import APIRouter, Depends, Query
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models import User
from app.routers.dependencies import require_permission
from app.routers.inventory import IOT_COMPARISON_CTE, STOCK_CTE, iot_stock_defaults

router = APIRouter(prefix="/dashboard", tags=["Dashboard"])


@router.get("/business-report")
def business_report(period: str = Query("monthly", pattern="^(weekly|monthly|yearly)$"), db: Session = Depends(get_db), _: User = Depends(require_permission("dashboard.read"))):
    config = {
        "weekly": ("day", "6 days", "1 day", "DD Mon"),
        "monthly": ("month", "11 months", "1 month", "Mon YY"),
        "yearly": ("year", "4 years", "1 year", "YYYY"),
    }
    unit, lookback, step, label_format = config[period]
    query = text(f"""
        WITH periods AS (
          SELECT generate_series(
            date_trunc('{unit}', CURRENT_DATE) - INTERVAL '{lookback}',
            date_trunc('{unit}', CURRENT_DATE), INTERVAL '{step}'
          ) AS start_at
        ), purchases AS (
          SELECT date_trunc('{unit}', p.tanggal_pembelian) start_at,
                 SUM(d.jumlah * d.harga_satuan) total
          FROM pembelian p JOIN detail_pembelian d ON d.id_pembelian=p.id_pembelian
          WHERE p.status <> 'DIBATALKAN' GROUP BY 1
        ), sales AS (
          SELECT date_trunc('{unit}', p.tanggal_penjualan) start_at,
                 SUM(d.jumlah * d.harga_satuan) total
          FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan=p.id_penjualan
          WHERE p.status='SELESAI' GROUP BY 1
        )
        SELECT to_char(periods.start_at, '{label_format}') label,
               periods.start_at tanggal,
               COALESCE(purchases.total, 0) pembelian,
               COALESCE(sales.total, 0) penjualan
        FROM periods LEFT JOIN purchases USING(start_at) LEFT JOIN sales USING(start_at)
        ORDER BY periods.start_at
    """)
    return db.execute(query).mappings().all()


@router.get("/summary")
def summary(db: Session = Depends(get_db), actor: User = Depends(require_permission("dashboard.read"))):
    inventory = db.execute(text(STOCK_CTE + """SELECT COALESCE(SUM(stok_saat_ini),0) total_stok,count(*) FILTER (WHERE status_stok='MENIPIS') stok_menipis,count(*) FILTER (WHERE status_stok='HABIS') stok_habis FROM labeled""")).mappings().one()
    business = db.execute(text("""
        SELECT (SELECT count(*) FROM produk WHERE is_aktif AND deleted_at IS NULL) total_produk,
               (SELECT count(*) FROM supplier WHERE deleted_at IS NULL) total_supplier,
               (SELECT COALESCE(SUM(d.jumlah*d.harga_satuan),0) FROM pembelian p JOIN detail_pembelian d ON d.id_pembelian=p.id_pembelian WHERE p.status<>'DIBATALKAN' AND date_trunc('month',p.tanggal_pembelian)=date_trunc('month',CURRENT_DATE)) pembelian_bulan_ini,
               (SELECT COALESCE(SUM(d.jumlah*d.harga_satuan),0) FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan=p.id_penjualan WHERE p.status='SELESAI' AND date_trunc('month',p.tanggal_penjualan)=date_trunc('month',CURRENT_DATE)) penjualan_bulan_ini,
               (SELECT count(*) FROM sensor WHERE is_aktif AND deleted_at IS NULL) sensor_aktif,
               (SELECT count(*) FROM perangkat_iot WHERE status='ONLINE' AND deleted_at IS NULL) perangkat_online,
               (SELECT count(*) FROM perangkat_iot WHERE status='OFFLINE' AND deleted_at IS NULL) perangkat_offline,
               (SELECT count(*) FROM peringatan_sensor WHERE status<>'SELESAI') alert_aktif,
               (SELECT count(*) FROM rekomendasi_restok WHERE status='BARU') rekomendasi_restok,
               (SELECT count(*) FROM pengguna WHERE is_aktif AND deleted_at IS NULL) pengguna_aktif,
               (SELECT count(*) FROM role) total_role,
               (SELECT count(*) FROM log_aktivitas
                  WHERE (dibuat_pada AT TIME ZONE 'Asia/Jakarta')::date =
                        (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Jakarta')::date) aktivitas_hari_ini
    """)).mappings().one()
    sensor_issues = db.execute(text("""
        SELECT count(*) FROM sensor s JOIN perangkat_iot d ON d.id_perangkat=s.id_perangkat
        LEFT JOIN LATERAL (SELECT nilai,waktu_baca,status_pembacaan FROM pembacaan_sensor WHERE id_sensor=s.id_sensor ORDER BY waktu_baca DESC,id_pembacaan DESC LIMIT 1) r ON true
        LEFT JOIN LATERAL (SELECT nilai_minimum,nilai_maksimum FROM ambang_sensor WHERE id_sensor=s.id_sensor AND berlaku_mulai<=CURRENT_TIMESTAMP AND (berlaku_sampai IS NULL OR berlaku_sampai>CURRENT_TIMESTAMP) ORDER BY berlaku_mulai DESC LIMIT 1) a ON true
        WHERE s.is_aktif AND s.deleted_at IS NULL AND d.deleted_at IS NULL
          AND (d.status='GANGGUAN' OR r.status_pembacaan IN ('ERROR','NO_DATA')
               OR (r.nilai IS NOT NULL AND ((a.nilai_minimum IS NOT NULL AND r.nilai<a.nilai_minimum) OR (a.nilai_maksimum IS NOT NULL AND r.nilai>a.nilai_maksimum))))
    """)).scalar_one()
    comparison_issues = db.execute(text(IOT_COMPARISON_CTE + """SELECT count(*) FROM compared WHERE status_perbandingan IN ('PERLU_PEMERIKSAAN','KRITIS')"""), iot_stock_defaults(db)).scalar_one()
    return {
        **dict(business),
        **dict(inventory),
        "sensor_bermasalah": sensor_issues,
        "produk_selisih_iot": comparison_issues,
        "viewer_role": actor.role.nama_role,
    }


@router.get("/stock-trend")
def stock_trend(db: Session = Depends(get_db), _: User = Depends(require_permission("dashboard.read"))):
    return db.execute(text("""
        SELECT day::date tanggal,
               COALESCE(SUM(m.jumlah) FILTER (WHERE m.jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK')),0) masuk,
               COALESCE(SUM(m.jumlah) FILTER (WHERE m.jenis_pergerakan IN ('KELUAR','PENYESUAIAN_KELUAR')),0) keluar
        FROM generate_series(CURRENT_DATE-INTERVAL '6 days',CURRENT_DATE,INTERVAL '1 day') day
        LEFT JOIN pergerakan_stok m ON m.waktu_pergerakan>=day AND m.waktu_pergerakan<day+INTERVAL '1 day'
        GROUP BY day ORDER BY day
    """)).mappings().all()


@router.get("/latest-sensors")
def latest_sensors(db: Session = Depends(get_db), _: User = Depends(require_permission("dashboard.read"))):
    return db.execute(text("""
        SELECT s.id_sensor,s.kode_sensor,COALESCE(s.nama_sensor,s.kode_sensor) nama_sensor,j.nama_jenis,j.satuan_ukur,
               g.nama_gudang,d.kode_perangkat,r.nilai,r.waktu_baca,r.waktu_diterima,
               r.sumber_data,r.status_pembacaan,r.message_id,
               CASE WHEN r.status_pembacaan IN ('ERROR','NO_DATA') THEN 'SENSOR_ERROR'
                    WHEN r.nilai IS NULL THEN 'BELUM_ADA_DATA'
                    WHEN (a.nilai_minimum IS NOT NULL AND r.nilai<a.nilai_minimum) OR (a.nilai_maksimum IS NOT NULL AND r.nilai>a.nilai_maksimum) THEN 'PERINGATAN'
                    ELSE 'NORMAL' END status
        FROM sensor s JOIN jenis_sensor j ON j.id_jenis_sensor=s.id_jenis_sensor
        JOIN perangkat_iot d ON d.id_perangkat=s.id_perangkat JOIN gudang g ON g.id_gudang=d.id_gudang
        LEFT JOIN LATERAL (SELECT nilai,waktu_baca,waktu_diterima,sumber_data,status_pembacaan,message_id FROM pembacaan_sensor WHERE id_sensor=s.id_sensor ORDER BY waktu_baca DESC,id_pembacaan DESC LIMIT 1) r ON true
        LEFT JOIN LATERAL (SELECT nilai_minimum,nilai_maksimum FROM ambang_sensor WHERE id_sensor=s.id_sensor AND berlaku_mulai<=CURRENT_TIMESTAMP AND (berlaku_sampai IS NULL OR berlaku_sampai>CURRENT_TIMESTAMP) ORDER BY berlaku_mulai DESC LIMIT 1) a ON true
        WHERE s.is_aktif AND s.deleted_at IS NULL AND d.deleted_at IS NULL AND g.deleted_at IS NULL
        ORDER BY g.nama_gudang,j.nama_jenis,s.kode_sensor LIMIT 8
    """)).mappings().all()


@router.get("/low-stock")
def low_stock(db: Session = Depends(get_db), _: User = Depends(require_permission("dashboard.read"))):
    return db.execute(text(STOCK_CTE + """SELECT id_produk,kode_produk,nama_produk,nama_gudang,stok_saat_ini,stok_minimum,satuan,status_stok FROM labeled WHERE status_stok IN ('HABIS','MENIPIS') ORDER BY stok_saat_ini ASC,nama_produk LIMIT 6""")).mappings().all()


@router.get("/demand-forecast")
def demand_forecast(db: Session = Depends(get_db), _: User = Depends(require_permission("dashboard.read"))):
    return db.execute(text("""
        WITH latest AS (
          SELECT DISTINCT ON (id_produk) id_proses_prediksi,id_produk
          FROM proses_prediksi WHERE status='SELESAI' AND id_produk IS NOT NULL
          ORDER BY id_produk,tanggal_proses DESC
        ), forecast AS (
          SELECT h.tanggal_prediksi tanggal,sum(h.jumlah_prediksi) forecast
          FROM latest l JOIN hasil_prediksi h ON h.id_proses_prediksi=l.id_proses_prediksi
          GROUP BY h.tanggal_prediksi
        ), actual AS (
          SELECT p.tanggal_penjualan::date tanggal,sum(d.jumlah) actual
          FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan=p.id_penjualan
          JOIN latest l ON l.id_produk=d.id_produk WHERE p.status='SELESAI'
          GROUP BY p.tanggal_penjualan::date
        )
        SELECT f.tanggal,COALESCE(a.actual,0) actual,f.forecast
        FROM forecast f LEFT JOIN actual a USING(tanggal) ORDER BY f.tanggal
    """)).mappings().all()


@router.get("/environment-trend")
def environment_trend(db: Session = Depends(get_db), _: User = Depends(require_permission("dashboard.read"))):
    return db.execute(text("""
        WITH hours AS (
          SELECT generate_series(date_trunc('hour',CURRENT_TIMESTAMP)-INTERVAL '23 hours',date_trunc('hour',CURRENT_TIMESTAMP),INTERVAL '1 hour') AS bucket
        )
        SELECT h.bucket waktu,
               avg(r.nilai) FILTER (WHERE lower(j.nama_jenis) IN ('suhu','temperature')) suhu,
               avg(r.nilai) FILTER (WHERE lower(j.nama_jenis) IN ('kelembapan','humidity')) kelembapan
        FROM hours h LEFT JOIN pembacaan_sensor r ON r.waktu_baca>=h.bucket AND r.waktu_baca<h.bucket+INTERVAL '1 hour' AND r.status_pembacaan='OK'
        LEFT JOIN sensor s ON s.id_sensor=r.id_sensor LEFT JOIN jenis_sensor j ON j.id_jenis_sensor=s.id_jenis_sensor
        GROUP BY h.bucket ORDER BY h.bucket
    """)).mappings().all()


@router.get("/iot-stock-comparison")
def iot_stock_comparison(db: Session = Depends(get_db), _: User = Depends(require_permission("dashboard.read"))):
    return db.execute(text(IOT_COMPARISON_CTE + """
        SELECT kode_produk,nama_produk,nama_gudang,stok_sistem,stok_fisik_iot,
               selisih_jumlah,selisih_persen,satuan,status_perbandingan,
               pembacaan_terakhir,sumber_data
        FROM compared WHERE stok_fisik_iot IS NOT NULL
        ORDER BY selisih_persen DESC NULLS LAST,nama_produk LIMIT 8
    """), iot_stock_defaults(db)).mappings().all()
