from app.routers.listing import validate_date_range
from datetime import datetime, timezone
from math import ceil

from fastapi import APIRouter, Depends, HTTPException, Query, Request
from sqlalchemy import text
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models import User
from app.routers.dependencies import ensure_permission, get_current_user, require_permission
from app.routers.helpers import write_activity
from app.schemas.iot import AlertStatusIn, DeviceIn, SensorIn, ThresholdIn


router = APIRouter(prefix="/iot", tags=["IoT administration"])


def page_result(rows, total: int, page: int, page_size: int) -> dict:
    return {
        "items": rows,
        "page": page,
        "page_size": page_size,
        "total": total,
        "total_pages": ceil(total / page_size) if total else 0,
    }


def commit_conflict(db: Session, message: str) -> None:
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(409, message) from None


@router.get("/devices/counts")
def device_counts(
    db: Session = Depends(get_db),
    _: User = Depends(require_permission("iot.read")),
):
    return db.execute(
        text(
            """
            SELECT count(*) FILTER (WHERE deleted_at IS NULL) active_count,
                   count(*) FILTER (WHERE deleted_at IS NOT NULL) deleted_count,
                   count(*) FILTER (WHERE deleted_at IS NULL AND status='ONLINE') online_count,
                   count(*) FILTER (WHERE deleted_at IS NULL AND status<>'ONLINE') offline_count
            FROM perangkat_iot
            """
        )
    ).mappings().one()


@router.get("/devices")
def devices(
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    search: str = "",
    status: str | None = None,
    warehouse_id: int | None = None,
    deleted: bool = False,
    db: Session = Depends(get_db),
    actor: User = Depends(get_current_user),
):
    ensure_permission(actor, "iot.devices.deleted.read" if deleted else "iot.read")
    conditions = ["d.deleted_at IS NOT NULL" if deleted else "d.deleted_at IS NULL"]
    params: dict = {"limit": page_size, "offset": (page - 1) * page_size}
    if search:
        conditions.append(
            "(d.kode_perangkat ILIKE :search OR d.nama_perangkat ILIKE :search OR d.tipe_perangkat ILIKE :search)"
        )
        params["search"] = f"%{search}%"
    if status:
        conditions.append("d.status=:status")
        params["status"] = status
    if warehouse_id:
        conditions.append("d.id_gudang=:warehouse")
        params["warehouse"] = warehouse_id
    where = " AND ".join(conditions)
    joins = """
        FROM perangkat_iot d JOIN gudang g ON g.id_gudang=d.id_gudang
        LEFT JOIN sensor s ON s.id_perangkat=d.id_perangkat AND s.deleted_at IS NULL
        LEFT JOIN pengguna u ON u.id_pengguna=d.deleted_by
    """
    total = db.execute(
        text(f"SELECT count(DISTINCT d.id_perangkat) {joins} WHERE {where}"), params
    ).scalar_one()
    rows = db.execute(
        text(
            f"""
            SELECT d.id_perangkat,d.id_gudang,d.kode_perangkat,d.nama_perangkat,
                   d.tipe_perangkat,d.status,d.waktu_terakhir_online,
                   d.heartbeat_terakhir,d.firmware_version,d.alasan_boot,d.status_sensor,
                   g.nama_gudang,
                   count(s.id_sensor) jumlah_sensor,d.deleted_at,
                   COALESCE(u.nama,'Sistem') deleted_by
            {joins} WHERE {where}
            GROUP BY d.id_perangkat,g.id_gudang,u.id_pengguna
            ORDER BY COALESCE(d.deleted_at,d.waktu_terakhir_online) DESC NULLS LAST,
                     d.nama_perangkat
            LIMIT :limit OFFSET :offset
            """
        ),
        params,
    ).mappings().all()
    return page_result(rows, total, page, page_size)


