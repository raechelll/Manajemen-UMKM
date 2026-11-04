from datetime import datetime
from math import ceil

from fastapi import APIRouter, Depends, Query
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models import User
from app.routers.dependencies import require_permission

router = APIRouter(prefix="/iot", tags=["IoT monitoring"])


@router.get("/hardware-readiness")
def hardware_readiness(
    db: Session = Depends(get_db),
    _: User = Depends(require_permission("iot.read")),
):
    timeout = db.execute(
        text(
            "SELECT nilai FROM pengaturan_sistem "
            "WHERE kunci='iot_device_offline_minutes'"
        )
    ).scalar_one_or_none() or "5"
    mappings = db.execute(
        text(
            """
            SELECT d.kode_perangkat,d.firmware_version,d.alasan_boot,
                   d.heartbeat_terakhir,d.status_sensor,
                   s.kode_sensor,j.nama_jenis,j.satuan_ukur,
                   s.calibrated_at,s.calibration_factor,
                   s.calibration_reference,s.calibration_operator,
                   g.nama_gudang,p.kode_produk
            FROM sensor s JOIN perangkat_iot d ON d.id_perangkat=s.id_perangkat
            JOIN jenis_sensor j ON j.id_jenis_sensor=s.id_jenis_sensor
            JOIN gudang g ON g.id_gudang=d.id_gudang
            LEFT JOIN produk p ON p.id_produk=s.id_produk
            WHERE s.deleted_at IS NULL AND d.deleted_at IS NULL
            ORDER BY d.kode_perangkat,s.kode_sensor
            """
        )
    ).mappings().all()
    return {
        "topic_pattern": "iotumkm/{device}/{sensor}",
        "heartbeat_topic": "iotumkm/{device}/heartbeat",
        "qos": 1,
        "offline_minutes": int(timeout),
        "registered_mappings": mappings,
    }


@router.get("/provisioning-check/{device_code}")
def provisioning_check(
    device_code: str,
    sensor_codes: list[str] = Query(default=[]),
    db: Session = Depends(get_db),
    _: User = Depends(require_permission("iot.read")),
):
    """Check that firmware topic codes match active database mappings exactly."""
    code = device_code.strip().upper()
    expected = sorted(
        {item.strip().upper() for item in sensor_codes if item.strip()}
    )
    device = db.execute(
        text(
            """
            SELECT id_perangkat,kode_perangkat,nama_perangkat,status,
                   firmware_version,heartbeat_terakhir
            FROM perangkat_iot
            WHERE kode_perangkat=:code AND deleted_at IS NULL
            """
        ),
        {"code": code},
    ).mappings().first()
    if not device:
        return {
            "ready": False,
            "device_code": code,
            "device": None,
            "expected_sensor_codes": expected,
            "registered_sensor_codes": [],
            "missing_sensor_codes": expected,
            "extra_sensor_codes": [],
            "mappings": [],
            "issues": ["DEVICE_NOT_REGISTERED"],
        }

    mappings = db.execute(
        text(
            """
            SELECT s.kode_sensor,s.nama_sensor,s.is_aktif,j.nama_jenis,j.satuan_ukur,
                   p.kode_produk,p.nama_produk,g.nama_gudang,
                   s.calibrated_at,s.calibration_factor,
                   s.calibration_reference,s.calibration_operator
            FROM sensor s
            JOIN jenis_sensor j ON j.id_jenis_sensor=s.id_jenis_sensor
            JOIN perangkat_iot d ON d.id_perangkat=s.id_perangkat
            JOIN gudang g ON g.id_gudang=d.id_gudang
            LEFT JOIN produk p ON p.id_produk=s.id_produk
            WHERE s.id_perangkat=:device AND s.deleted_at IS NULL
            ORDER BY s.kode_sensor
            """
        ),
        {"device": device["id_perangkat"]},
    ).mappings().all()
    active_codes = sorted(row["kode_sensor"] for row in mappings if row["is_aktif"])
    missing = sorted(set(expected) - set(active_codes))
    extra = sorted(set(active_codes) - set(expected)) if expected else []
    issues: list[str] = []
    if device["status"] == "NONAKTIF":
        issues.append("DEVICE_INACTIVE")
    issues.extend(f"SENSOR_NOT_REGISTERED:{item}" for item in missing)
    issues.extend(f"SENSOR_NOT_DECLARED_IN_FIRMWARE:{item}" for item in extra)
    for row in mappings:
        if expected and row["kode_sensor"] not in expected:
            continue
        if not row["is_aktif"]:
            issues.append(f"SENSOR_INACTIVE:{row['kode_sensor']}")
        if "berat" in row["nama_jenis"].lower() or "weight" in row["nama_jenis"].lower():
            if not row["kode_produk"]:
                issues.append(f"WEIGHT_PRODUCT_NOT_MAPPED:{row['kode_sensor']}")
            if not row["calibration_factor"]:
                issues.append(f"WEIGHT_NOT_CALIBRATED:{row['kode_sensor']}")
    return {
        "ready": not issues,
        "device_code": code,
        "device": device,
        "expected_sensor_codes": expected,
        "registered_sensor_codes": active_codes,
        "missing_sensor_codes": missing,
        "extra_sensor_codes": extra,
        "mappings": mappings,
        "issues": issues,
    }


