from app.routers.listing import sort_order, validate_date_range
from datetime import date
from math import ceil

from fastapi import APIRouter, Depends, HTTPException, Query, Request
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models import User
from app.routers.dependencies import require_permission
from app.routers.helpers import write_activity
from app.schemas.inventory import AdjustmentIn, IoTStockToleranceIn

router = APIRouter(tags=["Inventory"])

STOCK_CTE = """
WITH stock AS (
  SELECT p.id_produk,p.kode_produk,p.nama_produk,p.id_kategori,k.nama_kategori,
         p.id_satuan,COALESCE(sa.simbol,sa.nama_satuan) satuan,p.stok_minimum,
         g.id_gudang,g.nama_gudang,
         COALESCE(SUM(CASE WHEN m.jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK') THEN m.jumlah
                           WHEN m.jenis_pergerakan IN ('KELUAR','PENYESUAIAN_KELUAR') THEN -m.jumlah ELSE 0 END),0) stok_saat_ini
  FROM produk p JOIN kategori_produk k ON k.id_kategori=p.id_kategori JOIN satuan sa ON sa.id_satuan=p.id_satuan
  CROSS JOIN gudang g LEFT JOIN pergerakan_stok m ON m.id_produk=p.id_produk AND m.id_gudang=g.id_gudang
  WHERE p.is_aktif=true AND p.deleted_at IS NULL AND k.deleted_at IS NULL AND sa.deleted_at IS NULL AND g.deleted_at IS NULL
  GROUP BY p.id_produk,k.id_kategori,sa.id_satuan,g.id_gudang
), labeled AS (
  SELECT *,CASE WHEN stok_saat_ini<=0 THEN 'HABIS' WHEN stok_saat_ini<=stok_minimum THEN 'MENIPIS' ELSE 'AMAN' END status_stok
  FROM stock
)
"""

IOT_COMPARISON_CTE = """
WITH system_stock AS (
  SELECT p.id_produk,p.kode_produk,p.nama_produk,p.toleransi_iot_persen,p.batas_kritis_iot_persen,
         COALESCE(sa.simbol,sa.nama_satuan) satuan,g.id_gudang,g.nama_gudang,
         COALESCE(SUM(CASE WHEN m.jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK') THEN m.jumlah
                           WHEN m.jenis_pergerakan IN ('KELUAR','PENYESUAIAN_KELUAR') THEN -m.jumlah ELSE 0 END),0) stok_sistem
  FROM produk p JOIN satuan sa ON sa.id_satuan=p.id_satuan CROSS JOIN gudang g
  LEFT JOIN pergerakan_stok m ON m.id_produk=p.id_produk AND m.id_gudang=g.id_gudang
  WHERE p.is_aktif=true AND p.deleted_at IS NULL AND sa.deleted_at IS NULL AND g.deleted_at IS NULL
  GROUP BY p.id_produk,sa.id_satuan,g.id_gudang
), paired AS (
  SELECT st.*,sensor.id_sensor,sensor.kode_sensor,sensor.nama_sensor,sensor.kode_perangkat,
         sensor.satuan_sensor,
         CASE WHEN sensor.status_pembacaan='OK' THEN sensor.nilai ELSE NULL END stok_fisik_iot,
         sensor.waktu_baca pembacaan_terakhir,sensor.waktu_diterima,
         sensor.sumber_data,sensor.status_pembacaan,
         COALESCE(st.toleransi_iot_persen,:default_tolerance) toleransi_efektif,
         COALESCE(st.batas_kritis_iot_persen,:default_critical) batas_kritis_efektif
  FROM system_stock st
  LEFT JOIN LATERAL (
    SELECT se.id_sensor,se.kode_sensor,COALESCE(se.nama_sensor,se.kode_sensor) nama_sensor,
           d.kode_perangkat,js.satuan_ukur satuan_sensor,r.nilai,r.waktu_baca,
           r.waktu_diterima,r.sumber_data,r.status_pembacaan
    FROM sensor se JOIN perangkat_iot d ON d.id_perangkat=se.id_perangkat
    JOIN jenis_sensor js ON js.id_jenis_sensor=se.id_jenis_sensor
    LEFT JOIN LATERAL (
      SELECT nilai,waktu_baca,waktu_diterima,sumber_data,status_pembacaan
      FROM pembacaan_sensor
      WHERE id_sensor=se.id_sensor ORDER BY waktu_baca DESC,id_pembacaan DESC LIMIT 1
    ) r ON true
    WHERE se.id_produk=st.id_produk AND d.id_gudang=st.id_gudang
      AND se.deleted_at IS NULL AND d.deleted_at IS NULL AND se.is_aktif=true
      AND lower(js.nama_jenis) IN ('berat','weight')
    ORDER BY r.waktu_baca DESC NULLS LAST,se.id_sensor LIMIT 1
  ) sensor ON true
), compared AS (
  SELECT *,
    CASE WHEN stok_fisik_iot IS NULL THEN NULL ELSE stok_fisik_iot-stok_sistem END selisih_jumlah,
    CASE WHEN stok_fisik_iot IS NULL THEN NULL
         WHEN stok_sistem=0 AND stok_fisik_iot=0 THEN 0
         WHEN stok_sistem=0 THEN 100
         ELSE abs((stok_fisik_iot-stok_sistem)/abs(stok_sistem)*100) END selisih_persen,
    CASE WHEN status_pembacaan IN ('ERROR','NO_DATA') THEN 'SENSOR_ERROR'
         WHEN stok_fisik_iot IS NULL THEN 'BELUM_ADA_DATA'
         WHEN (CASE WHEN stok_sistem=0 AND stok_fisik_iot=0 THEN 0 WHEN stok_sistem=0 THEN 100 ELSE abs((stok_fisik_iot-stok_sistem)/abs(stok_sistem)*100) END)>batas_kritis_efektif THEN 'KRITIS'
         WHEN (CASE WHEN stok_sistem=0 AND stok_fisik_iot=0 THEN 0 WHEN stok_sistem=0 THEN 100 ELSE abs((stok_fisik_iot-stok_sistem)/abs(stok_sistem)*100) END)>toleransi_efektif THEN 'PERLU_PEMERIKSAAN'
         ELSE 'NORMAL' END status_perbandingan
  FROM paired
)
"""