@router.get("/devices/{item_id}")
def device_detail(
    item_id: int,
    db: Session = Depends(get_db),
    _: User = Depends(require_permission("iot.read")),
):
    row = db.execute(
        text(
            """
            SELECT d.*,g.nama_gudang,count(s.id_sensor) jumlah_sensor
            FROM perangkat_iot d JOIN gudang g ON g.id_gudang=d.id_gudang
            LEFT JOIN sensor s ON s.id_perangkat=d.id_perangkat AND s.deleted_at IS NULL
            WHERE d.id_perangkat=:id
            GROUP BY d.id_perangkat,g.id_gudang
            """
        ),
        {"id": item_id},
    ).mappings().first()
    if not row:
        raise HTTPException(404, "Perangkat tidak ditemukan")
    return row


@router.post("/devices", status_code=201)
def create_device(
    payload: DeviceIn,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.update")),
):
    if not db.execute(
        text("SELECT 1 FROM gudang WHERE id_gudang=:id AND deleted_at IS NULL"),
        {"id": payload.id_gudang},
    ).first():
        raise HTTPException(400, "Gudang tidak valid")
    item_id = db.execute(
        text(
            """
            INSERT INTO perangkat_iot
              (id_gudang,kode_perangkat,nama_perangkat,tipe_perangkat,status)
            VALUES (:warehouse,:code,:name,:kind,:status)
            RETURNING id_perangkat
            """
        ),
        {
            "warehouse": payload.id_gudang,
            "code": payload.kode_perangkat.strip().upper(),
            "name": payload.nama_perangkat.strip(),
            "kind": payload.tipe_perangkat,
            "status": "NONAKTIF" if payload.status == "NONAKTIF" else "OFFLINE",
        },
    ).scalar_one()
    write_activity(
        db,
        actor,
        "CREATE",
        "perangkat_iot",
        f"Menambah perangkat {payload.kode_perangkat.strip().upper()}",
        request,
    )
    commit_conflict(db, "Kode perangkat sudah digunakan")
    return {"id_perangkat": item_id}


@router.put("/devices/{item_id}")
def update_device(
    item_id: int,
    payload: DeviceIn,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.update")),
):
    item = db.execute(
        text(
            "SELECT kode_perangkat FROM perangkat_iot WHERE id_perangkat=:id AND deleted_at IS NULL FOR UPDATE"
        ),
        {"id": item_id},
    ).scalar_one_or_none()
    if not item:
        raise HTTPException(404, "Perangkat tidak ditemukan")
    if not db.execute(
        text("SELECT 1 FROM gudang WHERE id_gudang=:id AND deleted_at IS NULL"),
        {"id": payload.id_gudang},
    ).first():
        raise HTTPException(400, "Gudang tidak valid")
    db.execute(
        text(
            """
            UPDATE perangkat_iot SET id_gudang=:warehouse,kode_perangkat=CAST(:code AS varchar),
              nama_perangkat=:name,tipe_perangkat=:kind,
              status=CASE WHEN :status='NONAKTIF' THEN 'NONAKTIF'
                          WHEN status='NONAKTIF' OR kode_perangkat<>CAST(:code AS varchar) THEN 'OFFLINE'
                          ELSE status END
            WHERE id_perangkat=:id
            """
        ),
        {
            "warehouse": payload.id_gudang,
            "code": payload.kode_perangkat.strip().upper(),
            "name": payload.nama_perangkat.strip(),
            "kind": payload.tipe_perangkat,
            "status": payload.status,
            "id": item_id,
        },
    )
    write_activity(
        db,
        actor,
        "UPDATE",
        "perangkat_iot",
        f"Memperbarui perangkat {item}",
        request,
    )
    commit_conflict(db, "Kode perangkat sudah digunakan")
    return {"message": "Perangkat berhasil diperbarui"}


