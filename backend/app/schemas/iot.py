from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, Field, model_validator


class DeviceIn(BaseModel):
    id_gudang: int
    kode_perangkat: str = Field(min_length=2, max_length=50)
    nama_perangkat: str = Field(min_length=2, max_length=120)
    tipe_perangkat: str | None = Field(default=None, max_length=100)
    status: str = Field(pattern="^(ONLINE|OFFLINE|GANGGUAN|NONAKTIF)$")


class SensorIn(BaseModel):
    id_perangkat: int
    id_jenis_sensor: int
    id_produk: int | None = None
    kode_sensor: str = Field(min_length=2, max_length=50)
    nama_sensor: str | None = Field(default=None, max_length=120)
    is_aktif: bool = True


class ThresholdIn(BaseModel):
    id_sensor: int
    nilai_minimum: Decimal | None = None
    nilai_maksimum: Decimal | None = None
    berlaku_mulai: datetime | None = None
    berlaku_sampai: datetime | None = None

    @model_validator(mode="after")
    def validate_range(self):
        if self.nilai_minimum is None and self.nilai_maksimum is None:
            raise ValueError("Minimum atau maksimum harus diisi")
        if (
            self.nilai_minimum is not None
            and self.nilai_maksimum is not None
            and self.nilai_minimum > self.nilai_maksimum
        ):
            raise ValueError("Nilai minimum tidak boleh melebihi maksimum")
        if (
            self.berlaku_mulai is not None
            and self.berlaku_sampai is not None
            and self.berlaku_sampai <= self.berlaku_mulai
        ):
            raise ValueError("Waktu selesai harus setelah waktu mulai")
        return self


class AlertStatusIn(BaseModel):
    status: str = Field(pattern="^(BARU|DITANGANI|SELESAI)$")
    catatan: str | None = None
