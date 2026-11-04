from datetime import date
from typing import Any

from pydantic import BaseModel, Field, model_validator


class PredictionModelIn(BaseModel):
    nama_model: str = Field(min_length=3, max_length=120)
    algoritma: str = Field(pattern="^(LINEAR_REGRESSION|RANDOM_FOREST|ARIMA)$")
    versi: str = Field(min_length=1, max_length=30)
    parameter_model: dict[str, Any] = Field(default_factory=dict)
    is_aktif: bool = True


class PredictionRunIn(BaseModel):
    id_model: int
    id_produk: int | None = None
    data_mulai: date
    data_sampai: date
    horizon_hari: int = Field(ge=1, le=365)

    @model_validator(mode="after")
    def validate_dates(self):
        if self.data_sampai < self.data_mulai:
            raise ValueError("Tanggal selesai harus setelah tanggal mulai")
        if (self.data_sampai - self.data_mulai).days + 1 < 14:
            raise ValueError("Rentang data historis minimal 14 hari")
        return self


class RestockStatusIn(BaseModel):
    status: str = Field(pattern="^(DISETUJUI|DITOLAK)$")


class RestockPurchaseIn(BaseModel):
    id_gudang: int
