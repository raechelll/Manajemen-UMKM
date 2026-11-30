from app.routers.listing import sort_order
from datetime import datetime, timezone
from math import ceil

from fastapi import APIRouter, Depends, HTTPException, Query, Request, status
from sqlalchemy import func, or_, select, text
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, selectinload

from app.core.database import get_db
from app.models import Customer, Product, ProductCategory, Supplier, Unit, User, Warehouse
from app.routers.dependencies import require_permission
from app.routers.helpers import write_activity
from app.schemas.master_data import CategoryIn, ContactIn, ProductIn, ProductStatusIn, SupplierProductIn, UnitIn, WarehouseIn

router = APIRouter(tags=["Master Data"])


def deleted_page(model, id_field: str, name_field: str, search: str, page: int, page_size: int, db: Session, serializer=None):
    id_col, name_col = getattr(model, id_field), getattr(model, name_field)
    filters = [model.deleted_at.is_not(None)]
    if search:
        filters.append(name_col.ilike(f"%{search}%"))
    total = db.scalar(select(func.count()).select_from(model).where(*filters)) or 0
    rows = db.scalars(select(model).where(*filters).order_by(model.deleted_at.desc()).offset((page - 1) * page_size).limit(page_size)).all()
    user_ids = {row.deleted_by for row in rows if row.deleted_by}
    user_names = dict(db.execute(select(User.id_pengguna, User.nama).where(User.id_pengguna.in_(user_ids))).all()) if user_ids else {}
    items = []
    for row in rows:
        data = serializer(row) if serializer else {id_field: getattr(row, id_field), name_field: getattr(row, name_field)}
        data.update({"deleted_at": row.deleted_at, "deleted_by": user_names.get(row.deleted_by, "Sistem")})
        items.append(data)
    return {"items": items, "page": page, "page_size": page_size, "total": total, "total_pages": ceil(total / page_size) if total else 0}


def resource_counts(model, db: Session):
    active = db.scalar(select(func.count()).select_from(model).where(model.deleted_at.is_(None))) or 0
    deleted = db.scalar(select(func.count()).select_from(model).where(model.deleted_at.is_not(None))) or 0
    return {"active_count": active, "deleted_count": deleted}


def soft_delete(item, actor: User, entity: str, label: str, request: Request, db: Session):
    if item.deleted_at is not None:
        raise HTTPException(404, "Data aktif tidak ditemukan")
    item.deleted_at = datetime.now(timezone.utc); item.deleted_by = actor.id_pengguna
    write_activity(db, actor, f"{entity.upper()}_DELETE", entity, f"Memindahkan {label} ke data dihapus", request)
    db.commit()
    return {"message": "Data dipindahkan ke tab Dihapus"}


def restore(item, actor: User, entity: str, label: str, request: Request, db: Session):
    if item.deleted_at is None:
        raise HTTPException(404, "Data dihapus tidak ditemukan")
    item.deleted_at = None; item.deleted_by = None
    write_activity(db, actor, f"{entity.upper()}_RESTORE", entity, f"Memulihkan {label}", request)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(409, detail={
            "code": "RESTORE_UNIQUE_CONFLICT",
            "message": "Data tidak dapat dipulihkan karena nilai unik sudah digunakan",
        }) from None
    return {"message": "Data berhasil dipulihkan"}


def permanent_delete(item, actor: User, entity: str, label: str, request: Request, db: Session):
    if item.deleted_at is None:
        raise HTTPException(404, "Data dihapus tidak ditemukan")
    db.delete(item)
    write_activity(db, actor, f"{entity.upper()}_DELETE_PERMANENT", entity, f"Menghapus permanen {label}", request)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(409, detail={
            "code": "RESOURCE_IN_USE",
            "message": "Data tidak dapat dihapus permanen karena masih digunakan",
        }) from None
    return {"message": "Data berhasil dihapus permanen"}


def commit_or_conflict(db: Session, message: str) -> None:
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(status_code=409, detail=message) from None


def product_json(product: Product) -> dict:
    return {
        "id_produk": product.id_produk, "kode_produk": product.kode_produk, "nama_produk": product.nama_produk,
        "id_kategori": product.id_kategori, "kategori": product.category.nama_kategori,
        "id_satuan": product.id_satuan, "satuan": product.unit.simbol or product.unit.nama_satuan,
        "jenis_produk": product.jenis_produk, "stok_minimum": product.stok_minimum, "is_aktif": product.is_aktif,
    }


