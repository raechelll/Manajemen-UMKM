from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field

EMAIL_PATTERN = r"^[^\s@]+@[^\s@]+\.[^\s@]+$"


class PermissionOut(BaseModel):
    kode: str
    nama: str
    grup: str
    model_config = ConfigDict(from_attributes=True)


class RoleOut(BaseModel):
    id_role: int
    nama_role: str
    deskripsi: str | None
    permissions: list[PermissionOut] = []
    model_config = ConfigDict(from_attributes=True)


class UserOut(BaseModel):
    id_pengguna: int
    nama: str
    email: str
    telepon: str | None = None
    status_aktif: bool
    is_superadmin: bool
    terakhir_login: datetime | None
    dibuat_pada: datetime
    role: RoleOut
    model_config = ConfigDict(from_attributes=True)


class LoginIn(BaseModel):
    email: str = Field(pattern=EMAIL_PATTERN, max_length=160)
    password: str = Field(min_length=6, max_length=128)


class ChangePasswordIn(BaseModel):
    current_password: str
    new_password: str = Field(min_length=8, max_length=128)


class ProfileUpdateIn(BaseModel):
    nama: str = Field(min_length=2, max_length=120)
    email: str = Field(pattern=EMAIL_PATTERN, max_length=160)
    telepon: str | None = Field(default=None, max_length=30, pattern=r"^[0-9+() .-]*$")


class ForgotPasswordIn(BaseModel):
    email: str = Field(pattern=EMAIL_PATTERN, max_length=160)


class PasswordResetIn(BaseModel):
    token: str = Field(min_length=20, max_length=1000)
    new_password: str = Field(min_length=8, max_length=128)


class UserUpdateIn(BaseModel):
    nama: str = Field(min_length=2, max_length=120)
    email: str = Field(pattern=EMAIL_PATTERN, max_length=160)
    id_role: int
    status_aktif: bool


class UserCreateIn(BaseModel):
    nama: str = Field(min_length=2, max_length=120)
    email: str = Field(pattern=EMAIL_PATTERN, max_length=160)
    id_role: int
    password: str = Field(min_length=8, max_length=128)


class ResetPasswordIn(BaseModel):
    new_password: str = Field(min_length=8, max_length=128)


class RoleUpdateIn(BaseModel):
    deskripsi: str | None = Field(default=None, max_length=255)
    permissions: list[str]


class SettingsIn(BaseModel):
    site_name: str = Field(min_length=2, max_length=80)
    site_short_name: str = Field(min_length=2, max_length=20)
    site_tagline: str = Field(min_length=2, max_length=160)
    support_email: str = Field(pattern=EMAIL_PATTERN, max_length=160)
    timezone: str = Field(min_length=2, max_length=60)
    manager_name: str = Field(default="", max_length=120)
    company_address: str = Field(default="", max_length=300)
    contact_phone: str = Field(default="", max_length=40)
    logo_url: str = Field(default="", max_length=300)
    favicon_url: str = Field(default="", max_length=300)
    notification_email_enabled: str = Field(default="true", pattern="^(true|false)$")
    notification_worker_enabled: str = Field(default="false", pattern="^(true|false)$")
    notify_low_stock: str = Field(default="true", pattern="^(true|false)$")
    notify_iot_alerts: str = Field(default="true", pattern="^(true|false)$")
    daily_digest: str = Field(default="false", pattern="^(true|false)$")
    security_session_minutes: str = Field(default="480", pattern=r"^\d{1,4}$")
    security_min_password_length: str = Field(default="8", pattern=r"^\d{1,2}$")
    security_location_audit: str = Field(default="true", pattern="^(true|false)$")
