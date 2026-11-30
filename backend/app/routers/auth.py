from datetime import datetime, timezone
from functools import lru_cache
import smtplib

from fastapi import APIRouter, Depends, HTTPException, Request, Response, status
import jwt
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, selectinload

from app.core.config import settings
from app.core.database import get_db
from app.services.email_delivery import send_email as _send_email
from app.core.security import create_access_token, create_password_reset_token, decode_password_reset_token, hash_password, verify_password
from app.models import Role, SystemSetting, User
from app.routers.demo_accounts import DEFAULT_DEMO_PASSWORDS, DEMO_ROLES, demo_login_visible
from app.routers.dependencies import get_current_user
from app.routers.helpers import validate_password_policy, write_activity
from app.schemas.common import ChangePasswordIn, ForgotPasswordIn, LoginIn, PasswordResetIn, ProfileUpdateIn, UserOut

router = APIRouter(prefix="/auth", tags=["Authentication"])


@lru_cache(maxsize=32)
def demo_password(is_superadmin: bool, hashed_password: str) -> str | None:
    password = "admin123" if is_superadmin else "demo1234"
    return password if verify_password(password, hashed_password) else None


@router.get("/demo-accounts")
def demo_accounts(response: Response, db: Session = Depends(get_db)) -> list[dict[str, str]]:
    response.headers["Cache-Control"] = "no-store"
    if not demo_login_visible(db):
        return []

    development_autofill = settings.app_env == "development" and settings.enable_demo_login
    query = (
        select(User.nama, User.email, User.password_hash, User.is_superadmin, Role.nama_role)
        .join(User.role)
        .where(User.is_demo.is_(True), User.status_aktif.is_(True), User.deleted_at.is_(None))
        .order_by(User.is_superadmin.desc(), Role.id_role, User.id_pengguna)
    )
    if not development_autofill:
        query = query.where(User.is_superadmin.is_(False), Role.nama_role.in_(DEMO_ROLES))
    accounts = []
    for name, email, hashed_password, is_superadmin, role_name in db.execute(query):
        password = demo_password(is_superadmin, hashed_password)
        if password is not None and not development_autofill:
            continue
        role_label = role_name.replace("_", " ").title()
        label = role_label if password is not None else f"{name} · {role_label}"
        account = {"email": email, "label": label}
        if development_autofill and password is not None:
            account["password"] = password
        accounts.append(account)
    return accounts


@router.post("/login", response_model=UserOut)
def login(payload: LoginIn, response: Response, request: Request, db: Session = Depends(get_db)):
    user = db.scalar(select(User).options(selectinload(User.role).selectinload(Role.permissions)).where(User.email == payload.email.lower(), User.deleted_at.is_(None)))
    if settings.app_env == "production" and payload.password in DEFAULT_DEMO_PASSWORDS:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Email atau password tidak sesuai")
    if not user or not verify_password(payload.password, user.password_hash):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Email atau password tidak sesuai")
    if not user.status_aktif:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Akun Anda sedang dinonaktifkan")
    user.terakhir_login = datetime.now(timezone.utc)
    write_activity(db, user, "LOGIN", "auth", "Berhasil masuk ke sistem", request)
    db.commit()
    session_setting = db.get(SystemSetting, "security_session_minutes")
    try:
        session_minutes = min(1440, max(15, int(session_setting.nilai))) if session_setting else settings.access_token_minutes
    except ValueError:
        session_minutes = settings.access_token_minutes
    response.set_cookie(
        "access_token",
        create_access_token(user.id_pengguna, session_minutes),
        httponly=True,
        samesite="lax",
        secure=settings.app_env == "production",
        max_age=session_minutes * 60,
        path="/",
    )
    return user