@router.get("/categories")
def categories(db: Session = Depends(get_db), _: User = Depends(require_permission("master.read"))):
    rows = db.execute(select(ProductCategory, func.count(Product.id_produk).filter(Product.deleted_at.is_(None))).outerjoin(Product).where(ProductCategory.deleted_at.is_(None)).group_by(ProductCategory.id_kategori).order_by(ProductCategory.nama_kategori)).all()
    return [{"id_kategori": item.id_kategori, "nama_kategori": item.nama_kategori, "jumlah_produk": count} for item, count in rows]


@router.get("/categories/counts")
def category_counts(db: Session = Depends(get_db), _: User = Depends(require_permission("master.read"))): return resource_counts(ProductCategory, db)


@router.get("/categories/deleted")
def deleted_categories(search: str = "", page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), db: Session = Depends(get_db), _: User = Depends(require_permission("categories.deleted.read"))):
    return deleted_page(ProductCategory, "id_kategori", "nama_kategori", search, page, page_size, db)


@router.post("/categories/{item_id}/restore")
def restore_category(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("categories.deleted.restore"))):
    item = db.get(ProductCategory, item_id); return restore(item, actor, "kategori_produk", item.nama_kategori, request, db) if item else (_ for _ in ()).throw(HTTPException(404, "Kategori tidak ditemukan"))


@router.delete("/categories/{item_id}/permanent")
def permanent_category(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("categories.deleted.delete"))):
    item = db.get(ProductCategory, item_id); return permanent_delete(item, actor, "kategori_produk", item.nama_kategori, request, db) if item else (_ for _ in ()).throw(HTTPException(404, "Kategori tidak ditemukan"))


@router.post("/categories", status_code=201)
def create_category(payload: CategoryIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("master.update"))):
    item = ProductCategory(nama_kategori=payload.nama_kategori.strip()); db.add(item)
    write_activity(db, actor, "CREATE", "kategori_produk", f"Menambah kategori {item.nama_kategori}", request)
    commit_or_conflict(db, "Nama kategori sudah digunakan")
    return {"id_kategori": item.id_kategori, "nama_kategori": item.nama_kategori}


@router.put("/categories/{item_id}")
def update_category(item_id: int, payload: CategoryIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("master.update"))):
    item = db.get(ProductCategory, item_id)
    if not item or item.deleted_at is not None: raise HTTPException(404, "Kategori tidak ditemukan")
    item.nama_kategori = payload.nama_kategori.strip(); write_activity(db, actor, "UPDATE", "kategori_produk", f"Memperbarui kategori {item.nama_kategori}", request)
    commit_or_conflict(db, "Nama kategori sudah digunakan")
    return {"message": "Kategori berhasil diperbarui"}


@router.delete("/categories/{item_id}")
def delete_category(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("master.update"))):
    item = db.get(ProductCategory, item_id)
    if not item: raise HTTPException(404, "Kategori tidak ditemukan")
    return soft_delete(item, actor, "kategori_produk", item.nama_kategori, request, db)


@router.get("/units")
def units(db: Session = Depends(get_db), _: User = Depends(require_permission("master.read"))):
    rows = db.execute(select(Unit, func.count(Product.id_produk).filter(Product.deleted_at.is_(None))).outerjoin(Product).where(Unit.deleted_at.is_(None)).group_by(Unit.id_satuan).order_by(Unit.nama_satuan)).all()
    return [{"id_satuan": item.id_satuan, "nama_satuan": item.nama_satuan, "simbol": item.simbol, "jumlah_produk": count} for item, count in rows]


@router.get("/units/counts")
def unit_counts(db: Session = Depends(get_db), _: User = Depends(require_permission("master.read"))): return resource_counts(Unit, db)


@router.get("/units/deleted")
def deleted_units(search: str = "", page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), db: Session = Depends(get_db), _: User = Depends(require_permission("units.deleted.read"))):
    return deleted_page(Unit, "id_satuan", "nama_satuan", search, page, page_size, db, lambda row: {"id_satuan": row.id_satuan, "nama_satuan": row.nama_satuan, "simbol": row.simbol})


@router.post("/units/{item_id}/restore")
def restore_unit(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("units.deleted.restore"))):
    item = db.get(Unit, item_id); return restore(item, actor, "satuan", item.nama_satuan, request, db) if item else (_ for _ in ()).throw(HTTPException(404, "Satuan tidak ditemukan"))


