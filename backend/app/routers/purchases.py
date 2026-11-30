from app.routers.listing import sort_order, validate_date_range
from datetime import date
from math import ceil

from fastapi import APIRouter, Depends, HTTPException, Query, Request
from sqlalchemy import text
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models import User
from app.routers.dependencies import require_permission
from app.routers.helpers import write_activity
from app.schemas.purchases import PurchaseIn, ReceiptIn

router = APIRouter(tags=["Purchases and receipts"])


def purchase_detail_data(item_id: int, db: Session) -> dict:
    header = db.execute(text("""
        SELECT p.id_pembelian,p.nomor_pembelian,p.tanggal_pembelian,p.status,p.catatan,
               p.id_supplier,s.nama_supplier,p.id_gudang,g.nama_gudang,u.nama dibuat_oleh
        FROM pembelian p JOIN supplier s ON s.id_supplier=p.id_supplier
        JOIN gudang g ON g.id_gudang=p.id_gudang JOIN pengguna u ON u.id_pengguna=p.id_pengguna
        WHERE p.id_pembelian=:id
    """), {"id": item_id}).mappings().first()
    if not header:
        raise HTTPException(404, "Pembelian tidak ditemukan")
    items = db.execute(text("""
        SELECT d.id_detail_pembelian,d.id_produk,p.kode_produk,p.nama_produk,
               COALESCE(sa.simbol,sa.nama_satuan) satuan,d.jumlah,d.harga_satuan,
               d.jumlah*d.harga_satuan subtotal,
               COALESCE(SUM(dr.jumlah_diterima),0) jumlah_diterima,
               d.jumlah-COALESCE(SUM(dr.jumlah_diterima),0) sisa
        FROM detail_pembelian d JOIN produk p ON p.id_produk=d.id_produk
        JOIN satuan sa ON sa.id_satuan=p.id_satuan
        LEFT JOIN detail_penerimaan_barang dr ON dr.id_detail_pembelian=d.id_detail_pembelian
        WHERE d.id_pembelian=:id
        GROUP BY d.id_detail_pembelian,p.id_produk,sa.id_satuan
        ORDER BY d.id_detail_pembelian
    """), {"id": item_id}).mappings().all()
    receipts = db.execute(text("""
        SELECT r.id_penerimaan,r.nomor_penerimaan,r.tanggal_penerimaan,r.catatan,u.nama dibuat_oleh,
               COALESCE(SUM(d.jumlah_diterima),0) total_diterima
        FROM penerimaan_barang r JOIN pengguna u ON u.id_pengguna=r.id_pengguna
        LEFT JOIN detail_penerimaan_barang d ON d.id_penerimaan=r.id_penerimaan
        WHERE r.id_pembelian=:id GROUP BY r.id_penerimaan,u.id_pengguna ORDER BY r.tanggal_penerimaan DESC
    """), {"id": item_id}).mappings().all()
    result = dict(header)
    result["items"] = [dict(item) for item in items]
    result["receipts"] = [dict(item) for item in receipts]
    result["total"] = sum(item["subtotal"] for item in items)
    return result


def validate_purchase_references(payload: PurchaseIn, db: Session) -> None:
    if not db.execute(text("SELECT 1 FROM supplier WHERE id_supplier=:id AND deleted_at IS NULL"), {"id": payload.id_supplier}).first():
        raise HTTPException(400, "Supplier tidak valid")
    if not db.execute(text("SELECT 1 FROM gudang WHERE id_gudang=:id AND deleted_at IS NULL"), {"id": payload.id_gudang}).first():
        raise HTTPException(400, "Gudang tidak valid")
    offered = set(db.execute(text("""SELECT sp.id_produk FROM supplier_produk sp
        JOIN produk p ON p.id_produk=sp.id_produk
        WHERE sp.id_supplier=:id AND p.is_aktif=true AND p.deleted_at IS NULL"""), {"id": payload.id_supplier}).scalars().all())
    invalid = [item.id_produk for item in payload.items if item.id_produk not in offered]
    if invalid:
        raise HTTPException(400, "Semua produk harus berasal dari daftar produk supplier yang dipilih")


