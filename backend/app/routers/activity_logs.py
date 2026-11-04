from fastapi import APIRouter, Depends, Request
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from app.core.database import get_db
from app.models import ActivityLog, User
from app.routers.dependencies import get_current_user, require_permission
from app.routers.helpers import write_activity

router = APIRouter(prefix="/activity-logs", tags=["Activity Logs"])


@router.get("")
def list_logs(limit: int = 100, db: Session = Depends(get_db), _: User = Depends(require_permission("logs.read"))):
    rows = db.scalars(select(ActivityLog).options(selectinload(ActivityLog.user)).order_by(ActivityLog.dibuat_pada.desc()).limit(min(limit, 250))).all()
    return [{
        "id_log": row.id_log,
        "actor": row.user.nama if row.user else "Sistem",
        "role": row.user.role.nama_role if row.user and row.user.role else "SYSTEM",
        "aksi": row.aksi,
        "entitas": row.entitas,
        "detail": row.detail,
        "alamat_ip": row.alamat_ip,
        "latitude": row.latitude,
        "longitude": row.longitude,
        "dibuat_pada": row.dibuat_pada,
    } for row in rows]


@router.post("/location", status_code=201)
def record_location(request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("logs.read"))):
    if not request.headers.get("x-location-latitude") or not request.headers.get("x-location-longitude"):
        return {"message": "Lokasi belum tersedia"}
    write_activity(db, actor, "LOCATION_GRANTED", "lokasi", "Izin lokasi browser diberikan", request)
    db.commit()
    return {"message": "Lokasi berhasil direkam"}


@router.post("/page-view", status_code=201)
def record_page_view(payload: dict[str, str], request: Request, db: Session = Depends(get_db), actor: User = Depends(get_current_user)):
    path = str(payload.get("path", ""))[:180]
    if not path.startswith("/"):
        path = "/"
    write_activity(db, actor, "VIEW", "halaman", f"Membuka halaman {path}", request)
    db.commit()
    return {"message": "Aktivitas halaman tercatat"}
