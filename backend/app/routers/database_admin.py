from __future__ import annotations

import os
import subprocess
from datetime import datetime, timezone
from pathlib import Path

from fastapi import APIRouter, Depends, File, Form, HTTPException, Request, UploadFile
from fastapi.responses import FileResponse
from pydantic import BaseModel
from sqlalchemy import inspect, text
from sqlalchemy.engine import make_url
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import engine, get_db
from app.models import User
from app.routers.dependencies import require_permission
from app.routers.helpers import write_activity

router = APIRouter(prefix="/database-admin", tags=["Database Administration"])
BACKUP_DIR = Path("/app/backups")
BACKUP_DIR.mkdir(parents=True, exist_ok=True)
PROTECTED_TABLES = {"alembic_version"}
MAX_RESTORE_BYTES = 100 * 1024 * 1024


class BackupIn(BaseModel):
    format: str = "postgresql"
    tables: list[str] = []


class ResetIn(BaseModel):
    confirmation: str


def connection_parts() -> tuple[list[str], dict[str, str]]:
    url = make_url(settings.database_url)
    args = ["-h", str(url.host), "-p", str(url.port or 5432), "-U", str(url.username), "-d", str(url.database)]
    env = os.environ.copy()
    env["PGPASSWORD"] = str(url.password or "")
    return args, env


def available_tables() -> list[str]:
    return sorted(name for name in inspect(engine).get_table_names(schema="public") if name not in PROTECTED_TABLES)


def validate_tables(requested: list[str]) -> list[str]:
    allowed = set(available_tables())
    selected = requested or sorted(allowed)
    if not selected or any(name not in allowed for name in selected):
        raise HTTPException(status_code=422, detail="Pilihan tabel tidak valid")
    return selected


def pg_dump_file(tables: list[str], prefix: str = "backup") -> Path:
    stamp = datetime.now(timezone.utc).strftime("%Y%m%d-%H%M%S-%f")
    path = BACKUP_DIR / f"{prefix}-{stamp}.postgresql.sql"
    args, env = connection_parts()
    command = ["pg_dump", *args, "--no-owner", "--no-privileges", "--clean", "--if-exists", "--file", str(path)]
    is_full = set(tables) == set(available_tables())
    if is_full:
        # Full database dumps also contain dependent views and sequences.  This
        # allows PostgreSQL to drop/recreate them in dependency-safe order.
        command.extend(["--exclude-table", "public.alembic_version"])
    else:
        for table in tables:
            command.extend(["--table", f"public.{table}"])
    result = subprocess.run(command, env=env, capture_output=True, text=True, timeout=180)
    if result.returncode != 0:
        path.unlink(missing_ok=True)
        raise HTTPException(status_code=500, detail=f"Backup PostgreSQL gagal: {result.stderr.strip()[:300]}")
    try:
        original = path.read_text(encoding="utf-8")
        scope = "FULL" if is_full else "PARTIAL"
        path.write_text(f"-- SIMPAS_BACKUP_SCOPE: {scope}\n{original}", encoding="utf-8")
        validate_backup_file(path, "postgresql")
    except HTTPException:
        path.unlink(missing_ok=True)
        raise
    return path


def mysql_export(db: Session, tables: list[str]) -> Path:
    stamp = datetime.now(timezone.utc).strftime("%Y%m%d-%H%M%S-%f")
    path = BACKUP_DIR / f"backup-{stamp}.mysql.sql"
    chunks = ["SET FOREIGN_KEY_CHECKS=0;", "SET NAMES utf8mb4;"]
    for table in tables:
        rows = db.execute(text(f'SELECT * FROM "{table}"')).mappings().all()
        chunks.append(f"\n-- Data table `{table}`")
        for row in rows:
            columns = ", ".join(f"`{key}`" for key in row.keys())
            values = ", ".join(mysql_value(value) for value in row.values())
            chunks.append(f"INSERT INTO `{table}` ({columns}) VALUES ({values});")
    chunks.append("SET FOREIGN_KEY_CHECKS=1;")
    path.write_text("\n".join(chunks), encoding="utf-8")
    validate_backup_file(path, "mysql")
    return path


def validate_backup_file(path: Path, backup_format: str) -> None:
    """Reject empty, unreadable, or obviously mismatched SQL artifacts."""
    if not path.is_file() or path.stat().st_size < 32:
        raise HTTPException(status_code=422, detail="File backup kosong atau tidak lengkap")
    try:
        head = path.read_bytes()[:65536].decode("utf-8")
    except (OSError, UnicodeDecodeError) as exc:
        raise HTTPException(status_code=422, detail="File backup tidak dapat dibaca sebagai SQL UTF-8") from exc
    if backup_format == "postgresql":
        valid = "-- PostgreSQL database dump" in head and ("SET " in head or "CREATE TABLE" in head)
    elif backup_format == "mysql":
        valid = "SET FOREIGN_KEY_CHECKS=0;" in head and "SET NAMES utf8mb4;" in head
    else:
        valid = False
    if not valid:
        raise HTTPException(status_code=422, detail=f"Isi file bukan backup {backup_format} SIMPAS yang valid")