def replace_purchase_items(item_id: int, payload: PurchaseIn, db: Session) -> None:
    db.execute(text("DELETE FROM detail_pembelian WHERE id_pembelian=:id"), {"id": item_id})
    for item in payload.items:
        db.execute(text("""
            INSERT INTO detail_pembelian (id_pembelian,id_produk,jumlah,harga_satuan)
            VALUES (:purchase,:product,:quantity,:price)
        """), {"purchase": item_id, "product": item.id_produk, "quantity": item.jumlah, "price": item.harga_satuan})


@router.get("/purchases")
def purchases(
    page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), search: str = "",
    status: str | None = None, supplier_id: int | None = None, warehouse_id: int | None = None,
    date_from: date | None = None, date_to: date | None = None, sort: str = "",
    db: Session = Depends(get_db), _: User = Depends(require_permission("purchases.read")),
):
    validate_date_range(date_from, date_to)
    order = sort_order(sort, {
        "date_asc": "p.tanggal_pembelian ASC,p.id_pembelian ASC",
        "date_desc": "p.tanggal_pembelian DESC,p.id_pembelian DESC",
        "total_desc": "total DESC,p.id_pembelian DESC",
    }, "p.tanggal_pembelian DESC,p.id_pembelian DESC")
    conditions = ["1=1"]
    params: dict = {"limit": page_size, "offset": (page - 1) * page_size}
    if search:
        conditions.append("(p.nomor_pembelian ILIKE :search OR s.nama_supplier ILIKE :search)"); params["search"] = f"%{search}%"
    if status:
        conditions.append("p.status=:status"); params["status"] = status
    if supplier_id:
        conditions.append("p.id_supplier=:supplier"); params["supplier"] = supplier_id
    if warehouse_id:
        conditions.append("p.id_gudang=:warehouse"); params["warehouse"] = warehouse_id
    if date_from:
        conditions.append("p.tanggal_pembelian::date>=:date_from"); params["date_from"] = date_from
    if date_to:
        conditions.append("p.tanggal_pembelian::date<=:date_to"); params["date_to"] = date_to
    where = " AND ".join(conditions)
    total = db.execute(text(f"SELECT count(*) FROM pembelian p JOIN supplier s ON s.id_supplier=p.id_supplier WHERE {where}"), params).scalar_one()
    rows = db.execute(text(f"""
        SELECT p.id_pembelian,p.nomor_pembelian,p.tanggal_pembelian,p.status,p.id_supplier,s.nama_supplier,
               p.id_gudang,g.nama_gudang,u.nama dibuat_oleh,count(d.id_detail_pembelian) jumlah_item,
               COALESCE(SUM(d.jumlah*d.harga_satuan),0) total
        FROM pembelian p JOIN supplier s ON s.id_supplier=p.id_supplier JOIN gudang g ON g.id_gudang=p.id_gudang
        JOIN pengguna u ON u.id_pengguna=p.id_pengguna LEFT JOIN detail_pembelian d ON d.id_pembelian=p.id_pembelian
        WHERE {where} GROUP BY p.id_pembelian,s.id_supplier,g.id_gudang,u.id_pengguna
        ORDER BY {order} LIMIT :limit OFFSET :offset
    """), params).mappings().all()
    return {"items": rows, "page": page, "page_size": page_size, "total": total, "total_pages": ceil(total / page_size) if total else 0}


@router.get("/purchases/{item_id}")
def purchase_detail(item_id: int, db: Session = Depends(get_db), _: User = Depends(require_permission("purchases.read"))):
    return purchase_detail_data(item_id, db)


@router.post(
    "/purchases",
    status_code=201,
    summary="Create a draft purchase order",
    description="Creates the PO header and items without changing inventory.",
    responses={403: {"description": "Permission denied"}, 422: {"description": "Invalid purchase data"}},
)
def create_purchase(payload: PurchaseIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("purchases.create"))):
    validate_purchase_references(payload, db)
    number = db.execute(text("SELECT 'PO-' || to_char(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Jakarta','YYYYMMDD') || '-' || lpad(nextval('purchase_number_seq')::text,4,'0')")).scalar_one()
    item_id = db.execute(text("""
        INSERT INTO pembelian (id_supplier,id_gudang,id_pengguna,nomor_pembelian,tanggal_pembelian,status,catatan)
        VALUES (:supplier,:warehouse,:user,:number,:purchase_date,'DRAFT',:note) RETURNING id_pembelian
    """), {"supplier": payload.id_supplier, "warehouse": payload.id_gudang, "user": actor.id_pengguna, "number": number, "purchase_date": payload.tanggal_pembelian, "note": payload.catatan}).scalar_one()
    replace_purchase_items(item_id, payload, db)
    write_activity(db, actor, "CREATE", "pembelian", f"Membuat pembelian {number}", request)
    db.commit()
    return {"id_pembelian": item_id, "nomor_pembelian": number}


