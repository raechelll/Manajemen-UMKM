from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, Query, Request
from sqlalchemy import func, or_, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, selectinload

from app.core.database import get_db
from app.core.security import hash_password
from app.models import Role, User
from app.routers.dependencies import require_permission
from app.routers.helpers import validate_password_policy, write_activity
from app.schemas.common import ResetPasswordIn, UserCreateIn, UserOut, UserUpdateIn

router = APIRouter(prefix="/users", tags=["Users"])


def find_user(db: Session, user_id: int, include_deleted: bool = False) -> User:
    user = db.scalar(select(User).options(selectinload(User.role).selectinload(Role.permissions)).where(User.id_pengguna == user_id))
    if not user or (user.deleted_at is not None and not include_deleted):
        raise HTTPException(status_code=404, detail="Pengguna tidak ditemukan")
    return user


@router.get("", response_model=list[UserOut])
def list_users(db: Session = Depends(get_db), _: User = Depends(require_permission("users.read"))):
    return db.scalars(select(User).options(selectinload(User.role).selectinload(Role.permissions)).where(User.deleted_at.is_(None)).order_by(User.nama)).all()


@router.get("/counts")
def user_counts(db: Session = Depends(get_db), _: User = Depends(require_permission("users.read"))):
    return {"active_count": db.scalar(select(func.count()).select_from(User).where(User.deleted_at.is_(None))) or 0, "deleted_count": db.scalar(select(func.count()).select_from(User).where(User.deleted_at.is_not(None))) or 0}


@router.get("/options")
def user_options(db: Session = Depends(get_db), _: User = Depends(require_permission("users.read"))):
    return [{"id_role": role.id_role, "nama_role": role.nama_role} for role in db.scalars(select(Role).order_by(Role.nama_role))]


@router.get("/deleted")
def deleted_users(search: str = "", role_id: int | None = None, is_active: bool | None = None, page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), db: Session = Depends(get_db), _: User = Depends(require_permission("users.deleted.read"))):
    filters = [User.deleted_at.is_not(None)]
    if search: filters.append(or_(User.nama.ilike(f"%{search}%"), User.email.ilike(f"%{search}%")))
    if role_id is not None: filters.append(User.id_role == role_id)
    if is_active is not None: filters.append(User.status_aktif == is_active)
    total = db.scalar(select(func.count()).select_from(User).where(*filters)) or 0
    rows = db.scalars(select(User).options(selectinload(User.role)).where(*filters).order_by(User.deleted_at.desc()).offset((page-1)*page_size).limit(page_size)).all()
    deleter_ids = {row.deleted_by for row in rows if row.deleted_by}; deleters = dict(db.execute(select(User.id_pengguna, User.nama).where(User.id_pengguna.in_(deleter_ids))).all()) if deleter_ids else {}
    return {"items": [{"id_pengguna": row.id_pengguna, "nama": row.nama, "email": row.email, "role": row.role.nama_role, "deleted_at": row.deleted_at, "deleted_by": deleters.get(row.deleted_by, "Sistem")} for row in rows], "page": page, "page_size": page_size, "total": total, "total_pages": (total + page_size - 1)//page_size if total else 0}


@router.post("/{user_id}/restore")
def restore_user(user_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("users.deleted.restore"))):
    user = find_user(db, user_id, True)
    if user.deleted_at is None: raise HTTPException(404, "Pengguna dihapus tidak ditemukan")
    user.deleted_at = None; user.deleted_by = None
    write_activity(db, actor, "USER_RESTORE", "pengguna", f"Memulihkan pengguna {user.email}", request)
    try: db.commit()
    except IntegrityError: db.rollback(); raise HTTPException(409, "Email sudah digunakan pengguna aktif") from None
    return {"message": "Pengguna berhasil dipulihkan"}


