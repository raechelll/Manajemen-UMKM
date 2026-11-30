from datetime import datetime, timezone
from socket import create_connection
from time import perf_counter

from pathlib import Path
from uuid import uuid4

from fastapi import APIRouter, Depends, File, HTTPException, Request, UploadFile
from sqlalchemy import select, text
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import get_db
from app.models import SystemSetting, User
from app.routers.dependencies import require_permission
from app.routers.helpers import write_activity
from app.schemas.common import SettingsIn

router = APIRouter(prefix="/settings", tags=["Settings"])

DEFAULTS = {
    "site_name": "Sistem Manajemen Rantai Pasok UMKM",
    "site_short_name": "SIMPAS UMKM",
    "site_tagline": "Kendali stok, sensor, dan keputusan usaha dalam satu sistem.",
    "support_email": "admin@iotumkm.local",
    "timezone": "Asia/Jakarta",
    "manager_name": "",
    "company_address": "",
    "contact_phone": "",
    "logo_url": "",
    "favicon_url": "",
    "notification_email_enabled": "true",
    "notification_worker_enabled": "false",
    "notify_low_stock": "true",
    "notify_iot_alerts": "true",
    "daily_digest": "false",
    "security_session_minutes": "480",
    "security_min_password_length": "8",
    "security_location_audit": "true",
    "iot_stock_tolerance_percent": "5",
    "iot_stock_critical_percent": "10",
    "iot_device_offline_minutes": "5",
}

UPLOAD_DIR = Path("/app/uploads")
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)


def read_settings(db: Session) -> dict[str, str]:
    values = DEFAULTS.copy()
    for item in db.scalars(select(SystemSetting)).all():
        values[item.kunci] = item.nilai
    return values


@router.get("")
def get_settings(db: Session = Depends(get_db), _: User = Depends(require_permission("settings.update"))):
    return read_settings(db)


@router.get("/public")
def get_public_settings(db: Session = Depends(get_db)):
    values = read_settings(db)
    return {key: values[key] for key in ("site_name", "site_short_name", "site_tagline", "logo_url", "favicon_url")}


@router.get("/notification-deliveries")
def notification_deliveries(db: Session = Depends(get_db), _: User = Depends(require_permission("settings.update"))):
    values = read_settings(db)
    rows = db.execute(text("""
        SELECT id,category,recipient,status,attempts,error,created_at,sent_at
        FROM notifikasi_email ORDER BY id DESC LIMIT 30
    """)).mappings().all()
    return {
        "smtp_configured": bool(settings.smtp_host),
        "recipient": values["support_email"],
        "enabled": values["notification_worker_enabled"] == "true",
        "items": rows,
    }


@router.post("/assets/{kind}")
async def upload_asset(kind: str, request: Request, file: UploadFile = File(...), db: Session = Depends(get_db), actor: User = Depends(require_permission("settings.update"))):
    if kind not in {"logo", "favicon"}:
        raise HTTPException(status_code=404, detail="Jenis aset tidak ditemukan")
    allowed = {"image/png": ".png", "image/jpeg": ".jpg", "image/webp": ".webp", "image/svg+xml": ".svg", "image/x-icon": ".ico", "image/vnd.microsoft.icon": ".ico"}
    if file.content_type not in allowed:
        raise HTTPException(status_code=400, detail="Gunakan file PNG, JPG, WebP, SVG, atau ICO")
    content = await file.read(2 * 1024 * 1024 + 1)
    if len(content) > 2 * 1024 * 1024:
        raise HTTPException(status_code=400, detail="Ukuran file maksimal 2 MB")
    filename = f"{kind}-{uuid4().hex}{allowed[file.content_type]}"
    (UPLOAD_DIR / filename).write_bytes(content)
    url = f"/uploads/{filename}"
    key = f"{kind}_url"
    setting = db.get(SystemSetting, key)
    if setting:
        setting.nilai = url
    else:
        db.add(SystemSetting(kunci=key, nilai=url))
    write_activity(db, actor, "UPLOAD", "pengaturan_sistem", f"Mengganti {kind} aplikasi", request)
    db.commit()
    return {"url": url}


@router.get("/service-status")
def get_service_status(db: Session = Depends(get_db), _: User = Depends(require_permission("settings.update"))):
    database_started = perf_counter()
    try:
        db.execute(text("SELECT 1"))
        database = {"status": "online", "latency_ms": round((perf_counter() - database_started) * 1000, 1)}
    except SQLAlchemyError:
        database = {"status": "offline", "latency_ms": None}

    mqtt_started = perf_counter()
    try:
        with create_connection((settings.mqtt_host, settings.mqtt_port), timeout=1):
            mqtt = {"status": "connected", "latency_ms": round((perf_counter() - mqtt_started) * 1000, 1)}
    except OSError:
        mqtt = {"status": "disconnected", "latency_ms": None}

    return {
        "database": database,
        "mqtt": mqtt,
        "checked_at": datetime.now(timezone.utc),
    }


@router.put("")
def update_settings(payload: SettingsIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("settings.update"))):
    session_minutes = int(payload.security_session_minutes)
    password_length = int(payload.security_min_password_length)
    if not 15 <= session_minutes <= 1440:
        raise HTTPException(status_code=422, detail="Durasi sesi harus antara 15 dan 1440 menit")
    if not 8 <= password_length <= 32:
        raise HTTPException(status_code=422, detail="Panjang minimum password harus antara 8 dan 32 karakter")
    for key, value in payload.model_dump().items():
        setting = db.get(SystemSetting, key)
        if setting:
            setting.nilai = value
        else:
            db.add(SystemSetting(kunci=key, nilai=value))
    write_activity(db, actor, "UPDATE", "pengaturan_sistem", "Memperbarui identitas dan preferensi aplikasi", request)
    db.commit()
    return read_settings(db)