@router.delete("/devices/{item_id}")
def delete_device(
    item_id: int,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.update")),
):
    item = db.execute(
        text(
            "SELECT kode_perangkat FROM perangkat_iot WHERE id_perangkat=:id AND deleted_at IS NULL FOR UPDATE"
        ),
        {"id": item_id},
    ).scalar_one_or_none()
    if not item:
        raise HTTPException(404, "Perangkat aktif tidak ditemukan")
    db.execute(
        text(
            "UPDATE perangkat_iot SET deleted_at=now(),deleted_by=:user WHERE id_perangkat=:id"
        ),
        {"user": actor.id_pengguna, "id": item_id},
    )
    write_activity(
        db, actor, "DELETE", "perangkat_iot", f"Menghapus perangkat {item}", request
    )
    db.commit()
    return {"message": "Perangkat dipindahkan ke tab Dihapus"}


@router.post("/devices/{item_id}/restore")
def restore_device(
    item_id: int,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.devices.deleted.restore")),
):
    item = db.execute(
        text(
            "SELECT kode_perangkat FROM perangkat_iot WHERE id_perangkat=:id AND deleted_at IS NOT NULL FOR UPDATE"
        ),
        {"id": item_id},
    ).scalar_one_or_none()
    if not item:
        raise HTTPException(404, "Perangkat terhapus tidak ditemukan")
    db.execute(
        text(
            "UPDATE perangkat_iot SET deleted_at=NULL,deleted_by=NULL,status=CASE WHEN status='NONAKTIF' THEN 'NONAKTIF' ELSE 'OFFLINE' END WHERE id_perangkat=:id"
        ),
        {"id": item_id},
    )
    write_activity(
        db, actor, "RESTORE", "perangkat_iot", f"Memulihkan perangkat {item}", request
    )
    commit_conflict(db, "Kode perangkat aktif sudah digunakan")
    return {"message": "Perangkat berhasil dipulihkan"}


@router.delete("/devices/{item_id}/permanent")
def permanent_device(
    item_id: int,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.devices.deleted.delete")),
):
    item = db.execute(
        text(
            "SELECT kode_perangkat FROM perangkat_iot WHERE id_perangkat=:id AND deleted_at IS NOT NULL"
        ),
        {"id": item_id},
    ).scalar_one_or_none()
    if not item:
        raise HTTPException(404, "Perangkat terhapus tidak ditemukan")
    try:
        db.execute(
            text("DELETE FROM perangkat_iot WHERE id_perangkat=:id"),
            {"id": item_id},
        )
        write_activity(
            db,
            actor,
            "DELETE_PERMANENT",
            "perangkat_iot",
            f"Menghapus permanen perangkat {item}",
            request,
        )
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            409, "Perangkat masih memiliki sensor dan tidak dapat dihapus permanen"
        ) from None
    return {"message": "Perangkat berhasil dihapus permanen"}


@router.get("/sensor-types")
def sensor_types(
    db: Session = Depends(get_db),
    _: User = Depends(require_permission("iot.read")),
):
    return db.execute(
        text(
            "SELECT id_jenis_sensor,nama_jenis,satuan_ukur FROM jenis_sensor ORDER BY nama_jenis"
        )
    ).mappings().all()


@router.get("/sensors/counts")
def sensor_counts(
    db: Session = Depends(get_db),
    _: User = Depends(require_permission("iot.read")),
):
    return db.execute(
        text(
            """
            SELECT count(*) FILTER (WHERE deleted_at IS NULL) active_count,
                   count(*) FILTER (WHERE deleted_at IS NOT NULL) deleted_count
            FROM sensor
            """
        )
    ).mappings().one()