def iot_stock_defaults(db: Session) -> dict:
    values = dict(db.execute(text("""SELECT kunci,nilai FROM pengaturan_sistem
        WHERE kunci IN ('iot_stock_tolerance_percent','iot_stock_critical_percent')""")).all())
    return {
        "default_tolerance": float(values.get("iot_stock_tolerance_percent", "5")),
        "default_critical": float(values.get("iot_stock_critical_percent", "10")),
    }


@router.get("/inventory/iot-comparison/defaults")
def comparison_defaults(db: Session = Depends(get_db), _: User = Depends(require_permission("inventory.read"))):
    return iot_stock_defaults(db)


@router.get("/inventory/iot-comparison/summary")
def comparison_summary(db: Session = Depends(get_db), _: User = Depends(require_permission("inventory.read"))):
    params = iot_stock_defaults(db)
    return db.execute(text(IOT_COMPARISON_CTE + """SELECT count(*) total_pasangan,
        count(*) FILTER (WHERE id_sensor IS NOT NULL) sensor_terhubung,
        count(*) FILTER (WHERE stok_fisik_iot IS NOT NULL) memiliki_pembacaan,
        count(*) FILTER (WHERE status_perbandingan='PERLU_PEMERIKSAAN') perlu_pemeriksaan,
        count(*) FILTER (WHERE status_perbandingan='KRITIS') kritis FROM compared"""), params).mappings().one()


@router.get("/inventory/iot-comparison")
def iot_stock_comparison(
    page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), search: str = "",
    product_id: int | None = None, warehouse_id: int | None = None,
    status: str | None = None, source: str | None = None,
    db: Session = Depends(get_db), _: User = Depends(require_permission("inventory.read")),
):
    conditions = ["1=1"]
    params = {**iot_stock_defaults(db), "limit": page_size, "offset": (page - 1) * page_size}
    if search:
        conditions.append("(kode_produk ILIKE :search OR nama_produk ILIKE :search OR kode_sensor ILIKE :search)")
        params["search"] = f"%{search}%"
    if product_id:
        conditions.append("id_produk=:product"); params["product"] = product_id
    if warehouse_id:
        conditions.append("id_gudang=:warehouse"); params["warehouse"] = warehouse_id
    if status:
        conditions.append("status_perbandingan=:status"); params["status"] = status
    if source:
        conditions.append("sumber_data=:source"); params["source"] = source
    where = " AND ".join(conditions)
    total = db.execute(text(IOT_COMPARISON_CTE + f"SELECT count(*) FROM compared WHERE {where}"), params).scalar_one()
    rows = db.execute(text(IOT_COMPARISON_CTE + f"""SELECT * FROM compared WHERE {where}
        ORDER BY CASE status_perbandingan WHEN 'KRITIS' THEN 1 WHEN 'PERLU_PEMERIKSAAN' THEN 2
        WHEN 'NORMAL' THEN 3 ELSE 4 END,nama_produk,nama_gudang LIMIT :limit OFFSET :offset"""), params).mappings().all()
    return {"items": rows, "page": page, "page_size": page_size, "total": total,
            "total_pages": ceil(total / page_size) if total else 0}


