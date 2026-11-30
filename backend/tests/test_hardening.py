"""Regressions for device presence, notifications and validation baselines."""
from datetime import date, timedelta
from decimal import Decimal
from types import SimpleNamespace
from uuid import uuid4

import numpy as np
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import text

from app.core.config import settings
from app.core.database import SessionLocal
from app.main import app
from app.services import notifications
from app.services.analytics_engine import evaluate_and_forecast
from app.services.mqtt_consumer import mqtt_consumer

pytestmark = pytest.mark.integration


@pytest.fixture(autouse=True)
def isolated_database():
    assert "iotumkm_validation_" in settings.database_url, "Use an isolated validation database"


def set_preferences(values):
    with SessionLocal() as db:
        for key, value in values.items():
            db.execute(text("""
                INSERT INTO pengaturan_sistem(kunci,nilai) VALUES (:key,:value)
                ON CONFLICT(kunci) DO UPDATE SET nilai=excluded.nilai
            """), {"key": key, "value": value})
        db.commit()


@pytest.fixture
def device():
    code = f"CHECK-{uuid4().hex[:12].upper()}"
    with SessionLocal() as db:
        warehouse = db.execute(text("SELECT id_gudang FROM gudang WHERE deleted_at IS NULL LIMIT 1")).scalar_one()
        kind = db.execute(text("SELECT id_jenis_sensor FROM jenis_sensor WHERE nama_jenis='Suhu' LIMIT 1")).scalar_one()
        device_id = db.execute(text("""
            INSERT INTO perangkat_iot(id_gudang,kode_perangkat,nama_perangkat,status)
            VALUES (:warehouse,:code,:code,'OFFLINE') RETURNING id_perangkat
        """), {"warehouse": warehouse, "code": code}).scalar_one()
        db.execute(text("""
            INSERT INTO sensor(id_perangkat,id_jenis_sensor,kode_sensor,nama_sensor,is_aktif)
            VALUES (:device,:kind,:code,:code,true)
        """), {"device": device_id, "kind": kind, "code": code})
        db.commit()
    return device_id, warehouse, code


def device_state(device_id):
    with SessionLocal() as db:
        return db.execute(text("""
            SELECT status,waktu_terakhir_online,heartbeat_terakhir,status_sensor
            FROM perangkat_iot WHERE id_perangkat=:id
        """), {"id": device_id}).mappings().one()


def test_real_presence_simulation_retained_lwt_and_watchdog(device):
    device_id, _, code = device
    initial = device_state(device_id)
    mqtt_consumer._store(code, code, Decimal("25"), "SIMULASI")
    assert device_state(device_id) == initial
    mqtt_consumer._heartbeat(code, b"{}")
    mqtt_consumer._heartbeat(code, b'{"status":"ONLINE","source":"SIMULASI"}')
    assert device_state(device_id) == initial
    mqtt_consumer._on_message(None, None, SimpleNamespace(
        topic=f"iotumkm/{code}/heartbeat", retain=True, payload=b'{"status":"ONLINE","source":"IOT"}'))
    assert device_state(device_id) == initial
    mqtt_consumer._heartbeat(code, b'{"status":"ONLINE","source":"IOT"}')
    online = device_state(device_id)
    assert online["status"] == "ONLINE" and online["waktu_terakhir_online"] is not None
    mqtt_consumer._heartbeat(code, b'{"status":"OFFLINE","source":"IOT"}')
    assert device_state(device_id)["status"] == "OFFLINE"
    assert device_state(device_id)["waktu_terakhir_online"] == online["waktu_terakhir_online"]
    mqtt_consumer._store(code, code, Decimal("26"), "IOT")
    assert device_state(device_id)["status"] == "ONLINE"
    with SessionLocal() as db:
        db.execute(text("UPDATE perangkat_iot SET waktu_terakhir_online=now()-interval '2 days' WHERE id_perangkat=:id"), {"id": device_id})
        db.commit()
    mqtt_consumer._mark_stale_devices_offline()
    assert device_state(device_id)["status"] == "OFFLINE"


