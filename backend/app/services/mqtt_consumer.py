import json
import logging
from datetime import datetime, timedelta, timezone
from decimal import Decimal, InvalidOperation
from threading import Event, Thread

import paho.mqtt.client as mqtt
from sqlalchemy import text

from app.core.config import settings
from app.core.database import SessionLocal


logger = logging.getLogger(__name__)


class IoTMqttConsumer:
    def __init__(self) -> None:
        self.client = mqtt.Client(
            mqtt.CallbackAPIVersion.VERSION2,
            client_id="simpas-backend-consumer",
        )
        self.client.on_connect = self._on_connect
        self.client.on_disconnect = self._on_disconnect
        self.client.on_message = self._on_message
        self.client.reconnect_delay_set(min_delay=1, max_delay=60)
        self.started = False
        self.watchdog_stop = Event()
        self.watchdog_thread: Thread | None = None

    def start(self) -> None:
        if self.started:
            return
        try:
            if settings.mqtt_username:
                self.client.username_pw_set(settings.mqtt_username, settings.mqtt_password)
            self.client.connect_async(settings.mqtt_host, settings.mqtt_port, 60)
            self.client.loop_start()
            self.started = True
            self.watchdog_stop.clear()
            self._mark_stale_devices_offline()
            self.watchdog_thread = Thread(
                target=self._watchdog_loop,
                name="iot-device-watchdog",
                daemon=True,
            )
            self.watchdog_thread.start()
            logger.info("MQTT consumer started for iotumkm/+/+")
        except Exception:
            logger.exception("MQTT consumer could not start")

    def stop(self) -> None:
        if not self.started:
            return
        self.client.loop_stop()
        self.watchdog_stop.set()
        if self.watchdog_thread:
            self.watchdog_thread.join(timeout=2)
        try:
            self.client.disconnect()
        finally:
            self.started = False

    def _on_connect(self, client, userdata, flags, reason_code, properties) -> None:
        if reason_code == 0:
            client.subscribe("iotumkm/+/+", qos=1)
            logger.info("MQTT connected and subscribed")
        else:
            logger.warning("MQTT connection rejected: %s", reason_code)

    def _on_disconnect(self, client, userdata, disconnect_flags, reason_code, properties) -> None:
        if self.started:
            logger.warning("MQTT disconnected (%s); automatic reconnect is active", reason_code)

    def _on_message(self, client, userdata, message) -> None:
        # Retained snapshots may predate a reconnect by days.
        if getattr(message, "retain", False):
            return
        device_code = ""
        sensor_code = ""
        try:
            parts = message.topic.split("/")
            if len(parts) != 3 or parts[0] != "iotumkm":
                self._log_ingest_issue(message.topic, "MQTT_TOPIC_INVALID", "Topic MQTT tidak sesuai pola", message.payload)
                return
            device_code, sensor_code = parts[1].upper(), parts[2].upper()
            if sensor_code == "HEARTBEAT":
                self._heartbeat(device_code, message.payload)
                return
            raw = message.payload.decode("utf-8").strip()
            source = "IOT"
            message_id = None
            reading_time = None
            reading_status = "OK"
            if raw.startswith("{"):
                payload = json.loads(raw)
                reading_status = str(payload.get("status", "OK")).upper()
                if reading_status not in {"OK", "ERROR", "NO_DATA"}:
                    raise ValueError("invalid reading status")
                value = Decimal(str(payload["value"])) if reading_status == "OK" else None
                raw_value = (
                    Decimal(str(payload["raw_value"]))
                    if payload.get("raw_value") is not None
                    else None
                )
                requested_source = str(payload.get("source", "IOT")).upper()
                if requested_source not in {"IOT", "SIMULASI"}:
                    raise ValueError("invalid data source")
                source = requested_source
                message_id = str(payload.get("message_id", "")).strip()[:160] or None
                timestamp_value = payload.get("timestamp")
                if timestamp_value:
                    reading_time = datetime.fromisoformat(str(timestamp_value).replace("Z", "+00:00"))
                    if reading_time.tzinfo is None:
                        raise ValueError("timestamp must include timezone")
                    reading_time = reading_time.astimezone(timezone.utc)
            else:
                value = Decimal(raw)
                raw_value = None
            if (value is not None and not value.is_finite()) or (raw_value is not None and not raw_value.is_finite()):
                raise InvalidOperation
            self._store(
                device_code,
                sensor_code,
                value,
                source,
                raw_value,
                message_id=message_id,
                reading_time=reading_time,
                reading_status=reading_status,
                topic=message.topic,
            )
        except (InvalidOperation, ValueError, KeyError, json.JSONDecodeError) as exc:
            logger.warning("Ignoring invalid MQTT payload on %s", message.topic)
            self._log_ingest_issue(message.topic, "MQTT_PAYLOAD_INVALID", str(exc) or "Payload tidak valid", message.payload, device_code, sensor_code)
        except Exception:
            logger.exception("MQTT message processing failed for %s", message.topic)
            self._log_ingest_issue(message.topic, "MQTT_PROCESSING_FAILED", "Kesalahan internal saat memproses payload", message.payload, device_code, sensor_code)

    def _log_ingest_issue(
        self,
        topic: str,
        code: str,
        detail: str,
        payload: bytes | str,
        device_code: str = "",
        sensor_code: str = "",
    ) -> None:
        try:
            preview = payload.decode("utf-8", errors="replace") if isinstance(payload, bytes) else str(payload)
            with SessionLocal() as db:
                db.execute(text("""
                    INSERT INTO log_ingest_iot
                      (topic,kode_perangkat,kode_sensor,error_code,detail,payload_preview)
                    VALUES (:topic,:device,:sensor,:code,:detail,:payload)
                """), {"topic": topic[:255], "device": device_code[:80] or None,
                       "sensor": sensor_code[:80] or None, "code": code[:80],
                       "detail": detail[:1000], "payload": preview[:500]})
                db.commit()
        except Exception:
            logger.exception("Could not persist MQTT ingest issue %s", code)

    def _heartbeat(self, device_code: str, raw_payload: bytes) -> None:
        payload: dict = {}
        try:
            decoded = raw_payload.decode("utf-8").strip()
            if decoded.startswith("{"):
                candidate = json.loads(decoded)
                if isinstance(candidate, dict):
                    payload = candidate
        except (UnicodeDecodeError, json.JSONDecodeError):
            logger.warning("Invalid heartbeat JSON from %s", device_code)
            return

        reported_status = str(payload.get("status", "")).upper()
        if reported_status not in {"ONLINE", "OFFLINE"} or payload.get("source", "IOT") != "IOT":
            return
        is_offline = reported_status == "OFFLINE"
        sensor_status = payload.get("sensor_status", {})
        if not isinstance(sensor_status, dict):
            sensor_status = {}
        sensor_status = {
            str(code).upper()[:80]: str(status).upper()[:40]
            for code, status in sensor_status.items()
        }
        firmware_version = str(payload.get("firmware_version", ""))[:30] or None
        boot_reason = str(payload.get("boot_reason", ""))[:80] or None
        calibration = payload.get("calibration")
        if not isinstance(calibration, dict):
            calibration = None

        with SessionLocal() as db:
            device = db.execute(
                text(
                    """
                    UPDATE perangkat_iot
                    SET status=:status,
                        waktu_terakhir_online=CASE WHEN :offline THEN waktu_terakhir_online ELSE now() END,
                        heartbeat_terakhir=now(),
                        firmware_version=COALESCE(:firmware_version,firmware_version),
                        alasan_boot=COALESCE(:boot_reason,alasan_boot),
                        status_sensor=CASE WHEN CAST(:sensor_status AS jsonb)='{}'::jsonb
                                           THEN status_sensor ELSE CAST(:sensor_status AS jsonb) END
                    WHERE kode_perangkat=:device AND deleted_at IS NULL
                      AND status<>'NONAKTIF'
                    RETURNING id_perangkat
                    """
                ),
                {
                    "device": device_code,
                    "status": "OFFLINE" if is_offline else "ONLINE",
                    "offline": is_offline,
                    "firmware_version": firmware_version,
                    "boot_reason": boot_reason,
                    "sensor_status": json.dumps(sensor_status),
                },
            ).first()
            if not device:
                logger.warning(
                    "MQTT heartbeat ignored; device is not registered or inactive: %s",
                    device_code,
                )
                db.rollback()
                self._log_ingest_issue(
                    f"iotumkm/{device_code}/HEARTBEAT",
                    "MQTT_DEVICE_UNKNOWN",
                    "Heartbeat berasal dari perangkat yang tidak terdaftar atau nonaktif",
                    raw_payload,
                    device_code,
                    "HEARTBEAT",
                )
                return
            if calibration and not is_offline:
                sensor_code = str(calibration.get("sensor_code", "")).upper()
                try:
                    factor = Decimal(str(calibration.get("factor")))
                except (InvalidOperation, TypeError):
                    factor = None
                if sensor_code and factor is not None and factor.is_finite() and factor != 0:
                    db.execute(
                        text(
                            """
                            UPDATE sensor s
                            SET calibrated_at=CASE
                                  WHEN calibration_factor IS DISTINCT FROM :factor THEN now()
                                  ELSE COALESCE(calibrated_at,now()) END,
                                calibration_factor=:factor,
                                calibration_reference=:reference,
                                calibration_operator=:operator
                            FROM jenis_sensor j
                            WHERE s.id_jenis_sensor=j.id_jenis_sensor
                              AND s.id_perangkat=:device AND s.kode_sensor=:sensor
                              AND s.deleted_at IS NULL
                              AND (lower(j.nama_jenis) LIKE '%berat%'
                                   OR lower(j.nama_jenis) LIKE '%weight%')
                            """
                        ),
                        {
                            "device": device.id_perangkat,
                            "sensor": sensor_code,
                            "factor": factor,
                            "reference": str(calibration.get("reference", ""))[:255] or None,
                            "operator": str(calibration.get("operator", ""))[:120] or None,
                        },
                    )
            db.commit()

    def _store(
        self,
        device_code: str,
        sensor_code: str,
        value: Decimal | None,
        source: str,
        raw_value: Decimal | None = None,
        *,
        message_id: str | None = None,
        reading_time: datetime | None = None,
        reading_status: str = "OK",
        topic: str = "",
    ) -> None:
        with SessionLocal() as db:
            sensor = db.execute(
                text(
                    """
                    SELECT s.id_sensor,s.nama_sensor,j.nama_jenis,j.satuan_ukur,
                           d.id_perangkat,d.nama_perangkat,g.nama_gudang
                    FROM sensor s
                    JOIN jenis_sensor j ON j.id_jenis_sensor=s.id_jenis_sensor
                    JOIN perangkat_iot d ON d.id_perangkat=s.id_perangkat
                    JOIN gudang g ON g.id_gudang=d.id_gudang
                    WHERE d.kode_perangkat=:device AND s.kode_sensor=:sensor
                      AND d.deleted_at IS NULL AND s.deleted_at IS NULL
                      AND d.status<>'NONAKTIF'
                      AND s.is_aktif=true
                    """
                ),
                {"device": device_code, "sensor": sensor_code},
            ).mappings().first()
            if not sensor:
                device_exists = db.execute(
                    text("SELECT 1 FROM perangkat_iot WHERE kode_perangkat=:device AND deleted_at IS NULL"),
                    {"device": device_code},
                ).first()
                error_code = "MQTT_SENSOR_UNKNOWN" if device_exists else "MQTT_DEVICE_UNKNOWN"
                logger.warning(
                    "MQTT topic ignored; device/sensor is not registered: %s/%s",
                    device_code,
                    sensor_code,
                )
                self._log_ingest_issue(
                    topic or f"iotumkm/{device_code}/{sensor_code}",
                    error_code,
                    "Perangkat atau sensor tidak terdaftar, tidak aktif, atau tidak cocok",
                    "",
                    device_code,
                    sensor_code,
                )
                return
            if reading_status == "OK" and not self._value_in_valid_range(db, sensor["nama_jenis"], value):
                self._log_ingest_issue(
                    topic or f"iotumkm/{device_code}/{sensor_code}",
                    "MQTT_VALUE_OUT_OF_RANGE",
                    f"Nilai {value} di luar rentang valid untuk {sensor['nama_jenis']}",
                    "",
                    device_code,
                    sensor_code,
                )
                return
            timestamp = reading_time or datetime.now(timezone.utc)
            if timestamp > datetime.now(timezone.utc).replace(microsecond=0) + timedelta(minutes=5):
                self._log_ingest_issue(
                    topic or f"iotumkm/{device_code}/{sensor_code}",
                    "MQTT_TIMESTAMP_INVALID",
                    "Timestamp perangkat lebih dari lima menit di masa depan",
                    "",
                    device_code,
                    sensor_code,
                )
                return
            inserted = db.execute(
                text(
                    """
                    INSERT INTO pembacaan_sensor
                      (id_sensor,waktu_baca,waktu_diterima,nilai,nilai_raw,sumber_data,
                       message_id,status_pembacaan)
                    VALUES (:sensor,:reading_time,now(),:value,:raw_value,:source,
                            :message_id,:reading_status)
                    ON CONFLICT (message_id) WHERE message_id IS NOT NULL DO NOTHING
                    RETURNING id_pembacaan
                    """
                ),
                {
                    "sensor": sensor["id_sensor"],
                    "reading_time": timestamp,
                    "value": value,
                    "raw_value": raw_value,
                    "source": source,
                    "message_id": message_id,
                    "reading_status": reading_status,
                },
            ).first()
            if not inserted:
                logger.info("Duplicate MQTT message ignored: %s", message_id)
                db.rollback()
                return
            db.execute(
                text(
                    """
                    UPDATE perangkat_iot
                    SET status='ONLINE',
                        waktu_terakhir_online=GREATEST(COALESCE(waktu_terakhir_online,'epoch'),now()),
                        status_sensor=COALESCE(status_sensor,'{}'::jsonb) ||
                                      jsonb_build_object(
                                        CAST(:sensor_code AS text),
                                        CAST(:reading_status AS text)
                                      )
                    WHERE id_perangkat=:device AND :source='IOT'
                      AND status<>'NONAKTIF' AND deleted_at IS NULL
                      AND kode_perangkat=:device_code
                    """
                ),
                {"device": sensor["id_perangkat"], "sensor_code": sensor_code,
                 "reading_status": reading_status, "source": source, "device_code": device_code},
            )
            if reading_status != "OK":
                db.commit()
                logger.warning("Sensor %s/%s reported %s", device_code, sensor_code, reading_status)
                return
            threshold = db.execute(
                text(
                    """
                    SELECT nilai_minimum,nilai_maksimum FROM ambang_sensor
                    WHERE id_sensor=:sensor AND deleted_at IS NULL
                      AND berlaku_mulai<=now()
                      AND (berlaku_sampai IS NULL OR berlaku_sampai>now())
                    ORDER BY berlaku_mulai DESC,id_ambang DESC LIMIT 1
                    """
                ),
                {"sensor": sensor["id_sensor"]},
            ).mappings().first()
            warning_type = None
            limit_text = None
            if threshold and threshold["nilai_minimum"] is not None and value < threshold["nilai_minimum"]:
                warning_type = "DI_BAWAH_MINIMUM"
                limit_text = f"minimum {threshold['nilai_minimum']}"
            elif threshold and threshold["nilai_maksimum"] is not None and value > threshold["nilai_maksimum"]:
                warning_type = "DI_ATAS_MAKSIMUM"
                limit_text = f"maksimum {threshold['nilai_maksimum']}"
            if warning_type:
                existing = db.execute(
                    text(
                        """
                        SELECT 1 FROM peringatan_sensor
                        WHERE id_sensor=:sensor AND jenis_peringatan=:kind
                          AND sumber_data=:source
                          AND status IN ('BARU','DITANGANI')
                          AND waktu_peringatan>=now()-interval '15 minutes'
                        LIMIT 1
                        """
                    ),
                    {"sensor": sensor["id_sensor"], "kind": warning_type, "source": source},
                ).first()
                if not existing:
                    label = sensor["nama_sensor"] or sensor_code
                    message = (
                        f"{label} membaca {value} {sensor['satuan_ukur'] or ''}; "
                        f"melewati {limit_text}"
                    )
                    db.execute(
                        text(
                            """
                            INSERT INTO peringatan_sensor
                              (id_sensor,nilai,nilai_minimum,nilai_maksimum,
                               jenis_peringatan,pesan,status,sumber_data)
                            VALUES (:sensor,:value,:minimum,:maximum,:kind,:message,'BARU',:source)
                            """
                        ),
                        {
                            "sensor": sensor["id_sensor"],
                            "value": value,
                            "minimum": threshold["nilai_minimum"],
                            "maximum": threshold["nilai_maksimum"],
                            "kind": warning_type,
                            "message": message,
                            "source": source,
                        },
                    )
            db.commit()

    @staticmethod
    def _value_in_valid_range(db, sensor_type: str, value: Decimal | None) -> bool:
        if value is None or not value.is_finite():
            return False
        normalized = sensor_type.lower()
        prefix = None
        if "suhu" in normalized or "temperature" in normalized:
            prefix = "temperature"
        elif "kelembapan" in normalized or "humidity" in normalized:
            prefix = "humidity"
        elif "berat" in normalized or "weight" in normalized:
            prefix = "weight"
        if prefix is None:
            return True
        values = dict(db.execute(text("""
            SELECT kunci,nilai FROM pengaturan_sistem
            WHERE kunci IN (:minimum_key,:maximum_key)
        """), {"minimum_key": f"iot_validation_{prefix}_min",
               "maximum_key": f"iot_validation_{prefix}_max"}).all())
        try:
            minimum = Decimal(values.get(f"iot_validation_{prefix}_min", "-1000000"))
            maximum = Decimal(values.get(f"iot_validation_{prefix}_max", "1000000"))
        except InvalidOperation:
            logger.warning("Invalid sensor validation settings for %s", prefix)
            return False
        return minimum <= value <= maximum

    def _watchdog_loop(self) -> None:
        while not self.watchdog_stop.wait(15):
            self._mark_stale_devices_offline()

    def _mark_stale_devices_offline(self) -> None:
        try:
            with SessionLocal() as db:
                raw_minutes = db.execute(
                    text(
                        "SELECT nilai FROM pengaturan_sistem "
                        "WHERE kunci='iot_device_offline_minutes'"
                    )
                ).scalar_one_or_none()
                try:
                    minutes = min(1440, max(1, int(raw_minutes or 5)))
                except ValueError:
                    minutes = 5
                db.execute(
                    text(
                        """
                        UPDATE perangkat_iot SET status='OFFLINE'
                        WHERE status='ONLINE' AND deleted_at IS NULL
                          AND (waktu_terakhir_online IS NULL OR
                               waktu_terakhir_online < now() - make_interval(mins => :minutes))
                        """
                    ),
                    {"minutes": minutes},
                )
                db.commit()
        except Exception:
            logger.exception("IoT device watchdog failed")


mqtt_consumer = IoTMqttConsumer()
