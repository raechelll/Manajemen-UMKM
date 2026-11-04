"""Reversible verification of the configured IoT offline watchdog rule."""

import argparse
import sys
from pathlib import Path

from sqlalchemy import text

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app.core.database import SessionLocal
from app.services.mqtt_consumer import mqtt_consumer


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--device", required=True)
    args = parser.parse_args()
    device_code = args.device.upper()

    with SessionLocal() as db:
        device = db.execute(
            text(
                """
                SELECT id_perangkat,status,waktu_terakhir_online
                FROM perangkat_iot
                WHERE kode_perangkat=:device AND deleted_at IS NULL
                """
            ),
            {"device": device_code},
        ).mappings().first()
        if not device:
            raise SystemExit("Perangkat tidak ditemukan")
        device_id = device["id_perangkat"]
        previous_status = device["status"]
        previous_seen = device["waktu_terakhir_online"]
        db.execute(
            text(
                """
                UPDATE perangkat_iot
                SET status='ONLINE',waktu_terakhir_online=now()-interval '2 days'
                WHERE id_perangkat=:id
                """
            ),
            {"id": device_id},
        )
        db.commit()

    try:
        mqtt_consumer._mark_stale_devices_offline()
        with SessionLocal() as db:
            status = db.execute(
                text("SELECT status FROM perangkat_iot WHERE id_perangkat=:id"),
                {"id": device_id},
            ).scalar_one()
        if status != "OFFLINE":
            raise AssertionError(f"Watchdog gagal: status perangkat menjadi {status}")
        print("PASS watchdog mengubah perangkat stale menjadi OFFLINE")
    finally:
        with SessionLocal() as db:
            db.execute(
                text(
                    """
                    UPDATE perangkat_iot SET status=:status,waktu_terakhir_online=:seen
                    WHERE id_perangkat=:id
                    """
                ),
                {
                    "status": previous_status,
                    "seen": previous_seen,
                    "id": device_id,
                },
            )
            db.commit()
        print("CLEANUP status dan waktu perangkat dikembalikan")


if __name__ == "__main__":
    main()
