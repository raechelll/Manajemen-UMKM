from datetime import datetime

from decimal import Decimal

from sqlalchemy import Boolean, Column, DateTime, ForeignKey, Integer, Numeric, String, Table, Text, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


role_permissions = Table(
    "role_permission",
    Base.metadata,
    Column("id_role", ForeignKey("role.id_role", ondelete="CASCADE"), primary_key=True),
    Column("id_permission", ForeignKey("permission.id_permission", ondelete="CASCADE"), primary_key=True),
)


class Role(Base):
    __tablename__ = "role"
    id_role: Mapped[int] = mapped_column(primary_key=True)
    nama_role: Mapped[str] = mapped_column(String(50), unique=True, nullable=False)
    deskripsi: Mapped[str | None] = mapped_column(String(255))
    users: Mapped[list["User"]] = relationship(back_populates="role")
    permissions: Mapped[list["Permission"]] = relationship(secondary=role_permissions, back_populates="roles")


class Permission(Base):
    __tablename__ = "permission"
    id_permission: Mapped[int] = mapped_column(primary_key=True)
    kode: Mapped[str] = mapped_column(String(80), unique=True, nullable=False)
    nama: Mapped[str] = mapped_column(String(100), nullable=False)
    grup: Mapped[str] = mapped_column(String(50), nullable=False)
    roles: Mapped[list[Role]] = relationship(secondary=role_permissions, back_populates="permissions")


class User(Base):
    __tablename__ = "pengguna"
    id_pengguna: Mapped[int] = mapped_column(primary_key=True)
    id_role: Mapped[int] = mapped_column(ForeignKey("role.id_role"), nullable=False)
    nama: Mapped[str] = mapped_column(String(120), nullable=False)
    email: Mapped[str] = mapped_column(String(160), unique=True, index=True, nullable=False)
    telepon: Mapped[str | None] = mapped_column(String(30))
    password_hash: Mapped[str] = mapped_column(String(255), nullable=False)
    status_aktif: Mapped[bool] = mapped_column("is_aktif", Boolean, default=True, nullable=False)
    is_superadmin: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    is_demo: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false", nullable=False)
    terakhir_login: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    dibuat_pada: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    diperbarui_pada: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())
    deleted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    deleted_by: Mapped[int | None] = mapped_column(ForeignKey("pengguna.id_pengguna", ondelete="SET NULL"))
    role: Mapped[Role] = relationship(back_populates="users")


class SystemSetting(Base):
    __tablename__ = "pengaturan_sistem"
    kunci: Mapped[str] = mapped_column(String(80), primary_key=True)
    nilai: Mapped[str] = mapped_column(Text, nullable=False)
    diperbarui_pada: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())


class ActivityLog(Base):
    __tablename__ = "log_aktivitas"
    id_log: Mapped[int] = mapped_column(primary_key=True)
    id_pengguna: Mapped[int | None] = mapped_column(ForeignKey("pengguna.id_pengguna", ondelete="SET NULL"))
    aksi: Mapped[str] = mapped_column(String(80), nullable=False)
    entitas: Mapped[str] = mapped_column(String(80), nullable=False)
    detail: Mapped[str] = mapped_column(Text, nullable=False)
    alamat_ip: Mapped[str | None] = mapped_column(String(64))
    latitude: Mapped[Decimal | None] = mapped_column(Numeric(9, 6))
    longitude: Mapped[Decimal | None] = mapped_column(Numeric(9, 6))
    dibuat_pada: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), index=True)
    user: Mapped[User | None] = relationship()


class ProductCategory(Base):
    __tablename__ = "kategori_produk"
    id_kategori: Mapped[int] = mapped_column(primary_key=True)
    nama_kategori: Mapped[str] = mapped_column(String(100), unique=True, nullable=False)
    deleted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    deleted_by: Mapped[int | None] = mapped_column(ForeignKey("pengguna.id_pengguna", ondelete="SET NULL"))
    products: Mapped[list["Product"]] = relationship(back_populates="category")


class Unit(Base):
    __tablename__ = "satuan"
    id_satuan: Mapped[int] = mapped_column(primary_key=True)
    nama_satuan: Mapped[str] = mapped_column(String(50), nullable=False)
    simbol: Mapped[str | None] = mapped_column(String(20))
    deleted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    deleted_by: Mapped[int | None] = mapped_column(ForeignKey("pengguna.id_pengguna", ondelete="SET NULL"))
    products: Mapped[list["Product"]] = relationship(back_populates="unit")


class Product(Base):
    __tablename__ = "produk"
    id_produk: Mapped[int] = mapped_column(primary_key=True)
    id_kategori: Mapped[int] = mapped_column(ForeignKey("kategori_produk.id_kategori"), nullable=False)
    id_satuan: Mapped[int] = mapped_column(ForeignKey("satuan.id_satuan"), nullable=False)
    kode_produk: Mapped[str] = mapped_column(String(30), unique=True, nullable=False)
    nama_produk: Mapped[str] = mapped_column(String(150), nullable=False)
    jenis_produk: Mapped[str] = mapped_column(String(20), nullable=False)
    stok_minimum: Mapped[Decimal] = mapped_column(Numeric(15, 2), default=0, nullable=False)
    toleransi_iot_persen: Mapped[Decimal | None] = mapped_column(Numeric(6, 2))
    batas_kritis_iot_persen: Mapped[Decimal | None] = mapped_column(Numeric(6, 2))
    is_aktif: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    deleted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    deleted_by: Mapped[int | None] = mapped_column(ForeignKey("pengguna.id_pengguna", ondelete="SET NULL"))
    category: Mapped[ProductCategory] = relationship(back_populates="products")
    unit: Mapped[Unit] = relationship(back_populates="products")


class Supplier(Base):
    __tablename__ = "supplier"
    id_supplier: Mapped[int] = mapped_column(primary_key=True)
    nama_supplier: Mapped[str] = mapped_column(String(150), nullable=False)
    telepon: Mapped[str | None] = mapped_column(String(30))
    email: Mapped[str | None] = mapped_column(String(100))
    alamat: Mapped[str | None] = mapped_column(Text)
    deleted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    deleted_by: Mapped[int | None] = mapped_column(ForeignKey("pengguna.id_pengguna", ondelete="SET NULL"))


class Warehouse(Base):
    __tablename__ = "gudang"
    id_gudang: Mapped[int] = mapped_column(primary_key=True)
    nama_gudang: Mapped[str] = mapped_column(String(100), nullable=False)
    alamat: Mapped[str | None] = mapped_column(Text)
    keterangan: Mapped[str | None] = mapped_column(Text)
    deleted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    deleted_by: Mapped[int | None] = mapped_column(ForeignKey("pengguna.id_pengguna", ondelete="SET NULL"))


class Customer(Base):
    __tablename__ = "pelanggan"
    id_pelanggan: Mapped[int] = mapped_column(primary_key=True)
    nama_pelanggan: Mapped[str] = mapped_column(String(150), nullable=False)
    telepon: Mapped[str | None] = mapped_column(String(30))
    email: Mapped[str | None] = mapped_column(String(100))
    alamat: Mapped[str | None] = mapped_column(Text)
    deleted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    deleted_by: Mapped[int | None] = mapped_column(ForeignKey("pengguna.id_pengguna", ondelete="SET NULL"))