@router.put("/inventory/iot-comparison/products/{product_id}/tolerance")
def update_iot_tolerance(product_id: int, payload: IoTStockToleranceIn, request: Request,
                         db: Session = Depends(get_db), actor: User = Depends(require_permission("inventory.update"))):
    product = db.execute(text("SELECT nama_produk FROM produk WHERE id_produk=:id AND deleted_at IS NULL FOR UPDATE"), {"id": product_id}).scalar_one_or_none()
    if not product:
        raise HTTPException(404, "Produk tidak ditemukan")
    defaults = iot_stock_defaults(db)
    effective_tolerance = float(payload.toleransi_iot_persen) if payload.toleransi_iot_persen is not None else defaults["default_tolerance"]
    effective_critical = float(payload.batas_kritis_iot_persen) if payload.batas_kritis_iot_persen is not None else defaults["default_critical"]
    if effective_critical <= effective_tolerance:
        raise HTTPException(400, "Batas kritis harus lebih besar daripada toleransi normal")
    db.execute(text("""UPDATE produk SET toleransi_iot_persen=:tolerance,batas_kritis_iot_persen=:critical
        WHERE id_produk=:id"""), {"tolerance": payload.toleransi_iot_persen,
        "critical": payload.batas_kritis_iot_persen, "id": product_id})
    write_activity(db, actor, "UPDATE_IOT_TOLERANCE", "produk", f"Mengatur toleransi stok IoT {product}", request)
    db.commit()
    return {"message": "Toleransi perbandingan diperbarui"}


@router.get("/inventory/summary")
def inventory_summary(db: Session = Depends(get_db), _: User = Depends(require_permission("inventory.read"))):
    return db.execute(text(STOCK_CTE + """
        SELECT count(DISTINCT id_produk) total_produk,COALESCE(SUM(stok_saat_ini),0) total_stok,
               count(*) FILTER (WHERE status_stok='MENIPIS') stok_menipis,
               count(*) FILTER (WHERE status_stok='HABIS') stok_habis,
               count(DISTINCT id_gudang) gudang_aktif FROM labeled
    """)).mappings().one()


@router.get("/inventory/filter-options")
def inventory_filter_options(db: Session = Depends(get_db), _: User = Depends(require_permission("inventory.read"))):
    return {
        "products": db.execute(text("SELECT id_produk,kode_produk,nama_produk FROM produk WHERE is_aktif AND deleted_at IS NULL ORDER BY nama_produk")).mappings().all(),
        "warehouses": db.execute(text("SELECT id_gudang,nama_gudang FROM gudang WHERE deleted_at IS NULL ORDER BY nama_gudang")).mappings().all(),
        "users": db.execute(text("SELECT id_pengguna,nama FROM pengguna WHERE is_aktif AND deleted_at IS NULL ORDER BY nama")).mappings().all(),
    }


@router.get("/inventory/current")
def current_stock(product_id: int, warehouse_id: int, db: Session = Depends(get_db), _: User = Depends(require_permission("inventory.read"))):
    row = db.execute(text(STOCK_CTE + "SELECT * FROM labeled WHERE id_produk=:product AND id_gudang=:warehouse"), {"product": product_id, "warehouse": warehouse_id}).mappings().first()
    if not row: raise HTTPException(404, "Produk atau gudang tidak ditemukan")
    return row