@router.delete("/units/{item_id}/permanent")
def permanent_unit(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("units.deleted.delete"))):
    item = db.get(Unit, item_id); return permanent_delete(item, actor, "satuan", item.nama_satuan, request, db) if item else (_ for _ in ()).throw(HTTPException(404, "Satuan tidak ditemukan"))


@router.post("/units", status_code=201)
def create_unit(payload: UnitIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("master.update"))):
    item = Unit(**payload.model_dump()); db.add(item); write_activity(db, actor, "CREATE", "satuan", f"Menambah satuan {item.nama_satuan}", request); db.commit()
    return {"id_satuan": item.id_satuan, **payload.model_dump()}


@router.put("/units/{item_id}")
def update_unit(item_id: int, payload: UnitIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("master.update"))):
    item = db.get(Unit, item_id)
    if not item or item.deleted_at is not None: raise HTTPException(404, "Satuan tidak ditemukan")
    for key, value in payload.model_dump().items(): setattr(item, key, value)
    write_activity(db, actor, "UPDATE", "satuan", f"Memperbarui satuan {item.nama_satuan}", request); db.commit(); return {"message": "Satuan berhasil diperbarui"}


@router.delete("/units/{item_id}")
def delete_unit(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("master.update"))):
    item = db.get(Unit, item_id)
    if not item: raise HTTPException(404, "Satuan tidak ditemukan")
    return soft_delete(item, actor, "satuan", item.nama_satuan, request, db)


@router.get("/products")
def products(sort: str = "", page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), search: str = "", category_id: int | None = None, type: str | None = None, is_active: bool | None = None, db: Session = Depends(get_db), _: User = Depends(require_permission("master.read"))):
    filters = [Product.deleted_at.is_(None)]
    if search: filters.append(or_(Product.kode_produk.ilike(f"%{search}%"), Product.nama_produk.ilike(f"%{search}%")))
    if category_id: filters.append(Product.id_kategori == category_id)
    if type: filters.append(Product.jenis_produk == type)
    if is_active is not None: filters.append(Product.is_aktif == is_active)
    total = db.scalar(select(func.count()).select_from(Product).where(*filters)) or 0
    query = select(Product).options(selectinload(Product.category), selectinload(Product.unit)).where(*filters).order_by(text(sort_order(sort, {"name_asc": "nama_produk ASC,id_produk ASC", "name_desc": "nama_produk DESC,id_produk DESC"}, "nama_produk ASC,id_produk ASC"))).offset((page-1)*page_size).limit(page_size)
    items = [product_json(item) for item in db.scalars(query).all()]
    return {"items": items, "page": page, "page_size": page_size, "total": total, "total_pages": ceil(total/page_size) if total else 0}


@router.get("/products/counts")
def product_counts(db: Session = Depends(get_db), _: User = Depends(require_permission("master.read"))): return resource_counts(Product, db)


@router.get("/products/deleted")
def deleted_products(
    search: str = "",
    sort: str = "",
    category_id: int | None = None,
    type: str | None = None,
    is_active: bool | None = None,
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
    _: User = Depends(require_permission("products.deleted.read")),
):
    filters = [Product.deleted_at.is_not(None)]
    if search:
        filters.append(
            or_(
                Product.kode_produk.ilike(f"%{search}%"),
                Product.nama_produk.ilike(f"%{search}%"),
            )
        )
    if category_id is not None:
        filters.append(Product.id_kategori == category_id)
    if type:
        filters.append(Product.jenis_produk == type)
    if is_active is not None:
        filters.append(Product.is_aktif == is_active)

    total = db.scalar(select(func.count()).select_from(Product).where(*filters)) or 0
    rows = db.scalars(
        select(Product)
        .options(selectinload(Product.category), selectinload(Product.unit))
        .where(*filters)
        .order_by(text(sort_order(sort, {"name_asc": "nama_produk ASC,id_produk ASC", "name_desc": "nama_produk DESC,id_produk DESC"}, "deleted_at DESC,id_produk DESC")))
        .offset((page - 1) * page_size)
        .limit(page_size)
    ).all()
    user_ids = {row.deleted_by for row in rows if row.deleted_by}
    user_names = (
        dict(
            db.execute(
                select(User.id_pengguna, User.nama).where(
                    User.id_pengguna.in_(user_ids)
                )
            ).all()
        )
        if user_ids
        else {}
    )
    items = []
    for row in rows:
        data = product_json(row)
        data.update(
            {
                "deleted_at": row.deleted_at,
                "deleted_by": user_names.get(row.deleted_by, "Sistem"),
            }
        )
        items.append(data)
    return {
        "items": items,
        "page": page,
        "page_size": page_size,
        "total": total,
        "total_pages": ceil(total / page_size) if total else 0,
    }