@router.get("/sensors")
def sensors(
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    search: str = "",
    device_id: int | None = None,
    type_id: int | None = None,
    active: bool | None = None,
    deleted: bool = False,
    db: Session = Depends(get_db),
    actor: User = Depends(get_current_user),
):
    ensure_permission(actor, "iot.sensors.deleted.read" if deleted else "iot.read")
    conditions = ["s.deleted_at IS NOT NULL" if deleted else "s.deleted_at IS NULL"]
    params: dict = {"limit": page_size, "offset": (page - 1) * page_size}
    if search:
        conditions.append(
            "(s.kode_sensor ILIKE :search OR s.nama_sensor ILIKE :search OR d.kode_perangkat ILIKE :search)"
        )
        params["search"] = f"%{search}%"
    if device_id:
        conditions.append("s.id_perangkat=:device")
        params["device"] = device_id
    if type_id:
        conditions.append("s.id_jenis_sensor=:kind")
        params["kind"] = type_id
    if active is not None:
        conditions.append("s.is_aktif=:active")
        params["active"] = active
    where = " AND ".join(conditions)
    joins = """
      FROM sensor s JOIN perangkat_iot d ON d.id_perangkat=s.id_perangkat
      JOIN gudang g ON g.id_gudang=d.id_gudang
      JOIN jenis_sensor j ON j.id_jenis_sensor=s.id_jenis_sensor
      LEFT JOIN produk p ON p.id_produk=s.id_produk
      LEFT JOIN pengguna u ON u.id_pengguna=s.deleted_by
    """
    total = db.execute(text(f"SELECT count(*) {joins} WHERE {where}"), params).scalar_one()
    rows = db.execute(
        text(
            f"""
            SELECT s.id_sensor,s.id_perangkat,s.id_jenis_sensor,s.id_produk,
              s.kode_sensor,COALESCE(s.nama_sensor,s.kode_sensor) nama_sensor,
              s.is_aktif,d.kode_perangkat,d.nama_perangkat,g.nama_gudang,
              j.nama_jenis,j.satuan_ukur,p.kode_produk,p.nama_produk,
              s.calibrated_at,s.calibration_factor,
              s.calibration_reference,s.calibration_operator,
              s.deleted_at,COALESCE(u.nama,'Sistem') deleted_by
            {joins} WHERE {where}
            ORDER BY COALESCE(s.deleted_at,now()) DESC,s.nama_sensor
            LIMIT :limit OFFSET :offset
            """
        ),
        params,
    ).mappings().all()
    return page_result(rows, total, page, page_size)


@router.post("/sensors", status_code=201)
def create_sensor(
    payload: SensorIn,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.update")),
):
    if not db.execute(
        text(
            "SELECT 1 FROM perangkat_iot WHERE id_perangkat=:id AND deleted_at IS NULL"
        ),
        {"id": payload.id_perangkat},
    ).first():
        raise HTTPException(400, "Perangkat tidak valid")
    if not db.execute(
        text("SELECT 1 FROM jenis_sensor WHERE id_jenis_sensor=:id"),
        {"id": payload.id_jenis_sensor},
    ).first():
        raise HTTPException(400, "Jenis sensor tidak valid")
    if payload.id_produk and not db.execute(
        text(
            "SELECT 1 FROM produk WHERE id_produk=:id AND is_aktif AND deleted_at IS NULL"
        ),
        {"id": payload.id_produk},
    ).first():
        raise HTTPException(400, "Produk tidak valid")
    item_id = db.execute(
        text(
            """
            INSERT INTO sensor
              (id_perangkat,id_jenis_sensor,id_produk,kode_sensor,nama_sensor,is_aktif)
            VALUES (:device,:kind,:product,:code,:name,:active)
            RETURNING id_sensor
            """
        ),
        {
            "device": payload.id_perangkat,
            "kind": payload.id_jenis_sensor,
            "product": payload.id_produk,
            "code": payload.kode_sensor.strip().upper(),
            "name": payload.nama_sensor,
            "active": payload.is_aktif,
        },
    ).scalar_one()
    write_activity(
        db,
        actor,
        "CREATE",
        "sensor",
        f"Menambah sensor {payload.kode_sensor.strip().upper()}",
        request,
    )
    commit_conflict(db, "Kode sensor sudah digunakan")
    return {"id_sensor": item_id}