@router.get("/inventory")
def inventory(
    sort: str = "",
    page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), search: str = "",
    category_id: int | None = None, warehouse_id: int | None = None, stock_status: str | None = None,
    db: Session = Depends(get_db), _: User = Depends(require_permission("inventory.read")),
):
    order = sort_order(sort, {"name_asc": "nama_produk ASC,id_produk ASC,id_gudang ASC", "stock_asc": "stok_saat_ini ASC,id_produk ASC,id_gudang ASC", "stock_desc": "stok_saat_ini DESC,id_produk ASC,id_gudang ASC"}, "nama_produk ASC,nama_gudang ASC,id_produk ASC,id_gudang ASC")
    conditions = ["1=1"]; params: dict = {"limit": page_size, "offset": (page - 1) * page_size}
    if search: conditions.append("(kode_produk ILIKE :search OR nama_produk ILIKE :search)"); params["search"] = f"%{search}%"
    if category_id: conditions.append("id_kategori=:category"); params["category"] = category_id
    if warehouse_id: conditions.append("id_gudang=:warehouse"); params["warehouse"] = warehouse_id
    if stock_status: conditions.append("status_stok=:stock_status"); params["stock_status"] = stock_status
    where = " AND ".join(conditions)
    total = db.execute(text(STOCK_CTE + f"SELECT count(*) FROM labeled WHERE {where}"), params).scalar_one()
    rows = db.execute(text(STOCK_CTE + f"SELECT * FROM labeled WHERE {where} ORDER BY {order} LIMIT :limit OFFSET :offset"), params).mappings().all()
    return {"items": rows, "page": page, "page_size": page_size, "total": total, "total_pages": ceil(total / page_size) if total else 0}


@router.get("/inventory/products/{product_id}")
def inventory_product_detail(product_id: int, db: Session = Depends(get_db), _: User = Depends(require_permission("inventory.read"))):
    product = db.execute(text("""SELECT p.id_produk,p.kode_produk,p.nama_produk,k.nama_kategori,COALESCE(s.simbol,s.nama_satuan) satuan,p.stok_minimum FROM produk p JOIN kategori_produk k ON k.id_kategori=p.id_kategori JOIN satuan s ON s.id_satuan=p.id_satuan WHERE p.id_produk=:id AND p.deleted_at IS NULL"""), {"id": product_id}).mappings().first()
    if not product: raise HTTPException(404, "Produk tidak ditemukan")
    warehouses = db.execute(text(STOCK_CTE + """SELECT id_gudang,nama_gudang,stok_saat_ini,status_stok,
        COALESCE((SELECT SUM(m.jumlah) FROM pergerakan_stok m WHERE m.id_produk=labeled.id_produk AND m.id_gudang=labeled.id_gudang AND m.jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK')),0) total_masuk,
        COALESCE((SELECT SUM(m.jumlah) FROM pergerakan_stok m WHERE m.id_produk=labeled.id_produk AND m.id_gudang=labeled.id_gudang AND m.jenis_pergerakan IN ('KELUAR','PENYESUAIAN_KELUAR')),0) total_keluar
        FROM labeled WHERE id_produk=:id ORDER BY nama_gudang"""), {"id": product_id}).mappings().all()
    movements = db.execute(text("""SELECT m.waktu_pergerakan,m.jenis_pergerakan,m.jumlah,g.nama_gudang,m.keterangan FROM pergerakan_stok m JOIN gudang g ON g.id_gudang=m.id_gudang WHERE m.id_produk=:id ORDER BY m.waktu_pergerakan DESC LIMIT 10"""), {"id": product_id}).mappings().all()
    supplier = db.execute(text("""SELECT s.nama_supplier,sp.harga_beli,sp.lead_time_hari FROM supplier_produk sp JOIN supplier s ON s.id_supplier=sp.id_supplier WHERE sp.id_produk=:id ORDER BY sp.is_supplier_utama DESC,sp.id_supplier_produk LIMIT 1"""), {"id": product_id}).mappings().first()
    result = dict(product); result["stocks"] = [dict(row) for row in warehouses]; result["movements"] = [dict(row) for row in movements]; result["supplier_utama"] = dict(supplier) if supplier else None; return result


