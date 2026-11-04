from decimal import Decimal

from pydantic import BaseModel, ConfigDict, Field


class CategoryIn(BaseModel):
    nama_kategori: str = Field(min_length=2, max_length=100)


class UnitIn(BaseModel):
    nama_satuan: str = Field(min_length=2, max_length=50)
    simbol: str | None = Field(default=None, max_length=20)


class ContactIn(BaseModel):
    nama: str = Field(min_length=2, max_length=150)
    telepon: str | None = Field(default=None, max_length=30)
    email: str | None = Field(default=None, max_length=100)
    alamat: str | None = None


class WarehouseIn(BaseModel):
    nama_gudang: str = Field(min_length=2, max_length=100)
    alamat: str | None = None
    keterangan: str | None = None


class ProductIn(BaseModel):
    kode_produk: str = Field(min_length=2, max_length=30)
    nama_produk: str = Field(min_length=2, max_length=150)
    id_kategori: int
    id_satuan: int
    jenis_produk: str = Field(pattern="^(BAHAN_BAKU|BARANG_JADI|KEMASAN)$")
    stok_minimum: Decimal = Field(ge=0)
    is_aktif: bool = True


class ProductStatusIn(BaseModel):
    is_aktif: bool


class SupplierProductIn(BaseModel):
    id_produk: int
    harga_beli: Decimal | None = Field(default=None, ge=0)
    lead_time_hari: int = Field(default=0, ge=0)
    is_supplier_utama: bool = False


class ProductOut(BaseModel):
    id_produk: int
    kode_produk: str
    nama_produk: str
    jenis_produk: str
    stok_minimum: Decimal
    is_aktif: bool
    id_kategori: int
    id_satuan: int
    kategori: str
    satuan: str
    model_config = ConfigDict(from_attributes=True)