@router.post("/products/{item_id}/restore")
def restore_product(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("products.deleted.restore"))):
    item = db.get(Product, item_id); return restore(item, actor, "produk", item.kode_produk, request, db) if item else (_ for _ in ()).throw(HTTPException(404, "Produk tidak ditemukan"))


@router.delete("/products/{item_id}/permanent")
def permanent_product(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("products.deleted.delete"))):
    item = db.get(Product, item_id); return permanent_delete(item, actor, "produk", item.kode_produk, request, db) if item else (_ for _ in ()).throw(HTTPException(404, "Produk tidak ditemukan"))


@router.get("/products/{item_id}")
def product_detail(item_id: int, db: Session = Depends(get_db), _: User = Depends(require_permission("master.read"))):
    item = db.scalar(select(Product).options(selectinload(Product.category), selectinload(Product.unit)).where(Product.id_produk == item_id, Product.deleted_at.is_(None)))
    if not item: raise HTTPException(404, "Produk tidak ditemukan")
    result = product_json(item)
    result["stok_per_gudang"] = db.execute(text("""SELECT g.nama_gudang, COALESCE(SUM(CASE WHEN p.jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK') THEN p.jumlah ELSE -p.jumlah END),0) stok FROM gudang g LEFT JOIN pergerakan_stok p ON p.id_gudang=g.id_gudang AND p.id_produk=:id GROUP BY g.id_gudang ORDER BY g.nama_gudang"""), {"id": item_id}).mappings().all()
    return result


@router.post("/products", status_code=201)
def create_product(payload: ProductIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("master.update"))):
    category = db.get(ProductCategory, payload.id_kategori); unit = db.get(Unit, payload.id_satuan)
    if not category or category.deleted_at is not None or not unit or unit.deleted_at is not None: raise HTTPException(400, "Kategori atau satuan tidak valid")
    values=payload.model_dump(); values["kode_produk"]=payload.kode_produk.strip().upper(); item=Product(**values); db.add(item); write_activity(db, actor, "CREATE", "produk", f"Menambah produk {item.kode_produk}", request); commit_or_conflict(db, "Kode produk sudah digunakan"); return {"id_produk":item.id_produk}


@router.put("/products/{item_id}")
def update_product(item_id: int, payload: ProductIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("master.update"))):
    item=db.get(Product,item_id)
    if not item or item.deleted_at is not None: raise HTTPException(404,"Produk tidak ditemukan")
    for key,value in payload.model_dump().items(): setattr(item,key,value)
    item.kode_produk=item.kode_produk.strip().upper(); write_activity(db,actor,"UPDATE","produk",f"Memperbarui produk {item.kode_produk}",request); commit_or_conflict(db,"Kode produk sudah digunakan"); return {"message":"Produk berhasil diperbarui"}


@router.patch("/products/{item_id}/status")
def product_status(item_id:int,payload:ProductStatusIn,request:Request,db:Session=Depends(get_db),actor:User=Depends(require_permission("master.update"))):
    item=db.get(Product,item_id)
    if not item or item.deleted_at is not None: raise HTTPException(404,"Produk tidak ditemukan")
    item.is_aktif=payload.is_aktif; write_activity(db,actor,"STATUS","produk",f"Mengubah status {item.kode_produk}",request); db.commit(); return {"message":"Status produk berhasil diperbarui"}


@router.delete("/products/{item_id}")
def delete_product(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("master.update"))):
    item = db.get(Product, item_id)
    if not item: raise HTTPException(404, "Produk tidak ditemukan")
    return soft_delete(item, actor, "produk", item.kode_produk, request, db)


def contact_list(model, name_field: str, id_field: str, search: str, page: int, page_size: int, db: Session):
    name_col=getattr(model,name_field); filters=[model.deleted_at.is_(None)]
    if search: filters.append(or_(name_col.ilike(f"%{search}%"), model.telepon.ilike(f"%{search}%"), model.email.ilike(f"%{search}%")))
    total=db.scalar(select(func.count()).select_from(model).where(*filters)) or 0
    rows=db.scalars(select(model).where(*filters).order_by(name_col).offset((page-1)*page_size).limit(page_size)).all()
    return {"items":[{id_field:getattr(row,id_field),"nama":getattr(row,name_field),"telepon":row.telepon,"email":row.email,"alamat":row.alamat} for row in rows],"page":page,"page_size":page_size,"total":total,"total_pages":ceil(total/page_size) if total else 0}