@router.post("/logout")
def logout(response: Response, request: Request, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    write_activity(db, user, "LOGOUT", "auth", "Keluar dari sistem", request)
    db.commit()
    response.delete_cookie("access_token", path="/")
    return {"message": "Berhasil keluar"}


@router.get("/me", response_model=UserOut)
def me(user: User = Depends(get_current_user)):
    return user


@router.put("/profile", response_model=UserOut)
def update_profile(payload: ProfileUpdateIn, request: Request, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    duplicate = db.scalar(select(User).where(User.email == payload.email.lower(), User.id_pengguna != user.id_pengguna, User.deleted_at.is_(None)))
    if duplicate:
        raise HTTPException(status_code=409, detail="Email sudah digunakan")
    new_email = payload.email.lower()
    email_changed = new_email != user.email
    if email_changed:
        if not settings.smtp_host:
            raise HTTPException(status_code=503, detail="Email belum dapat diubah karena SMTP belum dikonfigurasi")
        try:
            _send_email(
                new_email,
                "Alamat email SIMPAS UMKM diperbarui",
                f"Halo {payload.nama.strip()},\n\nAlamat email akun SIMPAS UMKM Anda telah diperbarui menjadi {new_email}. Jika Anda tidak melakukan perubahan ini, segera hubungi administrator.",
            )
        except (OSError, smtplib.SMTPException):
            raise HTTPException(status_code=503, detail="Perubahan dibatalkan karena pemberitahuan ke email baru gagal dikirim") from None
    user.nama = payload.nama.strip()
    user.email = new_email
    user.telepon = payload.telepon.strip() if payload.telepon else None
    write_activity(db, user, "UPDATE_PROFILE", "pengguna", "Memperbarui profil akun sendiri", request)
    try:
        db.commit()
        db.refresh(user)
    except IntegrityError:
        db.rollback()
        raise HTTPException(status_code=409, detail="Email sudah digunakan") from None
    return user


@router.post("/change-password")
def change_password(payload: ChangePasswordIn, request: Request, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    if not verify_password(payload.current_password, user.password_hash):
        raise HTTPException(status_code=400, detail="Password saat ini tidak sesuai")
    validate_password_policy(db, payload.new_password)
    user.password_hash = hash_password(payload.new_password)
    write_activity(db, user, "CHANGE_PASSWORD", "pengguna", "Mengganti password akun sendiri", request)
    db.commit()
    return {"message": "Password berhasil diperbarui"}


def _send_reset_email(recipient: str, reset_url: str) -> None:
    _send_email(recipient, "Reset kata sandi SIMPAS UMKM", f"Gunakan tautan berikut untuk mengatur ulang kata sandi Anda. Tautan berlaku 30 menit.\n\n{reset_url}\n\nAbaikan email ini jika Anda tidak meminta reset.")


@router.post("/forgot-password")
def forgot_password(payload: ForgotPasswordIn, db: Session = Depends(get_db)):
    if not settings.smtp_host:
        raise HTTPException(status_code=503, detail="SMTP belum dikonfigurasi. Isi konfigurasi email server terlebih dahulu.")
    user = db.scalar(select(User).where(User.email == payload.email.lower(), User.deleted_at.is_(None), User.status_aktif.is_(True)))
    if user:
        token = create_password_reset_token(user.id_pengguna, user.password_hash)
        reset_url = f"{settings.frontend_url}/reset-password?token={token}"
        try:
            _send_reset_email(user.email, reset_url)
        except (OSError, smtplib.SMTPException):
            raise HTTPException(status_code=503, detail="Layanan email belum dapat mengirim pesan. Hubungi administrator.") from None
    return {"message": "Jika email terdaftar, tautan reset telah dikirim."}


@router.post("/reset-password")
def reset_forgotten_password(payload: PasswordResetIn, request: Request, db: Session = Depends(get_db)):
    try:
        user_id, fingerprint = decode_password_reset_token(payload.token)
    except jwt.PyJWTError:
        raise HTTPException(status_code=400, detail="Tautan reset tidak valid atau sudah kedaluwarsa") from None
    user = db.get(User, user_id)
    if not user or user.deleted_at is not None or not user.status_aktif or user.password_hash[-16:] != fingerprint:
        raise HTTPException(status_code=400, detail="Tautan reset tidak valid atau sudah digunakan")
    validate_password_policy(db, payload.new_password)
    user.password_hash = hash_password(payload.new_password)
    write_activity(db, user, "RESET_PASSWORD", "pengguna", "Mereset password melalui email", request)
    db.commit()
    return {"message": "Password berhasil diubah. Silakan masuk kembali."}
