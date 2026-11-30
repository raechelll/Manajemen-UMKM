from datetime import date

from fastapi import HTTPException


def validate_date_range(date_from: date | None, date_to: date | None) -> None:
    if date_from is not None and date_to is not None and date_from > date_to:
        raise HTTPException(422, "Tanggal mulai tidak boleh melewati tanggal selesai")


def sort_order(value: str, choices: dict[str, str], default: str) -> str:
    if not value:
        return default
    if value not in choices:
        raise HTTPException(422, "Pilihan pengurutan tidak valid")
    return choices[value]
