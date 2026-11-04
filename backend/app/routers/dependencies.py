from collections.abc import Callable

import jwt
from fastapi import Cookie, Depends, Header, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from app.core.database import get_db
from app.core.security import decode_access_token
from app.models import Role, User


def get_current_user(
    db: Session = Depends(get_db),
    access_token: str | None = Cookie(default=None),
    authorization: str | None = Header(default=None),
) -> User:
    token = access_token
    if authorization and authorization.startswith("Bearer "):
        token = authorization.removeprefix("Bearer ")
    if not token:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Sesi login diperlukan")
    try:
        user_id = decode_access_token(token)
    except (jwt.InvalidTokenError, KeyError, ValueError):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Sesi tidak valid atau sudah berakhir") from None
    user = db.scalar(select(User).options(selectinload(User.role).selectinload(Role.permissions)).where(User.id_pengguna == user_id, User.deleted_at.is_(None)))
    if not user or not user.status_aktif:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Akun tidak aktif")
    return user


def ensure_permission(user: User, code: str) -> User:
    permissions = {permission.kode for permission in user.role.permissions}
    if not user.is_superadmin and code not in permissions:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Anda tidak memiliki hak akses untuk tindakan ini",
        )
    return user


def require_permission(code: str) -> Callable:
    def dependency(user: User = Depends(get_current_user)) -> User:
        return ensure_permission(user, code)

    return dependency
