from decimal import Decimal, InvalidOperation
from urllib.parse import unquote

from fastapi import Request
from sqlalchemy.orm import Session

from app.models import ActivityLog, SystemSetting, User


def write_activity(db: Session, user: User | None, action: str, entity: str, detail: str, request: Request) -> None:
    location_setting = db.get(SystemSetting, "security_location_audit")
    capture_location = location_setting is None or location_setting.nilai == "true"
    latitude = _coordinate(request.headers.get("x-location-latitude"), Decimal("-90"), Decimal("90")) if capture_location else None
    longitude = _coordinate(request.headers.get("x-location-longitude"), Decimal("-180"), Decimal("180")) if capture_location else None
    captured_input = request.headers.get("x-activity-input")
    if captured_input:
        detail = f"{detail} · Input: {unquote(captured_input)[:1200]}"
    db.add(ActivityLog(
        id_pengguna=user.id_pengguna if user else None,
        aksi=action,
        entitas=entity,
        detail=detail,
        alamat_ip=request.client.host if request.client else None,
        latitude=latitude,
        longitude=longitude,
    ))


def validate_password_policy(db: Session, password: str) -> None:
    setting = db.get(SystemSetting, "security_min_password_length")
    try:
        minimum = min(32, max(8, int(setting.nilai))) if setting else 8
    except ValueError:
        minimum = 8
    if len(password) < minimum:
        from fastapi import HTTPException

        raise HTTPException(status_code=422, detail=f"Password minimal {minimum} karakter")


def _coordinate(value: str | None, minimum: Decimal, maximum: Decimal) -> Decimal | None:
    if value is None:
        return None
    try:
        parsed = Decimal(value)
    except InvalidOperation:
        return None
    return parsed if minimum <= parsed <= maximum else None