MOVEMENT_QUERY = """
SELECT m.id_pergerakan,m.waktu_pergerakan,m.id_produk,p.kode_produk,p.nama_produk,
       m.id_gudang,g.nama_gudang,m.jenis_pergerakan,m.jumlah,COALESCE(s.simbol,s.nama_satuan) satuan,
       u.id_pengguna,u.nama pengguna,m.keterangan,
       COALESCE(r.nomor_penerimaan,sale.nomor_penjualan,a.nomor_penyesuaian,pur.nomor_pembelian,'—') referensi
FROM pergerakan_stok m JOIN produk p ON p.id_produk=m.id_produk JOIN satuan s ON s.id_satuan=p.id_satuan
JOIN gudang g ON g.id_gudang=m.id_gudang LEFT JOIN pengguna u ON u.id_pengguna=m.id_pengguna
LEFT JOIN detail_penerimaan_barang dr ON dr.id_detail_penerimaan=m.id_detail_penerimaan
LEFT JOIN penerimaan_barang r ON r.id_penerimaan=dr.id_penerimaan
LEFT JOIN detail_pembelian dp ON dp.id_detail_pembelian=m.id_detail_pembelian
LEFT JOIN pembelian pur ON pur.id_pembelian=dp.id_pembelian
LEFT JOIN detail_penjualan ds ON ds.id_detail_penjualan=m.id_detail_penjualan
LEFT JOIN penjualan sale ON sale.id_penjualan=ds.id_penjualan
LEFT JOIN penyesuaian_stok a ON a.id_penyesuaian=m.id_penyesuaian
"""


@router.get("/inventory/movements")
def movements(
    page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), search: str = "",
    product_id: int | None = None, warehouse_id: int | None = None, movement_type: str | None = None,
    user_id: int | None = None, date_from: date | None = None, date_to: date | None = None,
    db: Session = Depends(get_db), _: User = Depends(require_permission("inventory.read")),
):
    validate_date_range(date_from, date_to)
    conditions = ["1=1"]; params: dict = {"limit": page_size, "offset": (page - 1) * page_size}
    if search: conditions.append("(kode_produk ILIKE :search OR nama_produk ILIKE :search OR referensi ILIKE :search)"); params["search"] = f"%{search}%"
    if product_id: conditions.append("id_produk=:product"); params["product"] = product_id
    if warehouse_id: conditions.append("id_gudang=:warehouse"); params["warehouse"] = warehouse_id
    if movement_type: conditions.append("jenis_pergerakan=:kind"); params["kind"] = movement_type
    if user_id: conditions.append("id_pengguna=:user"); params["user"] = user_id
    if date_from: conditions.append("waktu_pergerakan::date>=:date_from"); params["date_from"] = date_from
    if date_to: conditions.append("waktu_pergerakan::date<=:date_to"); params["date_to"] = date_to
    where = " AND ".join(conditions); base = f"WITH movement_data AS ({MOVEMENT_QUERY})"
    total = db.execute(text(base + f" SELECT count(*) FROM movement_data WHERE {where}"), params).scalar_one()
    rows = db.execute(text(base + f" SELECT * FROM movement_data WHERE {where} ORDER BY waktu_pergerakan DESC,id_pergerakan DESC LIMIT :limit OFFSET :offset"), params).mappings().all()
    return {"items": rows, "page": page, "page_size": page_size, "total": total, "total_pages": ceil(total / page_size) if total else 0}


@router.get("/inventory/adjustments")
def adjustments(page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), search: str = "", db: Session = Depends(get_db), _: User = Depends(require_permission("inventory.read"))):
    condition = "AND (a.nomor_penyesuaian ILIKE :search OR p.kode_produk ILIKE :search OR p.nama_produk ILIKE :search OR a.alasan ILIKE :search)" if search else ""
    params = {"search": f"%{search}%", "limit": page_size, "offset": (page - 1) * page_size}
    total = db.execute(text(f"SELECT count(*) FROM penyesuaian_stok a JOIN produk p ON p.id_produk=a.id_produk WHERE 1=1 {condition}"), params).scalar_one()
    rows = db.execute(text(f"""SELECT a.id_penyesuaian,a.nomor_penyesuaian,a.id_produk,a.id_gudang,a.dibuat_pada,a.jenis_penyesuaian,a.jumlah,a.alasan,a.catatan,p.kode_produk,p.nama_produk,COALESCE(s.simbol,s.nama_satuan) satuan,g.nama_gudang,u.nama dibuat_oleh FROM penyesuaian_stok a JOIN produk p ON p.id_produk=a.id_produk JOIN satuan s ON s.id_satuan=p.id_satuan JOIN gudang g ON g.id_gudang=a.id_gudang JOIN pengguna u ON u.id_pengguna=a.id_pengguna WHERE 1=1 {condition} ORDER BY a.dibuat_pada DESC,a.id_penyesuaian DESC LIMIT :limit OFFSET :offset"""), params).mappings().all()
    return {"items": rows, "page": page, "page_size": page_size, "total": total, "total_pages": ceil(total / page_size) if total else 0}


