from datetime import date
from decimal import Decimal

from pydantic import BaseModel, Field, model_validator


class SaleItemIn(BaseModel):
    id_produk: int
    jumlah: Decimal = Field(gt=0)
    harga_satuan: Decimal = Field(ge=0)


class SaleIn(BaseModel):
    id_pelanggan: int | None = None
    id_gudang: int
    tanggal_penjualan: date
    catatan: str | None = None
    items: list[SaleItemIn] = Field(min_length=1)

    @model_validator(mode="after")
    def unique_products(self):
        product_ids = [item.id_produk for item in self.items]
        if len(product_ids) != len(set(product_ids)):
            raise ValueError("Produk yang sama tidak boleh ditambahkan dua kali")
        return self