def test_operator_cannot_fake_online_or_override_disabled_device(device):
    device_id, warehouse, code = device
    client = TestClient(app)
    assert client.post("/auth/login", json={"email": "admin@iotumkm.local", "password": "admin123"}).status_code == 200
    payload = {"id_gudang": warehouse, "kode_perangkat": code, "nama_perangkat": code, "status": "ONLINE"}
    assert client.put(f"/iot/devices/{device_id}", json=payload).status_code == 200
    assert device_state(device_id)["status"] == "OFFLINE"
    payload["status"] = "NONAKTIF"
    assert client.put(f"/iot/devices/{device_id}", json=payload).status_code == 200
    mqtt_consumer._heartbeat(code, b'{"status":"ONLINE","source":"IOT"}')
    mqtt_consumer._store(code, code, Decimal("26"), "IOT")
    assert device_state(device_id)["status"] == "NONAKTIF"
    payload["status"] = "ONLINE"
    assert client.put(f"/iot/devices/{device_id}", json=payload).status_code == 200
    assert device_state(device_id)["status"] == "OFFLINE"


def test_admin_revoked_iot_permission_is_enforced_without_relogin(device):
    device_id, _, _ = device
    client = TestClient(app)
    assert client.post("/auth/login", json={"email": "staff@iotumkm.local", "password": "demo1234"}).status_code == 200
    with SessionLocal() as db:
        role = db.execute(text("SELECT id_role FROM role WHERE nama_role='ADMIN'")).scalar_one()
        permissions = list(db.execute(text("SELECT id_permission FROM role_permission WHERE id_role=:id"), {"id": role}).scalars())
        db.execute(text("DELETE FROM role_permission WHERE id_role=:id"), {"id": role})
        db.commit()
    try:
        assert client.get("/iot/devices").status_code == 403
        assert client.get("/iot/devices?deleted=true").status_code == 403
        assert client.delete(f"/iot/devices/{device_id}").status_code == 403
    finally:
        with SessionLocal() as db:
            for permission in permissions:
                db.execute(text("INSERT INTO role_permission(id_role,id_permission) VALUES (:role,:permission) ON CONFLICT DO NOTHING"), {"role": role, "permission": permission})
            db.commit()


@pytest.fixture
def notification_preferences():
    with SessionLocal() as db:
        old = dict(db.execute(text("SELECT kunci,nilai FROM pengaturan_sistem")).all())
        db.execute(text("DELETE FROM notifikasi_email"))
        db.commit()
    set_preferences({
        "notification_worker_enabled": "true", "notification_email_enabled": "true",
        "notify_low_stock": "true", "notify_iot_alerts": "true", "daily_digest": "true",
        "support_email": "delivery@example.test",
    })
    yield
    with SessionLocal() as db:
        db.execute(text("DELETE FROM notifikasi_email"))
        db.execute(text("DELETE FROM pengaturan_sistem WHERE kunci='notification_worker_enabled'"))
        db.commit()
    set_preferences(old)