@router.post("/inventory/adjustments", status_code=201)
def create_adjustment(payload: AdjustmentIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("inventory.adjust"))):
    product = db.execute(text("SELECT kode_produk FROM produk WHERE id_produk=:id AND is_aktif=true AND deleted_at IS NULL"), {"id": payload.id_produk}).scalar_one_or_none()
    if not product or not db.execute(text("SELECT 1 FROM gudang WHERE id_gudang=:id AND deleted_at IS NULL"), {"id": payload.id_gudang}).first(): raise HTTPException(400, "Produk atau gudang tidak valid")
    db.execute(text("SELECT pg_advisory_xact_lock(:product,:warehouse)"), {"product": payload.id_produk, "warehouse": payload.id_gudang})
    current = db.execute(text("""SELECT COALESCE(SUM(CASE WHEN jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK') THEN jumlah ELSE -jumlah END),0) FROM pergerakan_stok WHERE id_produk=:product AND id_gudang=:warehouse"""), {"product": payload.id_produk, "warehouse": payload.id_gudang}).scalar_one()
    if payload.jenis_penyesuaian == "PENYESUAIAN_KELUAR" and payload.jumlah > current: raise HTTPException(409, f"Stok tidak mencukupi. Stok tersedia {current}")
    number = db.execute(text("SELECT 'ADJ-' || to_char(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Jakarta','YYYYMMDD') || '-' || lpad(nextval('adjustment_number_seq')::text,4,'0')")).scalar_one()
    adjustment_id = db.execute(text("""INSERT INTO penyesuaian_stok (nomor_penyesuaian,id_produk,id_gudang,id_pengguna,jenis_penyesuaian,jumlah,alasan,catatan) VALUES (:number,:product,:warehouse,:user,:kind,:quantity,:reason,:note) RETURNING id_penyesuaian"""), {"number": number, "product": payload.id_produk, "warehouse": payload.id_gudang, "user": actor.id_pengguna, "kind": payload.jenis_penyesuaian, "quantity": payload.jumlah, "reason": payload.alasan, "note": payload.catatan}).scalar_one()
    db.execute(text("""INSERT INTO pergerakan_stok (id_produk,id_gudang,id_pengguna,id_penyesuaian,jenis_pergerakan,jumlah,keterangan) VALUES (:product,:warehouse,:user,:adjustment,:kind,:quantity,:note)"""), {"product": payload.id_produk, "warehouse": payload.id_gudang, "user": actor.id_pengguna, "adjustment": adjustment_id, "kind": payload.jenis_penyesuaian, "quantity": payload.jumlah, "note": f"{payload.alasan.replace('_',' ').title()}: {payload.catatan or '-'}"})
    write_activity(db, actor, "ADJUST", "penyesuaian_stok", f"Mencatat {number} untuk {product}", request); db.commit()
    new_stock = current + payload.jumlah if payload.jenis_penyesuaian == "PENYESUAIAN_MASUK" else current - payload.jumlah
    return {"id_penyesuaian": adjustment_id, "nomor_penyesuaian": number, "stok_saat_ini": new_stock}


def _stock(db: Session, product_id: int, warehouse_id: int):
    return db.execute(text("""SELECT COALESCE(SUM(CASE WHEN jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK') THEN jumlah ELSE -jumlah END),0)
        FROM pergerakan_stok WHERE id_produk=:product AND id_gudang=:warehouse"""), {"product": product_id, "warehouse": warehouse_id}).scalar_one()


def _signed(kind: str, quantity):
    return quantity if kind in ("MASUK", "PENYESUAIAN_MASUK") else -quantity


def _lock_stock_pairs(db: Session, pairs: set[tuple[int, int]]) -> None:
    for product_id, warehouse_id in sorted(pairs):
        db.execute(text("SELECT pg_advisory_xact_lock(:product,:warehouse)"), {"product": product_id, "warehouse": warehouse_id})