@router.put("/purchases/{item_id}")
def update_purchase(item_id: int, payload: PurchaseIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("purchases.update"))):
    purchase = db.execute(text("SELECT nomor_pembelian,status FROM pembelian WHERE id_pembelian=:id FOR UPDATE"), {"id": item_id}).mappings().first()
    if not purchase:
        raise HTTPException(404, "Pembelian tidak ditemukan")
    if purchase["status"] != "DRAFT":
        raise HTTPException(409, "Hanya pembelian berstatus DRAFT yang dapat diedit")
    validate_purchase_references(payload, db)
    db.execute(text("""UPDATE pembelian SET id_supplier=:supplier,id_gudang=:warehouse,tanggal_pembelian=:purchase_date,catatan=:note WHERE id_pembelian=:id"""), {"supplier": payload.id_supplier, "warehouse": payload.id_gudang, "purchase_date": payload.tanggal_pembelian, "note": payload.catatan, "id": item_id})
    replace_purchase_items(item_id, payload, db)
    write_activity(db, actor, "UPDATE", "pembelian", f"Memperbarui pembelian {purchase['nomor_pembelian']}", request)
    db.commit()
    return {"message": "Pembelian berhasil diperbarui"}


@router.post(
    "/purchases/{item_id}/submit",
    summary="Submit a purchase order",
    description="Moves a DRAFT purchase order to DIPESAN; inventory remains unchanged.",
    responses={403: {"description": "Permission denied"}, 404: {"description": "Purchase not found"}, 409: {"description": "Purchase state conflict"}},
)
def submit_purchase(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("purchases.submit"))):
    purchase = db.execute(text("SELECT nomor_pembelian,status FROM pembelian WHERE id_pembelian=:id FOR UPDATE"), {"id": item_id}).mappings().first()
    if not purchase:
        raise HTTPException(404, "Pembelian tidak ditemukan")
    if purchase["status"] != "DRAFT":
        raise HTTPException(409, "Hanya pembelian DRAFT yang dapat dikirim")
    if not db.execute(text("SELECT 1 FROM detail_pembelian WHERE id_pembelian=:id"), {"id": item_id}).first():
        raise HTTPException(409, "Pembelian belum memiliki item")
    db.execute(text("UPDATE pembelian SET status='DIPESAN' WHERE id_pembelian=:id"), {"id": item_id})
    write_activity(db, actor, "SUBMIT", "pembelian", f"Mengirim pesanan {purchase['nomor_pembelian']}", request)
    db.commit()
    return {"message": "Pembelian berhasil dikirim ke supplier"}


@router.post("/purchases/{item_id}/cancel")
def cancel_purchase(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("purchases.cancel"))):
    purchase = db.execute(text("SELECT nomor_pembelian,status FROM pembelian WHERE id_pembelian=:id FOR UPDATE"), {"id": item_id}).mappings().first()
    if not purchase:
        raise HTTPException(404, "Pembelian tidak ditemukan")
    if purchase["status"] not in ("DRAFT", "DIPESAN"):
        raise HTTPException(409, "Pembelian ini tidak dapat dibatalkan")
    if db.execute(text("SELECT 1 FROM penerimaan_barang WHERE id_pembelian=:id"), {"id": item_id}).first():
        raise HTTPException(409, "Pembelian yang sudah memiliki penerimaan tidak dapat dibatalkan")
    db.execute(text("UPDATE pembelian SET status='DIBATALKAN' WHERE id_pembelian=:id"), {"id": item_id})
    write_activity(db, actor, "CANCEL", "pembelian", f"Membatalkan pembelian {purchase['nomor_pembelian']}", request)
    db.commit()
    return {"message": "Pembelian berhasil dibatalkan"}