@router.get("/suppliers")
def suppliers(page:int=Query(1,ge=1),page_size:int=Query(20,ge=1,le=100),search:str="",db:Session=Depends(get_db),_:User=Depends(require_permission("master.read"))): return contact_list(Supplier,"nama_supplier","id_supplier",search,page,page_size,db)


@router.get("/customers")
def customers(page:int=Query(1,ge=1),page_size:int=Query(20,ge=1,le=100),search:str="",db:Session=Depends(get_db),_:User=Depends(require_permission("master.read"))): return contact_list(Customer,"nama_pelanggan","id_pelanggan",search,page,page_size,db)


@router.get("/suppliers/counts")
def supplier_counts(db: Session = Depends(get_db), _: User = Depends(require_permission("master.read"))): return resource_counts(Supplier, db)
@router.get("/suppliers/deleted")
def deleted_suppliers(search: str = "", page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), db: Session = Depends(get_db), _: User = Depends(require_permission("suppliers.deleted.read"))):
    return deleted_page(Supplier, "id_supplier", "nama_supplier", search, page, page_size, db, lambda row: {"id_supplier": row.id_supplier, "nama": row.nama_supplier, "telepon": row.telepon, "email": row.email, "alamat": row.alamat})
@router.post("/suppliers/{item_id}/restore")
def restore_supplier(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("suppliers.deleted.restore"))):
    item = db.get(Supplier, item_id); return restore(item, actor, "supplier", item.nama_supplier, request, db) if item else (_ for _ in ()).throw(HTTPException(404, "Supplier tidak ditemukan"))
@router.delete("/suppliers/{item_id}/permanent")
def permanent_supplier(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("suppliers.deleted.delete"))):
    item = db.get(Supplier, item_id); return permanent_delete(item, actor, "supplier", item.nama_supplier, request, db) if item else (_ for _ in ()).throw(HTTPException(404, "Supplier tidak ditemukan"))


@router.get("/customers/counts")
def customer_counts(db: Session = Depends(get_db), _: User = Depends(require_permission("master.read"))): return resource_counts(Customer, db)
@router.get("/customers/deleted")
def deleted_customers(search: str = "", page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), db: Session = Depends(get_db), _: User = Depends(require_permission("customers.deleted.read"))):
    return deleted_page(Customer, "id_pelanggan", "nama_pelanggan", search, page, page_size, db, lambda row: {"id_pelanggan": row.id_pelanggan, "nama": row.nama_pelanggan, "telepon": row.telepon, "email": row.email, "alamat": row.alamat})
@router.post("/customers/{item_id}/restore")
def restore_customer(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("customers.deleted.restore"))):
    item = db.get(Customer, item_id); return restore(item, actor, "pelanggan", item.nama_pelanggan, request, db) if item else (_ for _ in ()).throw(HTTPException(404, "Pelanggan tidak ditemukan"))
@router.delete("/customers/{item_id}/permanent")
def permanent_customer(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("customers.deleted.delete"))):
    item = db.get(Customer, item_id); return permanent_delete(item, actor, "pelanggan", item.nama_pelanggan, request, db) if item else (_ for _ in ()).throw(HTTPException(404, "Pelanggan tidak ditemukan"))


def save_contact(model, id_field:str, name_field:str, item_id:int|None, payload:ContactIn, request:Request, db:Session, actor:User):
    item=db.get(model,item_id) if item_id else model()
    if item_id and (not item or item.deleted_at is not None): raise HTTPException(404,"Data tidak ditemukan")
    setattr(item,name_field,payload.nama.strip()); item.telepon=payload.telepon; item.email=payload.email; item.alamat=payload.alamat
    if not item_id: db.add(item)
    action="UPDATE" if item_id else "CREATE"; write_activity(db,actor,action,model.__tablename__,f"{action.title()} {payload.nama}",request); db.commit(); return {"id":getattr(item,id_field)}