@router.put("/inventory/adjustments/{adjustment_id}")
def update_adjustment(adjustment_id: int, payload: AdjustmentIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("inventory.adjust"))):
    existing = db.execute(text("""SELECT a.*,m.id_pergerakan FROM penyesuaian_stok a
        JOIN pergerakan_stok m ON m.id_penyesuaian=a.id_penyesuaian
        WHERE a.id_penyesuaian=:id FOR UPDATE OF a,m"""), {"id": adjustment_id}).mappings().first()
    if not existing:
        raise HTTPException(404, "Penyesuaian tidak ditemukan")
    product = db.execute(text("SELECT kode_produk FROM produk WHERE id_produk=:id AND is_aktif=true AND deleted_at IS NULL"), {"id": payload.id_produk}).scalar_one_or_none()
    if not product or not db.execute(text("SELECT 1 FROM gudang WHERE id_gudang=:id AND deleted_at IS NULL"), {"id": payload.id_gudang}).first():
        raise HTTPException(400, "Produk atau gudang tidak valid")

    old_pair = (existing["id_produk"], existing["id_gudang"])
    new_pair = (payload.id_produk, payload.id_gudang)
    _lock_stock_pairs(db, {old_pair, new_pair})
    old_after_removal = _stock(db, *old_pair) - _signed(existing["jenis_penyesuaian"], existing["jumlah"])
    if old_after_removal < 0:
        raise HTTPException(409, "Penyesuaian ini tidak dapat diubah karena stoknya sudah digunakan transaksi lain")
    new_base = old_after_removal if old_pair == new_pair else _stock(db, *new_pair)
    new_stock = new_base + _signed(payload.jenis_penyesuaian, payload.jumlah)
    if new_stock < 0:
        raise HTTPException(409, f"Stok tidak mencukupi. Stok tersedia {new_base}")

    note = f"{payload.alasan.replace('_',' ').title()}: {payload.catatan or '-'}"
    db.execute(text("""UPDATE penyesuaian_stok SET id_produk=:product,id_gudang=:warehouse,jenis_penyesuaian=:kind,
        jumlah=:quantity,alasan=:reason,catatan=:note WHERE id_penyesuaian=:id"""), {
        "product": payload.id_produk, "warehouse": payload.id_gudang, "kind": payload.jenis_penyesuaian,
        "quantity": payload.jumlah, "reason": payload.alasan, "note": payload.catatan, "id": adjustment_id,
    })
    db.execute(text("""UPDATE pergerakan_stok SET id_produk=:product,id_gudang=:warehouse,jenis_pergerakan=:kind,
        jumlah=:quantity,keterangan=:note WHERE id_penyesuaian=:id"""), {
        "product": payload.id_produk, "warehouse": payload.id_gudang, "kind": payload.jenis_penyesuaian,
        "quantity": payload.jumlah, "note": note, "id": adjustment_id,
    })
    write_activity(db, actor, "UPDATE", "penyesuaian_stok", f"Memperbarui {existing['nomor_penyesuaian']} untuk {product}", request)
    db.commit()
    return {"message": "Penyesuaian berhasil diperbarui", "stok_saat_ini": new_stock}


@router.delete("/inventory/adjustments/{adjustment_id}")
def delete_adjustment(adjustment_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("inventory.adjust"))):
    existing = db.execute(text("""SELECT a.* FROM penyesuaian_stok a WHERE a.id_penyesuaian=:id FOR UPDATE"""), {"id": adjustment_id}).mappings().first()
    if not existing:
        raise HTTPException(404, "Penyesuaian tidak ditemukan")
    _lock_stock_pairs(db, {(existing["id_produk"], existing["id_gudang"])})
    stock_after = _stock(db, existing["id_produk"], existing["id_gudang"]) - _signed(existing["jenis_penyesuaian"], existing["jumlah"])
    if stock_after < 0:
        raise HTTPException(409, "Penyesuaian ini tidak dapat dihapus karena stoknya sudah digunakan transaksi lain")
    db.execute(text("DELETE FROM pergerakan_stok WHERE id_penyesuaian=:id"), {"id": adjustment_id})
    db.execute(text("DELETE FROM penyesuaian_stok WHERE id_penyesuaian=:id"), {"id": adjustment_id})
    write_activity(db, actor, "DELETE", "penyesuaian_stok", f"Menghapus {existing['nomor_penyesuaian']}", request)
    db.commit()
    return {"message": "Penyesuaian berhasil dihapus", "stok_saat_ini": stock_after}
