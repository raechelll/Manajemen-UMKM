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
from app.schemas.sales import SaleIn


router = APIRouter(tags=["Sales"])


def sale_detail_data(item_id: int, db: Session) -> dict:
    header = db.execute(
        text(
            """
            SELECT s.id_penjualan,s.nomor_penjualan,s.tanggal_penjualan,s.status,
                   s.catatan,s.id_pelanggan,c.nama_pelanggan,s.id_gudang,
                   g.nama_gudang,u.nama dibuat_oleh
            FROM penjualan s
            LEFT JOIN pelanggan c ON c.id_pelanggan=s.id_pelanggan
            JOIN gudang g ON g.id_gudang=s.id_gudang
            JOIN pengguna u ON u.id_pengguna=s.id_pengguna
            WHERE s.id_penjualan=:id
            """
        ),
        {"id": item_id},
    ).mappings().first()
    if not header:
        raise HTTPException(404, "Penjualan tidak ditemukan")
    items = db.execute(
        text(
            """
            SELECT d.id_detail_penjualan,d.id_produk,p.kode_produk,p.nama_produk,
                   COALESCE(sa.simbol,sa.nama_satuan) satuan,d.jumlah,d.harga_satuan,
                   d.jumlah*d.harga_satuan subtotal
            FROM detail_penjualan d
            JOIN produk p ON p.id_produk=d.id_produk
            JOIN satuan sa ON sa.id_satuan=p.id_satuan
            WHERE d.id_penjualan=:id
            ORDER BY d.id_detail_penjualan
            """
        ),
        {"id": item_id},
    ).mappings().all()
    result = dict(header)
    result["items"] = [dict(item) for item in items]
    result["total"] = sum(item["subtotal"] for item in items)
    return result


def validate_sale_references(payload: SaleIn, db: Session) -> None:
    if not db.execute(
        text("SELECT 1 FROM gudang WHERE id_gudang=:id AND deleted_at IS NULL"),
        {"id": payload.id_gudang},
    ).first():
        raise HTTPException(400, "Gudang tidak valid")
    if payload.id_pelanggan and not db.execute(
        text(
            "SELECT 1 FROM pelanggan WHERE id_pelanggan=:id AND deleted_at IS NULL"
        ),
        {"id": payload.id_pelanggan},
    ).first():
        raise HTTPException(400, "Pelanggan tidak valid")
    valid_products = set(
        db.execute(
            text(
                """
                SELECT id_produk FROM produk
                WHERE id_produk=ANY(:ids) AND is_aktif=true AND deleted_at IS NULL
                """
            ),
            {"ids": [item.id_produk for item in payload.items]},
        ).scalars()
    )
    if len(valid_products) != len(payload.items):
        raise HTTPException(400, "Terdapat produk yang tidak aktif atau tidak valid")


def replace_sale_items(item_id: int, payload: SaleIn, db: Session) -> None:
    db.execute(
        text("DELETE FROM detail_penjualan WHERE id_penjualan=:id"),
        {"id": item_id},
    )
    for item in payload.items:
        db.execute(
            text(
                """
                INSERT INTO detail_penjualan
                    (id_penjualan,id_produk,jumlah,harga_satuan)
                VALUES (:sale,:product,:quantity,:price)
                """
            ),
            {
                "sale": item_id,
                "product": item.id_produk,
                "quantity": item.jumlah,
                "price": item.harga_satuan,
            },
        )


@router.get("/sales")
def sales(
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    search: str = "",
    status: str | None = None,
    customer_id: int | None = None,
    warehouse_id: int | None = None,
    date_from: date | None = None,
    date_to: date | None = None,
    sort: str = "",
    db: Session = Depends(get_db),
    _: User = Depends(require_permission("sales.read")),
):
    validate_date_range(date_from, date_to)
    order = sort_order(sort, {
        "date_asc": "s.tanggal_penjualan ASC,s.id_penjualan ASC",
        "date_desc": "s.tanggal_penjualan DESC,s.id_penjualan DESC",
        "total_desc": "total DESC,s.id_penjualan DESC",
    }, "s.tanggal_penjualan DESC,s.id_penjualan DESC")
    conditions = ["1=1"]
    params: dict = {"limit": page_size, "offset": (page - 1) * page_size}
    if search:
        conditions.append(
            "(s.nomor_penjualan ILIKE :search OR c.nama_pelanggan ILIKE :search)"
        )
        params["search"] = f"%{search}%"
    if status:
        conditions.append("s.status=:status")
        params["status"] = status
    if customer_id:
        conditions.append("s.id_pelanggan=:customer")
        params["customer"] = customer_id
    if warehouse_id:
        conditions.append("s.id_gudang=:warehouse")
        params["warehouse"] = warehouse_id
    if date_from:
        conditions.append("s.tanggal_penjualan::date>=:date_from")
        params["date_from"] = date_from
    if date_to:
        conditions.append("s.tanggal_penjualan::date<=:date_to")
        params["date_to"] = date_to
    where = " AND ".join(conditions)
    joins = """
        FROM penjualan s
        LEFT JOIN pelanggan c ON c.id_pelanggan=s.id_pelanggan
        JOIN gudang g ON g.id_gudang=s.id_gudang
        JOIN pengguna u ON u.id_pengguna=s.id_pengguna
        LEFT JOIN detail_penjualan d ON d.id_penjualan=s.id_penjualan
    """
    total = db.execute(
        text(
            f"SELECT count(DISTINCT s.id_penjualan) {joins} WHERE {where}"
        ),
        params,
    ).scalar_one()
    rows = db.execute(
        text(
            f"""
            SELECT s.id_penjualan,s.nomor_penjualan,s.tanggal_penjualan,s.status,
                   s.id_pelanggan,COALESCE(c.nama_pelanggan,'Umum') nama_pelanggan,
                   s.id_gudang,g.nama_gudang,u.nama dibuat_oleh,
                   count(d.id_detail_penjualan) jumlah_item,
                   COALESCE(SUM(d.jumlah*d.harga_satuan),0) total
            {joins} WHERE {where}
            GROUP BY s.id_penjualan,c.id_pelanggan,g.id_gudang,u.id_pengguna
            ORDER BY {order}
            LIMIT :limit OFFSET :offset
            """
        ),
        params,
    ).mappings().all()
    return {
        "items": rows,
        "page": page,
        "page_size": page_size,
        "total": total,
        "total_pages": ceil(total / page_size) if total else 0,
    }


