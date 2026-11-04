from decimal import Decimal
from typing import Literal

from pydantic import BaseModel, Field, model_validator


class IoTStockToleranceIn(BaseModel):
    toleransi_iot_persen: Decimal | None = Field(default=None, gt=0, le=100)
    batas_kritis_iot_persen: Decimal | None = Field(default=None, gt=0, le=100)

    @model_validator(mode="after")
    def validate_limits(self):
        if (
            self.toleransi_iot_persen is not None
            and self.batas_kritis_iot_persen is not None
            and self.batas_kritis_iot_persen <= self.toleransi_iot_persen
        ):
            raise ValueError("Batas kritis harus lebih besar daripada toleransi normal")
        return self


class AdjustmentIn(BaseModel):
    id_produk: int
    id_gudang: int
    jenis_penyesuaian: Literal["PENYESUAIAN_MASUK", "PENYESUAIAN_KELUAR"]
    jumlah: Decimal = Field(gt=0)
    alasan: Literal["STOK_AWAL", "STOCK_OPNAME", "BARANG_RUSAK", "BARANG_HILANG", "KESALAHAN_PENCATATAN", "KOREKSI_FISIK", "LAINNYA"]
    catatan: str | None = Field(default=None, max_length=500)