def ensure_full_restore_backup(path: Path) -> None:
    head = path.read_text(encoding="utf-8")[:2048]
    if "-- SIMPAS_BACKUP_SCOPE: FULL" not in head:
        raise HTTPException(
            status_code=422,
            detail="Restore database hanya menerima backup PostgreSQL penuh; backup tabel parsial tetap dapat diunduh sebagai arsip",
        )


def record_backup_history(
    db: Session,
    actor: User | None,
    name: str,
    backup_format: str,
    status: str,
    kind: str,
    *,
    size: int | None = None,
    message: str | None = None,
) -> None:
    actor_id = None
    if actor is not None:
        actor_id = db.execute(
            text("SELECT id_pengguna FROM pengguna WHERE id_pengguna=:id"),
            {"id": actor.id_pengguna},
        ).scalar_one_or_none()
    db.execute(text("""
        INSERT INTO riwayat_backup_database
          (id_pengguna,nama_file,format,ukuran_byte,status,jenis,pesan)
        VALUES (:actor,:name,:format,:size,:status,:kind,:message)
    """), {"actor": actor_id, "name": name[:255], "format": backup_format,
            "size": size, "status": status, "kind": kind, "message": message})


def mysql_value(value: object) -> str:
    if value is None:
        return "NULL"
    if isinstance(value, bool):
        return "1" if value else "0"
    if isinstance(value, (int, float)):
        return str(value)
    escaped = str(value).replace("\\", "\\\\").replace("'", "''")
    return f"'{escaped}'"


@router.get("/tables")
def list_tables(_: User = Depends(require_permission("database.manage"))):
    return {"tables": available_tables()}


@router.get("/backups")
def list_backups(db: Session = Depends(get_db), _: User = Depends(require_permission("database.manage"))):
    history = {row["nama_file"]: dict(row) for row in db.execute(text("""
        SELECT b.nama_file,b.format,b.status,b.jenis,b.pesan,b.dibuat_pada,
               p.nama dibuat_oleh
        FROM riwayat_backup_database b
        LEFT JOIN pengguna p ON p.id_pengguna=b.id_pengguna
        ORDER BY b.dibuat_pada DESC
    """)).mappings()}
    result = []
    for item in sorted(BACKUP_DIR.glob("*.sql"), key=lambda p: p.stat().st_mtime, reverse=True):
        metadata = history.get(item.name, {})
        result.append({"name": item.name, "size": item.stat().st_size,
                       "created_at": metadata.get("dibuat_pada") or datetime.fromtimestamp(item.stat().st_mtime, timezone.utc),
                       "format": metadata.get("format"), "status": metadata.get("status", "BERHASIL"),
                       "kind": metadata.get("jenis"), "created_by": metadata.get("dibuat_oleh"),
                       "message": metadata.get("pesan")})
    return result


@router.post(
    "/backup",
    summary="Create and verify a database backup",
    description="Creates a PostgreSQL/MySQL export, verifies the output file, and records success or failure metadata.",
    responses={403: {"description": "Permission denied"}, 422: {"description": "Invalid table selection or format"}, 500: {"description": "Database tool or file validation failed"}},
)
def create_backup(payload: BackupIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("database.manage"))):
    tables = validate_tables(payload.tables)
    if payload.format not in {"postgresql", "mysql"}:
        raise HTTPException(status_code=422, detail="Format backup tidak didukung")
    try:
        path = pg_dump_file(tables) if payload.format == "postgresql" else mysql_export(db, tables)
        validate_backup_file(path, payload.format)
        record_backup_history(db, actor, path.name, payload.format, "BERHASIL", "MANUAL", size=path.stat().st_size,
                              message=f"{len(tables)} tabel")
        write_activity(db, actor, "DATABASE_BACKUP", "database", f"Membuat backup {payload.format} untuk {len(tables)} tabel: {', '.join(tables)}", request)
        db.commit()
        return {"name": path.name, "size": path.stat().st_size, "status": "BERHASIL"}
    except HTTPException as exc:
        db.rollback()
        failed_name = f"backup-failed-{datetime.now(timezone.utc).strftime('%Y%m%d-%H%M%S')}.{payload.format}.sql"
        record_backup_history(db, actor, failed_name, payload.format, "GAGAL", "MANUAL", message=str(exc.detail)[:1000])
        write_activity(db, actor, "DATABASE_BACKUP_FAILED", "database", str(exc.detail)[:500], request)
        db.commit()
        raise