@router.post("/suppliers",status_code=201)
def create_supplier(payload:ContactIn,request:Request,db:Session=Depends(get_db),actor:User=Depends(require_permission("master.update"))): return save_contact(Supplier,"id_supplier","nama_supplier",None,payload,request,db,actor)
@router.put("/suppliers/{item_id}")
def update_supplier(item_id:int,payload:ContactIn,request:Request,db:Session=Depends(get_db),actor:User=Depends(require_permission("master.update"))): return save_contact(Supplier,"id_supplier","nama_supplier",item_id,payload,request,db,actor)
@router.delete("/suppliers/{item_id}")
def delete_supplier(item_id:int,request:Request,db:Session=Depends(get_db),actor:User=Depends(require_permission("master.update"))):
    item=db.get(Supplier,item_id)
    if not item: raise HTTPException(404,"Supplier tidak ditemukan")
    return soft_delete(item,actor,"supplier",item.nama_supplier,request,db)


@router.get("/suppliers/{item_id}/products")
def supplier_products(item_id:int,db:Session=Depends(get_db),_:User=Depends(require_permission("master.read"))):
    supplier = db.get(Supplier,item_id)
    if not supplier or supplier.deleted_at is not None: raise HTTPException(404,"Supplier tidak ditemukan")
    return db.execute(text("""SELECT sp.id_supplier_produk,sp.id_produk,p.kode_produk,p.nama_produk,sp.harga_beli,sp.lead_time_hari,sp.is_supplier_utama,COALESCE(s.simbol,s.nama_satuan) satuan FROM supplier_produk sp JOIN produk p ON p.id_produk=sp.id_produk JOIN satuan s ON s.id_satuan=p.id_satuan WHERE sp.id_supplier=:id AND p.deleted_at IS NULL ORDER BY sp.is_supplier_utama DESC,p.nama_produk"""),{"id":item_id}).mappings().all()


@router.post("/suppliers/{item_id}/products",status_code=201)
def create_supplier_product(item_id:int,payload:SupplierProductIn,request:Request,db:Session=Depends(get_db),actor:User=Depends(require_permission("master.update"))):
    supplier=db.get(Supplier,item_id); product=db.get(Product,payload.id_produk)
    if not supplier or supplier.deleted_at is not None or not product or product.deleted_at is not None: raise HTTPException(400,"Supplier atau produk tidak valid")
    try:
        result=db.execute(text("""INSERT INTO supplier_produk (id_supplier,id_produk,harga_beli,lead_time_hari,is_supplier_utama) VALUES (:supplier,:product,:price,:lead,:main) RETURNING id_supplier_produk"""),{"supplier":item_id,"product":payload.id_produk,"price":payload.harga_beli,"lead":payload.lead_time_hari,"main":payload.is_supplier_utama}).scalar_one()
        write_activity(db,actor,"CREATE","supplier_produk",f"Menambahkan produk {payload.id_produk} ke supplier {item_id}",request);db.commit()
    except IntegrityError:
        db.rollback();raise HTTPException(409,"Produk sudah terdaftar pada supplier ini") from None
    return {"id_supplier_produk":result}


@router.delete("/suppliers/{item_id}/products/{relation_id}")
def delete_supplier_product(item_id:int,relation_id:int,request:Request,db:Session=Depends(get_db),actor:User=Depends(require_permission("master.update"))):
    row=db.execute(text("SELECT id_supplier_produk FROM supplier_produk WHERE id_supplier=:supplier AND id_supplier_produk=:relation"),{"supplier":item_id,"relation":relation_id}).scalar_one_or_none()
    if not row: raise HTTPException(404,"Produk supplier tidak ditemukan")
    try:
        db.execute(text("DELETE FROM supplier_produk WHERE id_supplier_produk=:id"),{"id":relation_id});write_activity(db,actor,"DELETE","supplier_produk",f"Menghapus produk supplier {relation_id}",request);db.commit()
    except IntegrityError:
        db.rollback();raise HTTPException(409,"Produk supplier sedang digunakan rekomendasi restok") from None
    return {"message":"Produk supplier berhasil dihapus"}