@router.get("/sales/stock-options")
def sale_stock_options(
    warehouse_id: int,
    db: Session = Depends(get_db),
    _: User = Depends(require_permission("sales.read")),
):
    return db.execute(
        text(
            """
            SELECT p.id_produk,p.kode_produk,p.nama_produk,
                   COALESCE(sa.simbol,sa.nama_satuan) satuan,
                   COALESCE(SUM(CASE
                     WHEN m.jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK') THEN m.jumlah
                     WHEN m.jenis_pergerakan IN ('KELUAR','PENYESUAIAN_KELUAR') THEN -m.jumlah
                     ELSE 0 END),0) stok_saat_ini
            FROM produk p
            JOIN satuan sa ON sa.id_satuan=p.id_satuan
            LEFT JOIN pergerakan_stok m
              ON m.id_produk=p.id_produk AND m.id_gudang=:warehouse
            WHERE p.is_aktif=true AND p.deleted_at IS NULL
            GROUP BY p.id_produk,sa.id_satuan
            ORDER BY p.nama_produk
            """
        ),
        {"warehouse": warehouse_id},
    ).mappings().all()


@router.get("/sales/{item_id}")
def sale_detail(
    item_id: int,
    db: Session = Depends(get_db),
    _: User = Depends(require_permission("sales.read")),
):
    return sale_detail_data(item_id, db)


@router.post("/sales", status_code=201)
def create_sale(
    payload: SaleIn,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("sales.create")),
):
    validate_sale_references(payload, db)
    number = db.execute(
        text(
            """
            SELECT 'SO-' || to_char(
              CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Jakarta','YYYYMMDD'
            ) || '-' || lpad(nextval('sale_number_seq')::text,4,'0')
            """
        )
    ).scalar_one()
    item_id = db.execute(
        text(
            """
            INSERT INTO penjualan
              (id_pelanggan,id_gudang,id_pengguna,nomor_penjualan,
               tanggal_penjualan,status,catatan)
            VALUES (:customer,:warehouse,:user,:number,:sale_date,'DRAFT',:note)
            RETURNING id_penjualan
            """
        ),
        {
            "customer": payload.id_pelanggan,
            "warehouse": payload.id_gudang,
            "user": actor.id_pengguna,
            "number": number,
            "sale_date": payload.tanggal_penjualan,
            "note": payload.catatan,
        },
    ).scalar_one()
    replace_sale_items(item_id, payload, db)
    write_activity(
        db, actor, "CREATE", "penjualan", f"Membuat penjualan {number}", request
    )
    db.commit()
    return {"id_penjualan": item_id, "nomor_penjualan": number}


@router.put("/sales/{item_id}")
def update_sale(
    item_id: int,
    payload: SaleIn,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("sales.update")),
):
    sale = db.execute(
        text(
            "SELECT nomor_penjualan,status FROM penjualan WHERE id_penjualan=:id FOR UPDATE"
        ),
        {"id": item_id},
    ).mappings().first()
    if not sale:
        raise HTTPException(404, "Penjualan tidak ditemukan")
    if sale["status"] != "DRAFT":
        raise HTTPException(409, "Hanya penjualan DRAFT yang dapat diedit")
    validate_sale_references(payload, db)
    db.execute(
        text(
            """
            UPDATE penjualan
            SET id_pelanggan=:customer,id_gudang=:warehouse,
                tanggal_penjualan=:sale_date,catatan=:note
            WHERE id_penjualan=:id
            """
        ),
        {
            "customer": payload.id_pelanggan,
            "warehouse": payload.id_gudang,
            "sale_date": payload.tanggal_penjualan,
            "note": payload.catatan,
            "id": item_id,
        },
    )
    replace_sale_items(item_id, payload, db)
    write_activity(
        db,
        actor,
        "UPDATE",
        "penjualan",
        f"Memperbarui penjualan {sale['nomor_penjualan']}",
        request,
    )
    db.commit()
    return {"message": "Penjualan berhasil diperbarui"}