@router.put("/sensors/{item_id}")
def update_sensor(
    item_id: int,
    payload: SensorIn,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.update")),
):
    item = db.execute(
        text(
            "SELECT kode_sensor FROM sensor WHERE id_sensor=:id AND deleted_at IS NULL FOR UPDATE"
        ),
        {"id": item_id},
    ).scalar_one_or_none()
    if not item:
        raise HTTPException(404, "Sensor tidak ditemukan")
    if not db.execute(
        text(
            "SELECT 1 FROM perangkat_iot WHERE id_perangkat=:id AND deleted_at IS NULL"
        ),
        {"id": payload.id_perangkat},
    ).first():
        raise HTTPException(400, "Perangkat tidak valid")
    if not db.execute(
        text("SELECT 1 FROM jenis_sensor WHERE id_jenis_sensor=:id"),
        {"id": payload.id_jenis_sensor},
    ).first():
        raise HTTPException(400, "Jenis sensor tidak valid")
    if payload.id_produk and not db.execute(
        text(
            "SELECT 1 FROM produk WHERE id_produk=:id AND is_aktif AND deleted_at IS NULL"
        ),
        {"id": payload.id_produk},
    ).first():
        raise HTTPException(400, "Produk tidak valid")
    db.execute(
        text(
            """
            UPDATE sensor SET id_perangkat=:device,id_jenis_sensor=:kind,
              id_produk=:product,kode_sensor=:code,nama_sensor=:name,is_aktif=:active
            WHERE id_sensor=:id
            """
        ),
        {
            "device": payload.id_perangkat,
            "kind": payload.id_jenis_sensor,
            "product": payload.id_produk,
            "code": payload.kode_sensor.strip().upper(),
            "name": payload.nama_sensor,
            "active": payload.is_aktif,
            "id": item_id,
        },
    )
    write_activity(db, actor, "UPDATE", "sensor", f"Memperbarui sensor {item}", request)
    commit_conflict(db, "Kode sensor sudah digunakan")
    return {"message": "Sensor berhasil diperbarui"}


@router.delete("/sensors/{item_id}")
def delete_sensor(
    item_id: int,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.update")),
):
    item = db.execute(
        text(
            "SELECT kode_sensor FROM sensor WHERE id_sensor=:id AND deleted_at IS NULL FOR UPDATE"
        ),
        {"id": item_id},
    ).scalar_one_or_none()
    if not item:
        raise HTTPException(404, "Sensor aktif tidak ditemukan")
    db.execute(
        text("UPDATE sensor SET deleted_at=now(),deleted_by=:user WHERE id_sensor=:id"),
        {"user": actor.id_pengguna, "id": item_id},
    )
    write_activity(db, actor, "DELETE", "sensor", f"Menghapus sensor {item}", request)
    db.commit()
    return {"message": "Sensor dipindahkan ke tab Dihapus"}


@router.post("/sensors/{item_id}/restore")
def restore_sensor(
    item_id: int,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.sensors.deleted.restore")),
):
    item = db.execute(
        text(
            "SELECT kode_sensor FROM sensor WHERE id_sensor=:id AND deleted_at IS NOT NULL FOR UPDATE"
        ),
        {"id": item_id},
    ).scalar_one_or_none()
    if not item:
        raise HTTPException(404, "Sensor terhapus tidak ditemukan")
    db.execute(
        text("UPDATE sensor SET deleted_at=NULL,deleted_by=NULL WHERE id_sensor=:id"),
        {"id": item_id},
    )
    write_activity(db, actor, "RESTORE", "sensor", f"Memulihkan sensor {item}", request)
    commit_conflict(db, "Kode sensor aktif sudah digunakan")
    return {"message": "Sensor berhasil dipulihkan"}


