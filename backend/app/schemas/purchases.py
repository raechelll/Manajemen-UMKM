from datetime import date
from decimal import Decimal

from pydantic import BaseModel, Field, model_validator


class PurchaseItemIn(BaseModel):
    id_produk: int
    jumlah: Decimal = Field(gt=0)
    harga_satuan: Decimal = Field(ge=0)


class PurchaseIn(BaseModel):
    id_supplier: int
    id_gudang: int
    tanggal_pembelian: date
    catatan: str | None = None
    items: list[PurchaseItemIn] = Field(min_length=1)

    @model_validator(mode="after")
    def unique_products(self):
        product_ids = [item.id_produk for item in self.items]
        if len(product_ids) != len(set(product_ids)):
            raise ValueError("Produk yang sama tidak boleh ditambahkan dua kali")
        return self


class ReceiptItemIn(BaseModel):
    id_detail_pembelian: int
    jumlah_diterima: Decimal = Field(gt=0)


class ReceiptIn(BaseModel):
    id_pembelian: int
    tanggal_penerimaan: date
    catatan: str | None = None
    items: list[ReceiptItemIn] = Field(min_length=1)

    @model_validator(mode="after")
    def unique_details(self):
        detail_ids = [item.id_detail_pembelian for item in self.items]
        if len(detail_ids) != len(set(detail_ids)):
            raise ValueError("Item penerimaan tidak boleh duplikat")
        return self