@router.get("/overview")
def overview(warehouse_id: int | None = None, db: Session = Depends(get_db), _: User = Depends(require_permission("iot.read"))):
    warehouse_filter = "AND g.id_gudang=:warehouse" if warehouse_id else ""
    return db.execute(text(f"""
        SELECT s.id_sensor,s.kode_sensor,COALESCE(s.nama_sensor,s.kode_sensor) nama_sensor,s.id_produk,
               j.nama_jenis,j.satuan_ukur,d.id_perangkat,d.kode_perangkat,d.nama_perangkat,d.status status_perangkat,
               g.id_gudang,g.nama_gudang,r.nilai,r.nilai_raw,r.waktu_baca,r.waktu_diterima,
               r.sumber_data,r.status_pembacaan,r.message_id,a.nilai_minimum,a.nilai_maksimum,
               CASE WHEN NOT s.is_aktif OR d.status='NONAKTIF' THEN 'NONAKTIF'
                    WHEN d.status='OFFLINE' THEN 'OFFLINE'
                    WHEN r.status_pembacaan IN ('ERROR','NO_DATA') THEN 'SENSOR_ERROR'
                    WHEN r.nilai IS NULL THEN 'BELUM_ADA_DATA'
                    WHEN d.status='GANGGUAN' OR (a.nilai_minimum IS NOT NULL AND r.nilai<a.nilai_minimum) OR (a.nilai_maksimum IS NOT NULL AND r.nilai>a.nilai_maksimum) THEN 'PERINGATAN'
                    ELSE 'NORMAL' END status
        FROM sensor s JOIN jenis_sensor j ON j.id_jenis_sensor=s.id_jenis_sensor
        JOIN perangkat_iot d ON d.id_perangkat=s.id_perangkat JOIN gudang g ON g.id_gudang=d.id_gudang
        LEFT JOIN LATERAL (SELECT nilai,nilai_raw,waktu_baca,waktu_diterima,sumber_data,status_pembacaan,message_id FROM pembacaan_sensor WHERE id_sensor=s.id_sensor ORDER BY waktu_baca DESC,id_pembacaan DESC LIMIT 1) r ON true
        LEFT JOIN LATERAL (SELECT nilai_minimum,nilai_maksimum FROM ambang_sensor WHERE id_sensor=s.id_sensor AND berlaku_mulai<=CURRENT_TIMESTAMP AND (berlaku_sampai IS NULL OR berlaku_sampai>CURRENT_TIMESTAMP) ORDER BY berlaku_mulai DESC LIMIT 1) a ON true
        WHERE s.deleted_at IS NULL AND d.deleted_at IS NULL AND g.deleted_at IS NULL {warehouse_filter}
        ORDER BY g.nama_gudang,j.nama_jenis,s.kode_sensor
    """), {"warehouse": warehouse_id}).mappings().all()


