from fastapi import APIRouter, Depends, HTTPException, Request
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import get_db
from app.core.security import hash_password
from app.models import Role, SystemSetting, User
from app.routers.dependencies import get_current_user
from app.routers.helpers import validate_password_policy, write_activity
from app.schemas.common import EMAIL_PATTERN

router = APIRouter(prefix="/settings/demo-accounts", tags=["Demo accounts"])

DEMO_ROLES = ("OWNER", "PURCHASING", "PETUGAS_GUDANG", "DATA_ANALYST")
DEFAULT_DEMO_PASSWORDS = {"admin123", "demo1234"}
VISIBILITY_KEY = "demo_login_visible"


class VisibilityIn(BaseModel):
    visible: bool


class DemoAccountIn(BaseModel):
    nama: str = Field(min_length=2, max_length=120)
    email: str = Field(pattern=EMAIL_PATTERN, max_length=160)
    id_role: int
    status_aktif: bool = True
    password: str | None = Field(default=None, min_length=8, max_length=128)


def demo_login_visible(db: Session) -> bool:
    preference = db.get(SystemSetting, VISIBILITY_KEY)
    if preference is not None:
        return preference.nilai == "true"
    return settings.app_env == "development" and settings.enable_demo_login


def require_demo_admin(actor: User = Depends(get_current_user)) -> User:
    if not actor.is_superadmin:
        raise HTTPException(status_code=403, detail="Hanya Superadmin yang dapat mengelola akun demo")
    return actor


def managed_accounts():
    return (
        select(User, Role)
        .join(User.role)
        .where(User.is_demo.is_(True), User.is_superadmin.is_(False),
               User.deleted_at.is_(None), Role.nama_role.in_(DEMO_ROLES))
    )


def account_data(user: User, role: Role) -> dict:
    return {
        "id_pengguna": user.id_pengguna,
        "nama": user.nama,
        "email": user.email,
        "id_role": role.id_role,
        "role": role.nama_role,
        "status_aktif": user.status_aktif,
    }


@router.get("")
def list_accounts(db: Session = Depends(get_db), _: User = Depends(require_demo_admin)):
    roles = db.scalars(select(Role).where(Role.nama_role.in_(DEMO_ROLES)).order_by(Role.id_role)).all()
    rows = db.execute(managed_accounts().order_by(User.nama, User.id_pengguna))
    return {
        "visible": demo_login_visible(db),
        "accounts": [account_data(user, role) for user, role in rows],
        "roles": [{"id_role": role.id_role, "nama_role": role.nama_role} for role in roles],
    }


@router.put("/visibility")
def set_visibility(payload: VisibilityIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_demo_admin)):
    value = "true" if payload.visible else "false"
    db.execute(
        insert(SystemSetting).values(kunci=VISIBILITY_KEY, nilai=value)
        .on_conflict_do_update(index_elements=[SystemSetting.kunci], set_={"nilai": value})
    )
    write_activity(db, actor, "UPDATE", "akun_demo", f"Mengubah visibilitas akun demo: {value}", request)
    db.commit()
    return {"visible": payload.visible}


def save_account(db: Session, user: User, payload: DemoAccountIn, actor: User, request: Request):
    role = db.get(Role, payload.id_role)
    if not role or role.nama_role not in DEMO_ROLES:
        raise HTTPException(status_code=422, detail="Role tidak diizinkan untuk akun demo")
    name = payload.nama.strip()
    if len(name) < 2:
        raise HTTPException(status_code=422, detail="Nama minimal 2 karakter")
    creating = user.id_pengguna is None
    if creating and payload.password is None:
        raise HTTPException(status_code=422, detail="Kata sandi wajib untuk akun baru")
    if payload.password is not None:
        if payload.password in DEFAULT_DEMO_PASSWORDS:
            raise HTTPException(status_code=422, detail="Pilih kata sandi selain kata sandi demo bawaan")
        validate_password_policy(db, payload.password)
        user.password_hash = hash_password(payload.password)
    user.nama = name
    user.email = payload.email.lower()
    user.role = role
    user.status_aktif = payload.status_aktif
    db.add(user)
    try:
        write_activity(db, actor, "CREATE" if creating else "UPDATE", "akun_demo", f"Menyimpan akun demo {user.email}", request)
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(status_code=409, detail="Email sudah digunakan") from None
    return account_data(user, role)


@router.post("", status_code=201)
def create_account(payload: DemoAccountIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_demo_admin)):
    return save_account(db, User(is_demo=True), payload, actor, request)


@router.put("/{user_id}")
def update_account(user_id: int, payload: DemoAccountIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_demo_admin)):
    user = db.scalar(managed_accounts().where(User.id_pengguna == user_id).with_for_update(of=User))
    if not user:
        raise HTTPException(status_code=404, detail="Akun demo tidak ditemukan")
    return save_account(db, user, payload, actor, request)