@router.post(
    "/sales/{item_id}/complete",
    summary="Complete a sale and issue stock",
    description="Locks the sale and stock rows, rejects insufficient stock, and creates stock-out movements exactly once.",
    responses={403: {"description": "Permission denied"}, 404: {"description": "Sale not found"}, 409: {"description": "STOCK_INSUFFICIENT or sale state conflict"}},
)
def complete_sale(
    item_id: int,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("sales.complete")),
):
    sale = db.execute(
        text(
            """
            SELECT id_penjualan,nomor_penjualan,id_gudang,status
            FROM penjualan WHERE id_penjualan=:id FOR UPDATE
            """
        ),
        {"id": item_id},
    ).mappings().first()
    if not sale:
        raise HTTPException(404, "Penjualan tidak ditemukan")
    if sale["status"] != "DRAFT":
        raise HTTPException(409, "Hanya penjualan DRAFT yang dapat diselesaikan")
    items = db.execute(
        text(
            """
            SELECT d.id_detail_penjualan,d.id_produk,d.jumlah,p.kode_produk,
                   p.nama_produk,COALESCE(sa.simbol,sa.nama_satuan) satuan
            FROM detail_penjualan d
            JOIN produk p ON p.id_produk=d.id_produk
            JOIN satuan sa ON sa.id_satuan=p.id_satuan
            WHERE d.id_penjualan=:id ORDER BY d.id_produk
            """
        ),
        {"id": item_id},
    ).mappings().all()
    if not items:
        raise HTTPException(409, "Penjualan belum memiliki item")

    for item in items:
        db.execute(
            text("SELECT pg_advisory_xact_lock(:product,:warehouse)"),
            {"product": item["id_produk"], "warehouse": sale["id_gudang"]},
        )
    shortages = []
    stocks: dict[int, object] = {}
    for item in items:
        current = db.execute(
            text(
                """
                SELECT COALESCE(SUM(CASE
                  WHEN jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK') THEN jumlah
                  WHEN jenis_pergerakan IN ('KELUAR','PENYESUAIAN_KELUAR') THEN -jumlah
                  ELSE 0 END),0)
                FROM pergerakan_stok
                WHERE id_produk=:product AND id_gudang=:warehouse
                """
            ),
            {"product": item["id_produk"], "warehouse": sale["id_gudang"]},
        ).scalar_one()
        stocks[item["id_produk"]] = current
        if item["jumlah"] > current:
            shortages.append(
                f"{item['nama_produk']}: diminta {item['jumlah']} {item['satuan']}, tersedia {current} {item['satuan']}"
            )
    if shortages:
        raise HTTPException(
            409,
            detail={
                "code": "STOCK_INSUFFICIENT",
                "message": "Stok tidak mencukupi. " + "; ".join(shortages),
            },
        )

    try:
        for item in items:
            db.execute(
                text(
                    """
                    INSERT INTO pergerakan_stok
                      (id_produk,id_gudang,id_pengguna,id_detail_penjualan,
                       jenis_pergerakan,jumlah,keterangan)
                    VALUES (:product,:warehouse,:user,:detail,'KELUAR',:quantity,:note)
                    """
                ),
                {
                    "product": item["id_produk"],
                    "warehouse": sale["id_gudang"],
                    "user": actor.id_pengguna,
                    "detail": item["id_detail_penjualan"],
                    "quantity": item["jumlah"],
                    "note": f"Penjualan {sale['nomor_penjualan']}",
                },
            )
        db.execute(
            text(
                "UPDATE penjualan SET status='SELESAI' WHERE id_penjualan=:id"
            ),
            {"id": item_id},
        )
        write_activity(
            db,
            actor,
            "COMPLETE",
            "penjualan",
            f"Menyelesaikan {sale['nomor_penjualan']} dan mencatat stok keluar",
            request,
        )
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(409, "Penjualan gagal diselesaikan karena konflik data") from None
    return {
        "message": "Penjualan selesai dan stok keluar berhasil dicatat",
        "stocks_before": stocks,
    }


@router.post("/sales/{item_id}/cancel")
def cancel_sale(
    item_id: int,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("sales.cancel")),
):
    sale = db.execute(
        text(
            "SELECT nomor_penjualan,status FROM penjualan WHERE id_penjualan=:id FOR UPDATE"
        ),
        {"id": item_id},
    ).mappings().first()
    if not sale:
        raise HTTPException(404, "Penjualan tidak ditemukan")
    if sale["status"] != "DRAFT":
        raise HTTPException(409, "Hanya penjualan DRAFT yang dapat dibatalkan")
    db.execute(
        text("UPDATE penjualan SET status='DIBATALKAN' WHERE id_penjualan=:id"),
        {"id": item_id},
    )
    write_activity(
        db,
        actor,
        "CANCEL",
        "penjualan",
        f"Membatalkan penjualan {sale['nomor_penjualan']}",
        request,
    )
    db.commit()
    return {"message": "Penjualan berhasil dibatalkan"}