@router.get("/temperature-trend")
def temperature_trend(warehouse_id: int | None = None, hours: int = Query(24, ge=1, le=168), db: Session = Depends(get_db), _: User = Depends(require_permission("iot.read"))):
    warehouse_filter = "AND g.id_gudang=:warehouse" if warehouse_id else ""
    params = {"warehouse": warehouse_id, "hours": hours}
    return db.execute(text(f"""
        SELECT date_bin(INTERVAL '15 minutes',r.waktu_baca,TIMESTAMPTZ '2000-01-01') waktu,
               AVG(r.nilai) rata_rata,MIN(r.nilai) minimum,MAX(r.nilai) maksimum,count(*) jumlah_pembacaan
        FROM pembacaan_sensor r JOIN sensor s ON s.id_sensor=r.id_sensor
        JOIN jenis_sensor j ON j.id_jenis_sensor=s.id_jenis_sensor JOIN perangkat_iot d ON d.id_perangkat=s.id_perangkat
        JOIN gudang g ON g.id_gudang=d.id_gudang
        WHERE lower(j.nama_jenis) LIKE '%%suhu%%' AND r.status_pembacaan='OK'
          AND r.waktu_baca>=CURRENT_TIMESTAMP-(:hours*INTERVAL '1 hour')
          AND s.deleted_at IS NULL AND d.deleted_at IS NULL AND g.deleted_at IS NULL {warehouse_filter}
        GROUP BY date_bin(INTERVAL '15 minutes',r.waktu_baca,TIMESTAMPTZ '2000-01-01') ORDER BY waktu
    """), params).mappings().all()


@router.get("/readings")
def readings(
    page: int = Query(1, ge=1), page_size: int = Query(25, ge=1, le=100), search: str = "",
    warehouse_id: int | None = None, sensor_id: int | None = None, source: str | None = None,
    date_from: datetime | None = None, date_to: datetime | None = None,
    db: Session = Depends(get_db), _: User = Depends(require_permission("iot.read")),
):
    conditions = ["s.deleted_at IS NULL", "d.deleted_at IS NULL", "g.deleted_at IS NULL"]; params: dict = {"limit": page_size, "offset": (page - 1) * page_size}
    if search: conditions.append("(s.kode_sensor ILIKE :search OR s.nama_sensor ILIKE :search OR j.nama_jenis ILIKE :search)"); params["search"] = f"%{search}%"
    if warehouse_id: conditions.append("g.id_gudang=:warehouse"); params["warehouse"] = warehouse_id
    if sensor_id: conditions.append("s.id_sensor=:sensor"); params["sensor"] = sensor_id
    if source: conditions.append("r.sumber_data=:source"); params["source"] = source
    if date_from: conditions.append("r.waktu_baca>=:date_from"); params["date_from"] = date_from
    if date_to: conditions.append("r.waktu_baca<=:date_to"); params["date_to"] = date_to
    where = " AND ".join(conditions)
    joins = "FROM pembacaan_sensor r JOIN sensor s ON s.id_sensor=r.id_sensor JOIN jenis_sensor j ON j.id_jenis_sensor=s.id_jenis_sensor JOIN perangkat_iot d ON d.id_perangkat=s.id_perangkat JOIN gudang g ON g.id_gudang=d.id_gudang"
    total = db.execute(text(f"SELECT count(*) {joins} WHERE {where}"), params).scalar_one()
    rows = db.execute(text(f"""SELECT r.id_pembacaan,r.waktu_baca,r.waktu_diterima,r.nilai,r.nilai_raw,
        r.sumber_data,r.status_pembacaan,r.message_id,s.id_sensor,s.kode_sensor,
        COALESCE(s.nama_sensor,s.kode_sensor) nama_sensor,j.nama_jenis,j.satuan_ukur,
        d.kode_perangkat,g.id_gudang,g.nama_gudang {joins} WHERE {where}
        ORDER BY r.waktu_baca DESC,r.id_pembacaan DESC LIMIT :limit OFFSET :offset"""), params).mappings().all()
    return {"items": rows, "page": page, "page_size": page_size, "total": total, "total_pages": ceil(total / page_size) if total else 0}
