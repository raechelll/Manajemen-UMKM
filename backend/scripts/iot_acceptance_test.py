"""Reversible MQTT -> consumer -> PostgreSQL -> alert acceptance test.

Run this only against a development device while its real hardware is offline.
All rows created by this script are removed again after the assertions finish.
"""

import argparse
import json
import sys
import time
from decimal import Decimal
from pathlib import Path

import paho.mqtt.client as mqtt
from sqlalchemy import text

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app.core.database import SessionLocal


def wait_until(check, timeout: float, label: str):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        result = check()
        if result:
            return result
        time.sleep(0.25)
    raise TimeoutError(f"Timeout saat menunggu {label}")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--host", default="mqtt")
    parser.add_argument("--port", type=int, default=1883)
    parser.add_argument("--username", default="")
    parser.add_argument("--password", default="")
    parser.add_argument("--device", required=True)
    parser.add_argument("--sensor", required=True)
    parser.add_argument("--normal-value", type=Decimal, default=Decimal("24.25"))
    parser.add_argument("--alert-value", type=Decimal, default=Decimal("80.25"))
    parser.add_argument("--threshold-min", type=Decimal, default=Decimal("0"))
    parser.add_argument("--threshold-max", type=Decimal, default=Decimal("50"))
    parser.add_argument("--timeout", type=float, default=12)
    args = parser.parse_args()

    device_code = args.device.upper()
    sensor_code = args.sensor.upper()
    created_readings: list[int] = []
    created_alerts: list[int] = []
    threshold_id: int | None = None

    with SessionLocal() as db:
        mapping = db.execute(
            text(
                """
                SELECT d.id_perangkat,d.status,d.waktu_terakhir_online,
                       d.heartbeat_terakhir,d.firmware_version,d.alasan_boot,
                       d.status_sensor,s.id_sensor
                FROM perangkat_iot d JOIN sensor s ON s.id_perangkat=d.id_perangkat
                WHERE d.kode_perangkat=:device AND s.kode_sensor=:sensor
                  AND d.deleted_at IS NULL AND s.deleted_at IS NULL AND s.is_aktif=true
                """
            ),
            {"device": device_code, "sensor": sensor_code},
        ).mappings().first()
        if not mapping:
            raise SystemExit("Mapping device/sensor belum terdaftar di website")
        device_id = mapping["id_perangkat"]
        sensor_id = mapping["id_sensor"]
        previous_status = mapping["status"]
        previous_seen = mapping["waktu_terakhir_online"]
        previous_heartbeat = mapping["heartbeat_terakhir"]
        previous_firmware = mapping["firmware_version"]
        previous_boot_reason = mapping["alasan_boot"]
        previous_sensor_status = mapping["status_sensor"]

        threshold_id = db.execute(
            text(
                """
                INSERT INTO ambang_sensor
                  (id_sensor,nilai_minimum,nilai_maksimum,berlaku_mulai)
                VALUES (:sensor,:minimum,:maximum,now())
                RETURNING id_ambang
                """
            ),
            {
                "sensor": sensor_id,
                "minimum": args.threshold_min,
                "maximum": args.threshold_max,
            },
        ).scalar_one()
        db.commit()

    client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2)
    client_started = False

    def publish(topic: str, payload: dict) -> None:
        info = client.publish(topic, json.dumps(payload), qos=1)
        info.wait_for_publish()
        if info.rc != mqtt.MQTT_ERR_SUCCESS:
            raise RuntimeError(f"Publish MQTT gagal dengan kode {info.rc}")

    def find_reading(value: Decimal):
        with SessionLocal() as db:
            return db.execute(
                text(
                    """
                    SELECT id_pembacaan FROM pembacaan_sensor
                    WHERE id_sensor=:sensor AND sumber_data='SIMULASI' AND nilai=:value
                      AND id_pembacaan<>ALL(:known)
                    ORDER BY id_pembacaan DESC LIMIT 1
                    """
                ),
                {
                    "sensor": sensor_id,
                    "value": value,
                    "known": created_readings or [0],
                },
            ).scalar_one_or_none()

    try:
        if args.username:
            client.username_pw_set(args.username, args.password)
        client.connect(args.host, args.port, 60)
        client.loop_start()
        client_started = True

        publish(
            f"iotumkm/{device_code}/heartbeat",
            {
                "status": "ONLINE",
                "source": "SIMULASI",
                "firmware_version": "ACCEPTANCE-1.0.0",
                "boot_reason": "ACCEPTANCE_TEST",
                "sensor_status": {sensor_code: "OK"},
            },
        )

        def heartbeat_received():
            with SessionLocal() as db:
                return db.execute(
                    text(
                        "SELECT 1 FROM perangkat_iot WHERE id_perangkat=:id "
                        "AND status='ONLINE' AND waktu_terakhir_online>COALESCE(:seen,'epoch') "
                        "AND firmware_version='ACCEPTANCE-1.0.0' "
                        "AND alasan_boot='ACCEPTANCE_TEST'"
                    ),
                    {"id": device_id, "seen": previous_seen},
                ).first()

        wait_until(heartbeat_received, args.timeout, "heartbeat perangkat")
        print("PASS heartbeat memperbarui perangkat menjadi ONLINE")

        topic = f"iotumkm/{device_code}/{sensor_code}"
        raw_test_value = Decimal("12345.67")
        publish(
            topic,
            {
                "value": float(args.normal_value),
                "raw_value": float(raw_test_value),
                "source": "SIMULASI",
            },
        )
        normal_id = wait_until(
            lambda: find_reading(args.normal_value),
            args.timeout,
            "pembacaan normal",
        )
        created_readings.append(normal_id)
        print("PASS pembacaan normal tersimpan di PostgreSQL")
        with SessionLocal() as db:
            stored_raw = db.execute(
                text(
                    "SELECT nilai_raw FROM pembacaan_sensor "
                    "WHERE id_pembacaan=:reading"
                ),
                {"reading": normal_id},
            ).scalar_one()
        if stored_raw != raw_test_value:
            raise AssertionError("Nilai mentah sensor tidak tersimpan dengan benar")
        print("PASS nilai mentah tersimpan tanpa mengganti nilai terkonversi")

        publish(topic, {"value": float(args.alert_value), "source": "SIMULASI"})
        alert_reading_id = wait_until(
            lambda: find_reading(args.alert_value),
            args.timeout,
            "pembacaan di luar ambang",
        )
        created_readings.append(alert_reading_id)

        def find_alert():
            with SessionLocal() as db:
                return db.execute(
                    text(
                        """
                        SELECT id_peringatan FROM peringatan_sensor
                        WHERE id_sensor=:sensor AND nilai=:value
                          AND jenis_peringatan='DI_ATAS_MAKSIMUM'
                          AND id_peringatan<>ALL(:known)
                        ORDER BY id_peringatan DESC LIMIT 1
                        """
                    ),
                    {
                        "sensor": sensor_id,
                        "value": args.alert_value,
                        "known": created_alerts or [0],
                    },
                ).scalar_one_or_none()

        alert_id = wait_until(find_alert, args.timeout, "peringatan sensor")
        created_alerts.append(alert_id)
        print("PASS threshold menghasilkan alert")
        print("PASS alur MQTT -> consumer -> PostgreSQL -> threshold -> alert")
    finally:
        if client_started:
            client.loop_stop()
            client.disconnect()
        with SessionLocal() as db:
            if created_alerts:
                db.execute(
                    text("DELETE FROM peringatan_sensor WHERE id_peringatan=ANY(:ids)"),
                    {"ids": created_alerts},
                )
            if created_readings:
                db.execute(
                    text("DELETE FROM pembacaan_sensor WHERE id_pembacaan=ANY(:ids)"),
                    {"ids": created_readings},
                )
            if threshold_id is not None:
                db.execute(
                    text("DELETE FROM ambang_sensor WHERE id_ambang=:id"),
                    {"id": threshold_id},
                )
            db.execute(
                text(
                    """
                    UPDATE perangkat_iot
                    SET status=:status,waktu_terakhir_online=:seen,
                        heartbeat_terakhir=:heartbeat,
                        firmware_version=:firmware,
                        alasan_boot=:boot_reason,
                        status_sensor=CAST(:sensor_status AS jsonb)
                    WHERE id_perangkat=:id
                    """
                ),
                {
                    "status": previous_status,
                    "seen": previous_seen,
                    "heartbeat": previous_heartbeat,
                    "firmware": previous_firmware,
                    "boot_reason": previous_boot_reason,
                    "sensor_status": json.dumps(previous_sensor_status or {}),
                    "id": device_id,
                },
            )
            db.commit()
        print("CLEANUP data uji dihapus dan status perangkat dikembalikan")


if __name__ == "__main__":
    main()