@router.get("/receipts")
def receipts(page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), search: str = "", db: Session = Depends(get_db), _: User = Depends(require_permission("receipts.read"))):
    condition = "AND (r.nomor_penerimaan ILIKE :search OR p.nomor_pembelian ILIKE :search OR s.nama_supplier ILIKE :search)" if search else ""
    params = {"search": f"%{search}%", "limit": page_size, "offset": (page - 1) * page_size}
    total = db.execute(text(f"SELECT count(*) FROM penerimaan_barang r JOIN pembelian p ON p.id_pembelian=r.id_pembelian JOIN supplier s ON s.id_supplier=p.id_supplier WHERE 1=1 {condition}"), params).scalar_one()
    rows = db.execute(text(f"""
        SELECT r.id_penerimaan,r.nomor_penerimaan,r.tanggal_penerimaan,p.id_pembelian,p.nomor_pembelian,
               s.nama_supplier,g.nama_gudang,u.nama diterima_oleh,count(d.id_detail_penerimaan) jumlah_item,
               COALESCE(SUM(d.jumlah_diterima),0) total_diterima
        FROM penerimaan_barang r JOIN pembelian p ON p.id_pembelian=r.id_pembelian JOIN supplier s ON s.id_supplier=p.id_supplier
        JOIN gudang g ON g.id_gudang=p.id_gudang JOIN pengguna u ON u.id_pengguna=r.id_pengguna
        LEFT JOIN detail_penerimaan_barang d ON d.id_penerimaan=r.id_penerimaan WHERE 1=1 {condition}
        GROUP BY r.id_penerimaan,p.id_pembelian,s.id_supplier,g.id_gudang,u.id_pengguna
        ORDER BY r.tanggal_penerimaan DESC,r.id_penerimaan DESC LIMIT :limit OFFSET :offset
    """), params).mappings().all()
    return {"items": rows, "page": page, "page_size": page_size, "total": total, "total_pages": ceil(total / page_size) if total else 0}


@router.get("/receipts/{item_id}")
def receipt_detail(item_id: int, db: Session = Depends(get_db), _: User = Depends(require_permission("receipts.read"))):
    header = db.execute(text("""SELECT r.id_penerimaan,r.nomor_penerimaan,r.tanggal_penerimaan,r.catatan,p.nomor_pembelian,s.nama_supplier,g.nama_gudang,u.nama diterima_oleh FROM penerimaan_barang r JOIN pembelian p ON p.id_pembelian=r.id_pembelian JOIN supplier s ON s.id_supplier=p.id_supplier JOIN gudang g ON g.id_gudang=p.id_gudang JOIN pengguna u ON u.id_pengguna=r.id_pengguna WHERE r.id_penerimaan=:id"""), {"id": item_id}).mappings().first()
    if not header:
        raise HTTPException(404, "Penerimaan tidak ditemukan")
    items = db.execute(text("""SELECT p.kode_produk,p.nama_produk,COALESCE(s.simbol,s.nama_satuan) satuan,d.jumlah_diterima FROM detail_penerimaan_barang d JOIN detail_pembelian dp ON dp.id_detail_pembelian=d.id_detail_pembelian JOIN produk p ON p.id_produk=dp.id_produk JOIN satuan s ON s.id_satuan=p.id_satuan WHERE d.id_penerimaan=:id ORDER BY d.id_detail_penerimaan"""), {"id": item_id}).mappings().all()
    result = dict(header); result["items"] = [dict(item) for item in items]; return result