@router.get("/backups/{name}")
def download_backup(name: str, _: User = Depends(require_permission("database.manage"))):
    path = (BACKUP_DIR / Path(name).name).resolve()
    if path.parent != BACKUP_DIR.resolve() or not path.exists():
        raise HTTPException(status_code=404, detail="File backup tidak ditemukan")
    return FileResponse(path, filename=path.name, media_type="application/sql")


@router.post(
    "/restore",
    summary="Restore a full PostgreSQL backup",
    description="Validates a SIMPAS full backup, creates a safety backup, then restores with ON_ERROR_STOP in one transaction.",
    responses={403: {"description": "Permission denied"}, 404: {"description": "Backup file not found"}, 422: {"description": "Wrong format, partial scope, corrupt, or invalid confirmation"}, 500: {"description": "Restore failed and was audited"}},
)
async def restore_backup(request: Request, confirmation: str = Form(...), file: UploadFile = File(...), db: Session = Depends(get_db), actor: User = Depends(require_permission("database.manage"))):
    if confirmation != "RESTORE DATABASE":
        raise HTTPException(status_code=422, detail="Frasa konfirmasi restore tidak sesuai")
    if not file.filename or not file.filename.endswith(".postgresql.sql"):
        raise HTTPException(status_code=422, detail="Restore hanya menerima backup PostgreSQL dari sistem ini")
    upload_path = BACKUP_DIR / f"restore-{datetime.now(timezone.utc).strftime('%Y%m%d-%H%M%S-%f')}.postgresql.sql"
    content = await file.read(MAX_RESTORE_BYTES + 1)
    if len(content) > MAX_RESTORE_BYTES:
        raise HTTPException(status_code=413, detail="Ukuran file restore melebihi batas 100 MB")
    upload_path.write_bytes(content)
    try:
        validate_backup_file(upload_path, "postgresql")
        ensure_full_restore_backup(upload_path)
    except HTTPException:
        upload_path.unlink(missing_ok=True)
        raise
    automatic = pg_dump_file(available_tables(), "before-restore")
    record_backup_history(db, actor, automatic.name, "postgresql", "BERHASIL", "SAFETY",
                          size=automatic.stat().st_size, message=f"Sebelum restore {file.filename}")
    db.commit()
    args, env = connection_parts()
    result = subprocess.run(["psql", *args, "--set", "ON_ERROR_STOP=1", "--single-transaction", "--file", str(upload_path)], env=env, capture_output=True, text=True, timeout=300)
    if result.returncode != 0:
        detail = f"Restore gagal; backup otomatis tersedia sebagai {automatic.name}. {result.stderr.strip()[:240]}"
        db.rollback()
        record_backup_history(db, actor, upload_path.name, "postgresql", "GAGAL", "RESTORE",
                              size=upload_path.stat().st_size, message=detail[:1000])
        write_activity(db, actor, "DATABASE_RESTORE_FAILED", "database", detail[:500], request)
        db.commit()
        raise HTTPException(status_code=409, detail=detail)
    db.rollback()
    record_backup_history(db, actor, upload_path.name, "postgresql", "BERHASIL", "RESTORE",
                          size=upload_path.stat().st_size, message=f"Backup pengaman {automatic.name}")
    write_activity(db, actor, "DATABASE_RESTORE", "database", f"Restore database dari {file.filename}; backup pengaman {automatic.name}", request)
    db.commit()
    return {"message": "Database berhasil dipulihkan", "safety_backup": automatic.name}


@router.post("/reset")
def reset_database(payload: ResetIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("database.manage"))):
    if not actor.is_superadmin:
        raise HTTPException(status_code=403, detail="Hanya superadmin utama yang dapat menghapus seluruh data operasional")
    if payload.confirmation != "HAPUS SELURUH DATABASE":
        raise HTTPException(status_code=422, detail="Frasa konfirmasi penghapusan tidak sesuai")
    tables = available_tables()
    safety = pg_dump_file(tables, "before-reset")
    record_backup_history(db, actor, safety.name, "postgresql", "BERHASIL", "SAFETY",
                          size=safety.stat().st_size, message="Sebelum reset data operasional")
    preserved = {"pengguna", "role", "permission", "role_permission", "pengaturan_sistem", "log_aktivitas"}
    targets = [name for name in tables if name not in preserved]
    if targets:
        quoted = ", ".join(f'"{name}"' for name in targets)
        db.execute(text(f"TRUNCATE TABLE {quoted} RESTART IDENTITY CASCADE"))
    db.execute(text("DELETE FROM pengguna WHERE is_superadmin IS NOT TRUE"))
    write_activity(db, actor, "DATABASE_RESET", "database", f"Menghapus seluruh data operasional; backup pengaman {safety.name}", request)
    db.commit()
    return {"message": "Seluruh data operasional berhasil dihapus", "safety_backup": safety.name}