@router.post("/customers",status_code=201)
def create_customer(payload:ContactIn,request:Request,db:Session=Depends(get_db),actor:User=Depends(require_permission("master.update"))): return save_contact(Customer,"id_pelanggan","nama_pelanggan",None,payload,request,db,actor)
@router.put("/customers/{item_id}")
def update_customer(item_id:int,payload:ContactIn,request:Request,db:Session=Depends(get_db),actor:User=Depends(require_permission("master.update"))): return save_contact(Customer,"id_pelanggan","nama_pelanggan",item_id,payload,request,db,actor)
@router.delete("/customers/{item_id}")
def delete_customer(item_id:int,request:Request,db:Session=Depends(get_db),actor:User=Depends(require_permission("master.update"))):
    item=db.get(Customer,item_id)
    if not item: raise HTTPException(404,"Pelanggan tidak ditemukan")
    return soft_delete(item,actor,"pelanggan",item.nama_pelanggan,request,db)


@router.get("/warehouses")
def warehouses(db:Session=Depends(get_db),_:User=Depends(require_permission("master.read"))):
    return db.execute(text("""SELECT g.id_gudang,g.nama_gudang,g.alamat,g.keterangan,count(DISTINCT p.id_perangkat) FILTER (WHERE p.deleted_at IS NULL) jumlah_perangkat,count(DISTINCT s.id_sensor) FILTER (WHERE s.is_aktif AND s.deleted_at IS NULL) sensor_aktif,(SELECT count(DISTINCT ps.id_produk) FROM pergerakan_stok ps WHERE ps.id_gudang=g.id_gudang) total_produk,(SELECT COALESCE(SUM(CASE WHEN ps.jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK') THEN ps.jumlah ELSE -ps.jumlah END),0) FROM pergerakan_stok ps WHERE ps.id_gudang=g.id_gudang) total_stok FROM gudang g LEFT JOIN perangkat_iot p ON p.id_gudang=g.id_gudang LEFT JOIN sensor s ON s.id_perangkat=p.id_perangkat WHERE g.deleted_at IS NULL GROUP BY g.id_gudang ORDER BY g.nama_gudang""")).mappings().all()
@router.get("/warehouses/counts")
def warehouse_counts(db: Session = Depends(get_db), _: User = Depends(require_permission("master.read"))): return resource_counts(Warehouse, db)
@router.get("/warehouses/deleted")
def deleted_warehouses(search: str = "", page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), db: Session = Depends(get_db), _: User = Depends(require_permission("warehouses.deleted.read"))):
    return deleted_page(Warehouse, "id_gudang", "nama_gudang", search, page, page_size, db, lambda row: {"id_gudang": row.id_gudang, "nama_gudang": row.nama_gudang, "alamat": row.alamat, "keterangan": row.keterangan})
@router.post("/warehouses/{item_id}/restore")
def restore_warehouse(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("warehouses.deleted.restore"))):
    item = db.get(Warehouse, item_id); return restore(item, actor, "gudang", item.nama_gudang, request, db) if item else (_ for _ in ()).throw(HTTPException(404, "Gudang tidak ditemukan"))
@router.delete("/warehouses/{item_id}/permanent")
def permanent_warehouse(item_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("warehouses.deleted.delete"))):
    item = db.get(Warehouse, item_id); return permanent_delete(item, actor, "gudang", item.nama_gudang, request, db) if item else (_ for _ in ()).throw(HTTPException(404, "Gudang tidak ditemukan"))
@router.post("/warehouses",status_code=201)
def create_warehouse(payload:WarehouseIn,request:Request,db:Session=Depends(get_db),actor:User=Depends(require_permission("master.update"))):
    item=Warehouse(**payload.model_dump());db.add(item);write_activity(db,actor,"CREATE","gudang",f"Menambah gudang {item.nama_gudang}",request);db.commit();return {"id_gudang":item.id_gudang}
@router.put("/warehouses/{item_id}")
def update_warehouse(item_id:int,payload:WarehouseIn,request:Request,db:Session=Depends(get_db),actor:User=Depends(require_permission("master.update"))):
    item=db.get(Warehouse,item_id)
    if not item or item.deleted_at is not None:raise HTTPException(404,"Gudang tidak ditemukan")
    for key,value in payload.model_dump().items():setattr(item,key,value)
    write_activity(db,actor,"UPDATE","gudang",f"Memperbarui gudang {item.nama_gudang}",request);db.commit();return {"message":"Gudang berhasil diperbarui"}
@router.delete("/warehouses/{item_id}")
def delete_warehouse(item_id:int,request:Request,db:Session=Depends(get_db),actor:User=Depends(require_permission("master.update"))):
    item=db.get(Warehouse,item_id)
    if not item: raise HTTPException(404,"Gudang tidak ditemukan")
    return soft_delete(item,actor,"gudang",item.nama_gudang,request,db)