@router.delete("/sensors/{item_id}/permanent")
def permanent_sensor(
    item_id: int,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.sensors.deleted.delete")),
):
    item = db.execute(
        text(
            "SELECT kode_sensor FROM sensor WHERE id_sensor=:id AND deleted_at IS NOT NULL"
        ),
        {"id": item_id},
    ).scalar_one_or_none()
    if not item:
        raise HTTPException(404, "Sensor terhapus tidak ditemukan")
    try:
        db.execute(text("DELETE FROM sensor WHERE id_sensor=:id"), {"id": item_id})
        write_activity(
            db,
            actor,
            "DELETE_PERMANENT",
            "sensor",
            f"Menghapus permanen sensor {item}",
            request,
        )
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(409, "Sensor masih memiliki pembacaan atau ambang") from None
    return {"message": "Sensor berhasil dihapus permanen"}


@router.get("/thresholds")
def thresholds(
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    search: str = "",
    sensor_id: int | None = None,
    deleted: bool = False,
    db: Session = Depends(get_db),
    actor: User = Depends(get_current_user),
):
    ensure_permission(actor, "iot.thresholds.deleted.read" if deleted else "iot.read")
    conditions = ["a.deleted_at IS NOT NULL" if deleted else "a.deleted_at IS NULL"]
    params: dict = {"limit": page_size, "offset": (page - 1) * page_size}
    if search:
        conditions.append("(s.kode_sensor ILIKE :search OR s.nama_sensor ILIKE :search)")
        params["search"] = f"%{search}%"
    if sensor_id:
        conditions.append("a.id_sensor=:sensor")
        params["sensor"] = sensor_id
    where = " AND ".join(conditions)
    joins = """
      FROM ambang_sensor a JOIN sensor s ON s.id_sensor=a.id_sensor
      JOIN jenis_sensor j ON j.id_jenis_sensor=s.id_jenis_sensor
      JOIN perangkat_iot d ON d.id_perangkat=s.id_perangkat
      JOIN gudang g ON g.id_gudang=d.id_gudang
      LEFT JOIN pengguna u ON u.id_pengguna=a.deleted_by
    """
    total = db.execute(text(f"SELECT count(*) {joins} WHERE {where}"), params).scalar_one()
    rows = db.execute(
        text(
            f"""
            SELECT a.id_ambang,a.id_sensor,a.nilai_minimum,a.nilai_maksimum,
              a.berlaku_mulai,a.berlaku_sampai,s.kode_sensor,
              COALESCE(s.nama_sensor,s.kode_sensor) nama_sensor,j.satuan_ukur,
              d.kode_perangkat,g.nama_gudang,a.deleted_at,
              COALESCE(u.nama,'Sistem') deleted_by
            {joins} WHERE {where}
            ORDER BY a.berlaku_mulai DESC,a.id_ambang DESC
            LIMIT :limit OFFSET :offset
            """
        ),
        params,
    ).mappings().all()
    return page_result(rows, total, page, page_size)


@router.get("/thresholds/counts")
def threshold_counts(
    db: Session = Depends(get_db),
    _: User = Depends(require_permission("iot.read")),
):
    return db.execute(
        text(
            """
            SELECT count(*) FILTER (WHERE deleted_at IS NULL) active_count,
                   count(*) FILTER (WHERE deleted_at IS NOT NULL) deleted_count
            FROM ambang_sensor
            """
        )
    ).mappings().one()


@router.post("/thresholds", status_code=201)
def create_threshold(
    payload: ThresholdIn,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.update")),
):
    sensor = db.execute(
        text("SELECT kode_sensor FROM sensor WHERE id_sensor=:id AND deleted_at IS NULL"),
        {"id": payload.id_sensor},
    ).scalar_one_or_none()
    if not sensor:
        raise HTTPException(400, "Sensor tidak valid")
    item_id = db.execute(
        text(
            """
            INSERT INTO ambang_sensor
              (id_sensor,nilai_minimum,nilai_maksimum,berlaku_mulai,berlaku_sampai)
            VALUES (:sensor,:minimum,:maximum,COALESCE(:start,now()),:end)
            RETURNING id_ambang
            """
        ),
        {
            "sensor": payload.id_sensor,
            "minimum": payload.nilai_minimum,
            "maximum": payload.nilai_maksimum,
            "start": payload.berlaku_mulai,
            "end": payload.berlaku_sampai,
        },
    ).scalar_one()
    write_activity(
        db, actor, "CREATE", "ambang_sensor", f"Menambah ambang {sensor}", request
    )
    db.commit()
    return {"id_ambang": item_id}