@router.post(
    "/receipts",
    status_code=201,
    summary="Record a partial or full goods receipt",
    description="Locks the purchase details, rejects over-receipt, and records stock-in atomically.",
    responses={403: {"description": "Permission denied"}, 404: {"description": "Purchase/detail not found"}, 409: {"description": "OVER_RECEIVE or purchase state conflict"}},
)
def create_receipt(payload: ReceiptIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("receipts.create"))):
    purchase = db.execute(text("SELECT id_pembelian,nomor_pembelian,id_gudang,status FROM pembelian WHERE id_pembelian=:id FOR UPDATE"), {"id": payload.id_pembelian}).mappings().first()
    if not purchase:
        raise HTTPException(404, "Pembelian tidak ditemukan")
    if purchase["status"] != "DIPESAN":
        raise HTTPException(409, "Penerimaan hanya dapat dibuat untuk pembelian berstatus DIPESAN")
    detail_rows = db.execute(text("SELECT id_detail_pembelian,jumlah,id_produk FROM detail_pembelian WHERE id_pembelian=:id FOR UPDATE"), {"id": payload.id_pembelian}).mappings().all()
    details = {row["id_detail_pembelian"]: row for row in detail_rows}
    received = dict(db.execute(text("""SELECT dr.id_detail_pembelian,COALESCE(SUM(dr.jumlah_diterima),0) total FROM detail_penerimaan_barang dr JOIN penerimaan_barang r ON r.id_penerimaan=dr.id_penerimaan WHERE r.id_pembelian=:id GROUP BY dr.id_detail_pembelian"""), {"id": payload.id_pembelian}).all())
    for item in payload.items:
        detail = details.get(item.id_detail_pembelian)
        if not detail:
            raise HTTPException(400, "Item penerimaan tidak termasuk dalam pembelian")
        remaining = detail["jumlah"] - received.get(item.id_detail_pembelian, 0)
        if item.jumlah_diterima > remaining:
            raise HTTPException(409, detail={
                "code": "OVER_RECEIVE",
                "message": f"Jumlah diterima melebihi sisa pesanan untuk detail {item.id_detail_pembelian}",
            })
    number = db.execute(text("SELECT 'GR-' || to_char(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Jakarta','YYYYMMDD') || '-' || lpad(nextval('receipt_number_seq')::text,4,'0')")).scalar_one()
    try:
        receipt_id = db.execute(text("""INSERT INTO penerimaan_barang (id_pembelian,id_pengguna,nomor_penerimaan,tanggal_penerimaan,catatan) VALUES (:purchase,:user,:number,:receipt_date,:note) RETURNING id_penerimaan"""), {"purchase": payload.id_pembelian, "user": actor.id_pengguna, "number": number, "receipt_date": payload.tanggal_penerimaan, "note": payload.catatan}).scalar_one()
        for item in payload.items:
            receipt_detail_id = db.execute(text("INSERT INTO detail_penerimaan_barang (id_penerimaan,id_detail_pembelian,jumlah_diterima) VALUES (:receipt,:detail,:quantity) RETURNING id_detail_penerimaan"), {"receipt": receipt_id, "detail": item.id_detail_pembelian, "quantity": item.jumlah_diterima}).scalar_one()
            detail = details[item.id_detail_pembelian]
            db.execute(text("""INSERT INTO pergerakan_stok (id_produk,id_gudang,id_pengguna,id_detail_pembelian,id_detail_penerimaan,jenis_pergerakan,jumlah,keterangan) VALUES (:product,:warehouse,:user,:detail,:receipt_detail,'MASUK',:quantity,:note)"""), {"product": detail["id_produk"], "warehouse": purchase["id_gudang"], "user": actor.id_pengguna, "detail": item.id_detail_pembelian, "receipt_detail": receipt_detail_id, "quantity": item.jumlah_diterima, "note": f"Penerimaan {number}"})
        db.execute(text("""UPDATE pembelian p SET status=CASE WHEN NOT EXISTS (SELECT 1 FROM detail_pembelian d WHERE d.id_pembelian=p.id_pembelian AND COALESCE((SELECT SUM(dr.jumlah_diterima) FROM detail_penerimaan_barang dr JOIN penerimaan_barang r ON r.id_penerimaan=dr.id_penerimaan WHERE dr.id_detail_pembelian=d.id_detail_pembelian),0)<d.jumlah) THEN 'DITERIMA' ELSE 'DIPESAN' END WHERE p.id_pembelian=:id"""), {"id": payload.id_pembelian})
        write_activity(db, actor, "RECEIVE", "penerimaan_barang", f"Mencatat penerimaan {number} untuk {purchase['nomor_pembelian']}", request)
        db.commit()
    except IntegrityError:
        db.rollback(); raise HTTPException(409, "Penerimaan gagal disimpan karena konflik data") from None
    status = db.execute(text("SELECT status FROM pembelian WHERE id_pembelian=:id"), {"id": payload.id_pembelian}).scalar_one()
    return {"id_penerimaan": receipt_id, "nomor_penerimaan": number, "purchase_status": status}