@router.delete("/{user_id}/permanent")
def permanent_user(user_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("users.deleted.delete"))):
    user = find_user(db, user_id, True)
    if user.is_superadmin: raise HTTPException(409, "Superadmin utama tidak dapat dihapus")
    if user.deleted_at is None: raise HTTPException(404, "Pengguna dihapus tidak ditemukan")
    label = user.email; db.delete(user); write_activity(db, actor, "USER_DELETE_PERMANENT", "pengguna", f"Menghapus permanen pengguna {label}", request)
    try: db.commit()
    except IntegrityError: db.rollback(); raise HTTPException(409, "Pengguna tidak dapat dihapus permanen karena masih digunakan") from None
    return {"message": "Pengguna berhasil dihapus permanen"}


@router.post("", response_model=UserOut, status_code=201)
def create_user(payload: UserCreateIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("users.update"))):
    if db.scalar(select(User).where(User.email == payload.email.lower(), User.deleted_at.is_(None))):
        raise HTTPException(status_code=409, detail="Email sudah digunakan")
    role = db.get(Role, payload.id_role)
    if not role:
        raise HTTPException(status_code=400, detail="Role tidak valid")
    if role.nama_role == "SUPERADMIN":
        raise HTTPException(status_code=403, detail="Superadmin utama tidak dapat diduplikasi")
    validate_password_policy(db, payload.password)
    user = User(nama=payload.nama.strip(), email=payload.email.lower(), id_role=role.id_role, password_hash=hash_password(payload.password), status_aktif=True)
    db.add(user)
    db.flush()
    write_activity(db, actor, "CREATE", "pengguna", f"Membuat pengguna {user.email}", request)
    db.commit()
    return find_user(db, user.id_pengguna)


@router.get("/{user_id}", response_model=UserOut)
def user_detail(user_id: int, db: Session = Depends(get_db), _: User = Depends(require_permission("users.read"))):
    return find_user(db, user_id)


@router.put("/{user_id}", response_model=UserOut)
def update_user(user_id: int, payload: UserUpdateIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("users.update"))):
    user = find_user(db, user_id)
    requested_role = db.get(Role, payload.id_role)
    if not requested_role:
        raise HTTPException(status_code=400, detail="Role tidak valid")
    if user.is_superadmin and (requested_role.nama_role != "SUPERADMIN" or not payload.status_aktif):
        raise HTTPException(status_code=409, detail="Role dan status superadmin utama tidak dapat diubah")
    if not user.is_superadmin and requested_role.nama_role == "SUPERADMIN":
        raise HTTPException(status_code=403, detail="Role superadmin utama tidak dapat diberikan ke pengguna lain")
    duplicate = db.scalar(select(User).where(User.email == payload.email.lower(), User.id_pengguna != user_id, User.deleted_at.is_(None)))
    if duplicate:
        raise HTTPException(status_code=409, detail="Email sudah digunakan")
    user.nama = payload.nama.strip()
    user.email = payload.email.lower()
    user.id_role = payload.id_role
    user.status_aktif = payload.status_aktif
    write_activity(db, actor, "UPDATE", "pengguna", f"Memperbarui pengguna {user.email}", request)
    db.commit()
    return find_user(db, user_id)


@router.delete("/{user_id}")
def delete_user(user_id: int, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("users.update"))):
    if user_id == actor.id_pengguna: raise HTTPException(409, "Akun yang sedang digunakan tidak dapat dihapus")
    user = find_user(db, user_id)
    if user.is_superadmin: raise HTTPException(409, "Superadmin utama tidak dapat dihapus")
    user.deleted_at = datetime.now(timezone.utc); user.deleted_by = actor.id_pengguna
    write_activity(db, actor, "USER_DELETE", "pengguna", f"Memindahkan pengguna {user.email} ke data dihapus", request); db.commit()
    return {"message": "Pengguna dipindahkan ke tab Dihapus"}


@router.post("/{user_id}/reset-password")
def reset_password(user_id: int, payload: ResetPasswordIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("users.reset_password"))):
    user = find_user(db, user_id)
    validate_password_policy(db, payload.new_password)
    user.password_hash = hash_password(payload.new_password)
    write_activity(db, actor, "RESET_PASSWORD", "pengguna", f"Mereset password {user.email}", request)
    db.commit()
    return {"message": "Password pengguna berhasil direset"}