@router.put("/thresholds/{item_id}")
def update_threshold(
    item_id: int,
    payload: ThresholdIn,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.update")),
):
    if not db.execute(
        text(
            "SELECT 1 FROM ambang_sensor WHERE id_ambang=:id AND deleted_at IS NULL FOR UPDATE"
        ),
        {"id": item_id},
    ).first():
        raise HTTPException(404, "Ambang sensor tidak ditemukan")
    db.execute(
        text(
            """
            UPDATE ambang_sensor SET id_sensor=:sensor,nilai_minimum=:minimum,
              nilai_maksimum=:maximum,berlaku_mulai=COALESCE(:start,berlaku_mulai),
              berlaku_sampai=:end WHERE id_ambang=:id
            """
        ),
        {
            "sensor": payload.id_sensor,
            "minimum": payload.nilai_minimum,
            "maximum": payload.nilai_maksimum,
            "start": payload.berlaku_mulai,
            "end": payload.berlaku_sampai,
            "id": item_id,
        },
    )
    write_activity(
        db, actor, "UPDATE", "ambang_sensor", f"Memperbarui ambang {item_id}", request
    )
    db.commit()
    return {"message": "Ambang sensor berhasil diperbarui"}


@router.delete("/thresholds/{item_id}")
def delete_threshold(
    item_id: int,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.update")),
):
    if not db.execute(
        text(
            "SELECT 1 FROM ambang_sensor WHERE id_ambang=:id AND deleted_at IS NULL FOR UPDATE"
        ),
        {"id": item_id},
    ).first():
        raise HTTPException(404, "Ambang sensor tidak ditemukan")
    db.execute(
        text(
            "UPDATE ambang_sensor SET deleted_at=now(),deleted_by=:user WHERE id_ambang=:id"
        ),
        {"user": actor.id_pengguna, "id": item_id},
    )
    write_activity(
        db, actor, "DELETE", "ambang_sensor", f"Menghapus ambang {item_id}", request
    )
    db.commit()
    return {"message": "Ambang sensor dipindahkan ke tab Dihapus"}


@router.post("/thresholds/{item_id}/restore")
def restore_threshold(
    item_id: int,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.thresholds.deleted.restore")),
):
    if not db.execute(
        text(
            "SELECT 1 FROM ambang_sensor WHERE id_ambang=:id AND deleted_at IS NOT NULL FOR UPDATE"
        ),
        {"id": item_id},
    ).first():
        raise HTTPException(404, "Ambang terhapus tidak ditemukan")
    db.execute(
        text(
            "UPDATE ambang_sensor SET deleted_at=NULL,deleted_by=NULL WHERE id_ambang=:id"
        ),
        {"id": item_id},
    )
    write_activity(
        db, actor, "RESTORE", "ambang_sensor", f"Memulihkan ambang {item_id}", request
    )
    db.commit()
    return {"message": "Ambang sensor berhasil dipulihkan"}


@router.delete("/thresholds/{item_id}/permanent")
def permanent_threshold(
    item_id: int,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.thresholds.deleted.delete")),
):
    if not db.execute(
        text(
            "SELECT 1 FROM ambang_sensor WHERE id_ambang=:id AND deleted_at IS NOT NULL"
        ),
        {"id": item_id},
    ).first():
        raise HTTPException(404, "Ambang terhapus tidak ditemukan")
    db.execute(text("DELETE FROM ambang_sensor WHERE id_ambang=:id"), {"id": item_id})
    write_activity(
        db,
        actor,
        "DELETE_PERMANENT",
        "ambang_sensor",
        f"Menghapus permanen ambang {item_id}",
        request,
    )
    db.commit()
    return {"message": "Ambang sensor berhasil dihapus permanen"}


