from fastapi import APIRouter, Depends, HTTPException, Request
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from app.core.database import get_db
from app.models import Permission, Role, User
from app.routers.dependencies import require_permission
from app.routers.helpers import write_activity
from app.schemas.common import PermissionOut, RoleOut, RoleUpdateIn

router = APIRouter(prefix="/roles", tags=["Roles"])


def role_query():
    return select(Role).options(selectinload(Role.permissions), selectinload(Role.users)).order_by(Role.id_role)


@router.get("", response_model=list[RoleOut])
def list_roles(db: Session = Depends(get_db), _: User = Depends(require_permission("roles.read"))):
    return db.scalars(role_query()).unique().all()


@router.get("/permissions", response_model=list[PermissionOut])
def list_permissions(db: Session = Depends(get_db), _: User = Depends(require_permission("roles.read"))):
    return db.scalars(select(Permission).order_by(Permission.grup, Permission.kode)).all()


@router.put("/{role_id}", response_model=RoleOut)
def update_role(role_id: int, payload: RoleUpdateIn, request: Request, db: Session = Depends(get_db), actor: User = Depends(require_permission("roles.update"))):
    role = db.scalar(role_query().where(Role.id_role == role_id))
    if not role:
        raise HTTPException(status_code=404, detail="Role tidak ditemukan")
    if role.nama_role == "SUPERADMIN":
        raise HTTPException(status_code=409, detail="Hak akses SUPERADMIN dikunci oleh sistem")
    permissions = db.scalars(select(Permission).where(Permission.kode.in_(payload.permissions))).all()
    if len(permissions) != len(set(payload.permissions)):
        raise HTTPException(status_code=400, detail="Terdapat permission yang tidak valid")
    role.deskripsi = payload.deskripsi
    role.permissions = list(permissions)
    write_activity(db, actor, "UPDATE", "role", f"Memperbarui hak akses {role.nama_role}", request)
    db.commit()
    return db.scalar(role_query().where(Role.id_role == role_id))