def test_notifications_deduplicate_honor_toggles_and_retry(notification_preferences, monkeypatch):
    monkeypatch.setattr(settings, "smtp_host", "test-smtp")
    sent = []
    monkeypatch.setattr(notifications, "send_email", lambda *args: sent.append(args))
    notifications.collect_notifications()
    with SessionLocal() as db:
        initial_count = db.execute(text("SELECT count(*) FROM notifikasi_email")).scalar_one()
    assert initial_count > 0
    notifications.collect_notifications()
    with SessionLocal() as db:
        assert db.execute(text("SELECT count(*) FROM notifikasi_email")).scalar_one() == initial_count
    assert notifications.deliver_notification()
    assert len(sent) == 1 and sent[0][0] == "delivery@example.test"
    set_preferences({"notification_worker_enabled": "false"})
    assert notifications.deliver_notification() or initial_count == 1
    assert len(sent) == 1
    set_preferences({"notification_worker_enabled": "true"})
    with SessionLocal() as db:
        db.execute(text("""
            INSERT INTO notifikasi_email(event_key,category,recipient,subject,body)
            VALUES ('retry-check','DAILY','delivery@example.test','test','test')
        """))
        db.execute(text("UPDATE notifikasi_email SET status='CANCELLED' WHERE event_key<>'retry-check'"))
        db.commit()

    def fail(*args):
        raise OSError("SMTP unavailable")
    monkeypatch.setattr(notifications, "send_email", fail)
    for attempt in range(1, 4):
        assert notifications.deliver_notification()
        with SessionLocal() as db:
            result = db.execute(text("SELECT * FROM notifikasi_email WHERE event_key='retry-check'")).mappings().one()
            assert result["status"] == "FAILED" and result["attempts"] == attempt and result["error"]
            assert not notifications.deliver_notification()
            db.execute(text("UPDATE notifikasi_email SET attempted_at=now()-interval '6 minutes' WHERE event_key='retry-check'"))
            db.commit()
    assert not notifications.deliver_notification()


def test_simple_baseline_uses_training_only_for_each_fold():
    values = np.arange(1, 57, dtype=float)
    dates = [date(2026, 1, 1) + timedelta(days=i) for i in range(len(values))]
    result = evaluate_and_forecast(values, dates, 7, "LINEAR_REGRESSION")
    errors = []
    for fold in result.metadata["folds"]:
        start = fold["training_size"]
        end = start + fold["testing_size"]
        prediction = np.mean(values[start - 7:start])
        errors.extend(np.abs(values[start:end] - prediction))
    baseline = result.metadata["baseline"]
    assert baseline["mae"] == round(float(np.mean(errors)), 4)
    assert baseline["model_beats_baseline"] is True
    assert baseline["mae_improvement_percent"] > 0


def test_iot_notifications_exclude_simulation_and_respect_category(device, notification_preferences):
    device_id, _, code = device
    with SessionLocal() as db:
        sensor = db.execute(text("SELECT id_sensor FROM sensor WHERE id_perangkat=:id"), {"id": device_id}).scalar_one()
        db.execute(text("INSERT INTO ambang_sensor(id_sensor,nilai_maksimum,berlaku_mulai) VALUES (:id,30,now()-interval '1 minute')"), {"id": sensor})
        db.commit()
    mqtt_consumer._store(code, code, Decimal("35"), "SIMULASI")
    mqtt_consumer._store(code, code, Decimal("36"), "IOT")
    with SessionLocal() as db:
        alerts = db.execute(text("SELECT id_peringatan,sumber_data FROM peringatan_sensor WHERE id_sensor=:id ORDER BY id_peringatan"), {"id": sensor}).all()
    assert len(alerts) == 2
    set_preferences({"notify_iot_alerts": "false"})
    notifications.collect_notifications()
    with SessionLocal() as db:
        assert db.execute(text("SELECT count(*) FROM notifikasi_email WHERE category='IOT_ALERT'")).scalar_one() == 0
    set_preferences({"notify_iot_alerts": "true"})
    notifications.collect_notifications()
    with SessionLocal() as db:
        keys = set(db.execute(text("SELECT event_key FROM notifikasi_email WHERE category='IOT_ALERT'")).scalars())
    assert f"iot:{alerts[0].id_peringatan}" not in keys
    assert f"iot:{alerts[1].id_peringatan}" in keys


def test_missing_smtp_is_reported_without_sending(notification_preferences, monkeypatch):
    monkeypatch.setattr(settings, "smtp_host", None)
    calls = []
    monkeypatch.setattr(notifications, "send_email", lambda *args: calls.append(args))
    notifications.collect_notifications()
    assert notifications.deliver_notification()
    assert not calls
    with SessionLocal() as db:
        row = db.execute(text("SELECT status,error FROM notifikasi_email ORDER BY id LIMIT 1")).mappings().one()
    assert row["status"] == "FAILED" and "SMTP" in row["error"]