@router.get("/alerts")
def alerts(
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    search: str = "",
    status: str | None = None,
    warehouse_id: int | None = None,
    date_from: datetime | None = None,
    date_to: datetime | None = None,
    db: Session = Depends(get_db),
    _: User = Depends(require_permission("iot.read")),
):
    validate_date_range(date_from, date_to)
    conditions = ["1=1"]
    params: dict = {"limit": page_size, "offset": (page - 1) * page_size}
    if search:
        conditions.append(
            "(s.kode_sensor ILIKE :search OR s.nama_sensor ILIKE :search OR a.pesan ILIKE :search)"
        )
        params["search"] = f"%{search}%"
    if status:
        conditions.append("a.status=:status")
        params["status"] = status
    if warehouse_id:
        conditions.append("g.id_gudang=:warehouse")
        params["warehouse"] = warehouse_id
    if date_from:
        conditions.append("a.waktu_peringatan>=:date_from")
        params["date_from"] = date_from
    if date_to:
        conditions.append("a.waktu_peringatan<=:date_to")
        params["date_to"] = date_to
    where = " AND ".join(conditions)
    joins = """
      FROM peringatan_sensor a JOIN sensor s ON s.id_sensor=a.id_sensor
      JOIN jenis_sensor j ON j.id_jenis_sensor=s.id_jenis_sensor
      JOIN perangkat_iot d ON d.id_perangkat=s.id_perangkat
      JOIN gudang g ON g.id_gudang=d.id_gudang
      LEFT JOIN pengguna u ON u.id_pengguna=a.ditangani_oleh
    """
    total = db.execute(text(f"SELECT count(*) {joins} WHERE {where}"), params).scalar_one()
    rows = db.execute(
        text(
            f"""
            SELECT a.id_peringatan,a.waktu_peringatan,a.nilai,a.nilai_minimum,
              a.nilai_maksimum,a.jenis_peringatan,a.pesan,a.status,a.catatan,
              a.ditangani_pada,u.nama ditangani_oleh,s.id_sensor,s.kode_sensor,
              COALESCE(s.nama_sensor,s.kode_sensor) nama_sensor,j.satuan_ukur,
              d.kode_perangkat,d.nama_perangkat,g.id_gudang,g.nama_gudang
            {joins} WHERE {where}
            ORDER BY a.waktu_peringatan DESC,a.id_peringatan DESC
            LIMIT :limit OFFSET :offset
            """
        ),
        params,
    ).mappings().all()
    return page_result(rows, total, page, page_size)


@router.put("/alerts/{item_id}/status")
def update_alert_status(
    item_id: int,
    payload: AlertStatusIn,
    request: Request,
    db: Session = Depends(get_db),
    actor: User = Depends(require_permission("iot.update")),
):
    alert = db.execute(
        text(
            "SELECT id_peringatan FROM peringatan_sensor WHERE id_peringatan=:id FOR UPDATE"
        ),
        {"id": item_id},
    ).first()
    if not alert:
        raise HTTPException(404, "Peringatan tidak ditemukan")
    db.execute(
        text(
            """
            UPDATE peringatan_sensor SET status=:status,catatan=:note,
              ditangani_oleh=CASE WHEN :status='BARU' THEN NULL ELSE :user END,
              ditangani_pada=CASE WHEN :status='BARU' THEN NULL ELSE now() END
            WHERE id_peringatan=:id
            """
        ),
        {
            "status": payload.status,
            "note": payload.catatan,
            "user": actor.id_pengguna,
            "id": item_id,
        },
    )
    write_activity(
        db,
        actor,
        "UPDATE_STATUS",
        "peringatan_sensor",
        f"Mengubah status peringatan {item_id} menjadi {payload.status}",
        request,
    )
    db.commit()
    return {"message": "Status peringatan berhasil diperbarui"}
