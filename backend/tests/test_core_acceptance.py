from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor
from datetime import date, datetime, timedelta, timezone
from decimal import Decimal
from types import SimpleNamespace
from uuid import uuid4

import jwt
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import text

from app.core.database import SessionLocal
from app.core.config import settings
from app.main import app
from app.routers import database_admin
from app.services.mqtt_consumer import mqtt_consumer


pytestmark = pytest.mark.integration


def client_for(email: str, password: str = "demo1234") -> TestClient:
    client = TestClient(app)
    response = client.post("/auth/login", json={"email": email, "password": password})
    assert response.status_code == 200, response.text
    return client


def ids() -> dict[str, int]:
    with SessionLocal() as db:
        return {
            "supplier": db.execute(text("SELECT id_supplier FROM supplier WHERE deleted_at IS NULL ORDER BY id_supplier LIMIT 1")).scalar_one(),
            "warehouse": db.execute(text("SELECT id_gudang FROM gudang WHERE deleted_at IS NULL ORDER BY id_gudang LIMIT 1")).scalar_one(),
            "category": db.execute(text("SELECT id_kategori FROM kategori_produk WHERE deleted_at IS NULL ORDER BY id_kategori LIMIT 1")).scalar_one(),
            "unit": db.execute(text("SELECT id_satuan FROM satuan WHERE deleted_at IS NULL ORDER BY id_satuan LIMIT 1")).scalar_one(),
        }


def create_test_product(label: str, minimum_stock: int = 0) -> tuple[int, dict[str, int]]:
    refs = ids()
    code = f"T-{label[:4].upper()}-{uuid4().hex[:8]}"
    with SessionLocal() as db:
        product = db.execute(text("""
            INSERT INTO produk
              (id_kategori,id_satuan,kode_produk,nama_produk,jenis_produk,stok_minimum,is_aktif)
            VALUES (:category,:unit,:code,:name,'BAHAN_BAKU',:minimum,true)
            RETURNING id_produk
        """), {**refs, "code": code, "name": f"Acceptance {label} {code}", "minimum": minimum_stock}).scalar_one()
        db.execute(text("""
            INSERT INTO supplier_produk
              (id_supplier,id_produk,harga_beli,lead_time_hari,is_supplier_utama)
            VALUES (:supplier,:product,1000,1,true)
        """), {"supplier": refs["supplier"], "product": product})
        db.commit()
    return product, refs


def create_and_submit_purchase(client: TestClient, product: int, refs: dict[str, int], quantity: int) -> tuple[int, int]:
    payload = {
        "id_supplier": refs["supplier"],
        "id_gudang": refs["warehouse"],
        "tanggal_pembelian": date.today().isoformat(),
        "catatan": "Automated acceptance test",
        "items": [{"id_produk": product, "jumlah": quantity, "harga_satuan": 1000}],
    }
    created = client.post("/purchases", json=payload)
    assert created.status_code == 201, created.text
    purchase = created.json()["id_pembelian"]
    submitted = client.post(f"/purchases/{purchase}/submit")
    assert submitted.status_code == 200, submitted.text
    detail = client.get(f"/purchases/{purchase}").json()["items"][0]["id_detail_pembelian"]
    return purchase, detail


def receive(client: TestClient, purchase: int, detail: int, quantity: int):
    return client.post("/receipts", json={
        "id_pembelian": purchase,
        "tanggal_penerimaan": date.today().isoformat(),
        "catatan": "Automated acceptance test",
        "items": [{"id_detail_pembelian": detail, "jumlah_diterima": quantity}],
    })


def stock_of(product: int, warehouse: int) -> Decimal:
    with SessionLocal() as db:
        return db.execute(text("""
            SELECT COALESCE(SUM(CASE
              WHEN jenis_pergerakan IN ('MASUK','PENYESUAIAN_MASUK') THEN jumlah
              ELSE -jumlah END),0)
            FROM pergerakan_stok WHERE id_produk=:product AND id_gudang=:warehouse
        """), {"product": product, "warehouse": warehouse}).scalar_one()


def test_partial_receipt_and_over_receive_are_transactional() -> None:
    product, refs = create_test_product("partial")
    purchasing = client_for("purchasing@iotumkm.local")
    warehouse = client_for("gudang@iotumkm.local")
    purchase, detail = create_and_submit_purchase(purchasing, product, refs, 10)

    first = receive(warehouse, purchase, detail, 4)
    assert first.status_code == 201, first.text
    assert first.json()["purchase_status"] == "DIPESAN"
    assert stock_of(product, refs["warehouse"]) == Decimal("4")

    second = receive(warehouse, purchase, detail, 6)
    assert second.status_code == 201, second.text
    assert second.json()["purchase_status"] == "DITERIMA"
    assert stock_of(product, refs["warehouse"]) == Decimal("10")

    rejected = receive(warehouse, purchase, detail, 1)
    assert rejected.status_code == 409
    assert stock_of(product, refs["warehouse"]) == Decimal("10")
    with SessionLocal() as db:
        assert db.execute(text("SELECT count(*) FROM pergerakan_stok WHERE id_produk=:product"), {"product": product}).scalar_one() == 2


def test_concurrent_receipts_cannot_exceed_purchase() -> None:
    product, refs = create_test_product("receipt-race")
    purchasing = client_for("purchasing@iotumkm.local")
    purchase, detail = create_and_submit_purchase(purchasing, product, refs, 5)

    def submit() -> int:
        return receive(client_for("gudang@iotumkm.local"), purchase, detail, 3).status_code

    with ThreadPoolExecutor(max_workers=2) as pool:
        statuses = list(pool.map(lambda _: submit(), range(2)))
    assert sorted(statuses) == [201, 409]
    assert stock_of(product, refs["warehouse"]) == Decimal("3")


def test_concurrent_sales_never_make_stock_negative_and_completion_is_idempotent() -> None:
    product, refs = create_test_product("sale-race")
    purchasing = client_for("purchasing@iotumkm.local")
    warehouse = client_for("gudang@iotumkm.local")
    purchase, detail = create_and_submit_purchase(purchasing, product, refs, 10)
    assert receive(warehouse, purchase, detail, 10).status_code == 201

    owner = client_for("owner@iotumkm.local")
    sale_payload = {
        "id_pelanggan": None,
        "id_gudang": refs["warehouse"],
        "tanggal_penjualan": date.today().isoformat(),
        "catatan": "Concurrent sale acceptance test",
        "items": [{"id_produk": product, "jumlah": 8, "harga_satuan": 2000}],
    }
    sales = []
    for _ in range(2):
        response = owner.post("/sales", json=sale_payload)
        assert response.status_code == 201, response.text
        sales.append(response.json()["id_penjualan"])

    def complete(sale: int) -> tuple[int, dict]:
        response = client_for("owner@iotumkm.local").post(f"/sales/{sale}/complete")
        return response.status_code, response.json()

    with ThreadPoolExecutor(max_workers=2) as pool:
        results = list(pool.map(complete, sales))
    assert sorted(status for status, _ in results) == [200, 409]
    assert stock_of(product, refs["warehouse"]) == Decimal("2")
    winner = sales[[status for status, _ in results].index(200)]
    assert owner.post(f"/sales/{winner}/complete").status_code == 409
    with SessionLocal() as db:
        assert db.execute(text("""
            SELECT count(*) FROM pergerakan_stok
            WHERE id_produk=:product AND jenis_pergerakan='KELUAR'
        """), {"product": product}).scalar_one() == 1


def test_rbac_session_refresh_and_superadmin_protection() -> None:
    anonymous = TestClient(app)
    anonymous.cookies.set("access_token", "invalid-token")
    assert anonymous.get("/auth/me").status_code == 401
    expired = jwt.encode(
        {"sub": "1", "exp": datetime.now(timezone.utc) - timedelta(minutes=1)},
        settings.jwt_secret_key,
        algorithm=settings.jwt_algorithm,
    )
    expired_client = TestClient(app)
    expired_client.cookies.set("access_token", expired)
    assert expired_client.get("/auth/me").status_code == 401

    refs = ids()
    with SessionLocal() as db:
        product = db.execute(text("""
            SELECT sp.id_produk FROM supplier_produk sp
            JOIN produk p ON p.id_produk=sp.id_produk
            WHERE sp.id_supplier=:supplier AND p.deleted_at IS NULL
            ORDER BY sp.id_produk LIMIT 1
        """), {"supplier": refs["supplier"]}).scalar_one()
    purchase_payload = {
        "id_supplier": refs["supplier"],
        "id_gudang": refs["warehouse"],
        "tanggal_pembelian": date.today().isoformat(),
        "items": [{"id_produk": product, "jumlah": 1, "harga_satuan": 1000}],
    }
    sale_payload = {
        "id_pelanggan": None,
        "id_gudang": refs["warehouse"],
        "tanggal_penjualan": date.today().isoformat(),
        "items": [{"id_produk": product, "jumlah": 1, "harga_satuan": 2000}],
    }
    owner = client_for("owner@iotumkm.local")
    assert owner.post("/purchases", json=purchase_payload).status_code == 403
    warehouse = client_for("gudang@iotumkm.local")
    assert warehouse.get("/users").status_code == 403

    admin = client_for("admin@iotumkm.local", "admin123")
    me = admin.get("/auth/me").json()
    superadmin_id = me["id_pengguna"]
    assert admin.delete(f"/users/{superadmin_id}").status_code == 409
    assert admin.delete(f"/users/{superadmin_id}/permanent").status_code == 409

    refreshed = client_for("owner@iotumkm.local")
    with SessionLocal() as db:
        analyst_role = db.execute(text("SELECT id_role FROM role WHERE nama_role='DATA_ANALYST'")).scalar_one()
        owner_role = db.execute(text("SELECT id_role FROM role WHERE nama_role='OWNER'")).scalar_one()
        owner_id = db.execute(text("SELECT id_pengguna FROM pengguna WHERE email='owner@iotumkm.local'")).scalar_one()
        db.execute(text("UPDATE pengguna SET id_role=:role WHERE id_pengguna=:id"), {"role": analyst_role, "id": owner_id})
        db.commit()
    try:
        assert refreshed.post("/sales", json=sale_payload).status_code == 403
    finally:
        with SessionLocal() as db:
            db.execute(text("UPDATE pengguna SET id_role=:role WHERE email='owner@iotumkm.local'"), {"role": owner_role})
            db.commit()

    disabled = client_for("owner@iotumkm.local")
    with SessionLocal() as db:
        db.execute(text("UPDATE pengguna SET is_aktif=false WHERE email='owner@iotumkm.local'"))
        db.commit()
    try:
        assert disabled.get("/auth/me").status_code == 401
    finally:
        with SessionLocal() as db:
            db.execute(text("UPDATE pengguna SET is_aktif=true WHERE email='owner@iotumkm.local'"))
            db.commit()

    deleted = client_for("owner@iotumkm.local")
    with SessionLocal() as db:
        db.execute(text("UPDATE pengguna SET deleted_at=now() WHERE email='owner@iotumkm.local'"))
        db.commit()
    try:
        assert deleted.get("/auth/me").status_code == 401
    finally:
        with SessionLocal() as db:
            db.execute(text("UPDATE pengguna SET deleted_at=NULL WHERE email='owner@iotumkm.local'"))
            db.commit()

    assert admin.post("/auth/logout").status_code == 200
    assert admin.get("/auth/me").status_code == 401


def test_full_supply_chain_prediction_restock_cycle() -> None:
    product, refs = create_test_product("end-to-end", minimum_stock=60)
    purchasing = client_for("purchasing@iotumkm.local")
    warehouse = client_for("gudang@iotumkm.local")
    owner = client_for("owner@iotumkm.local")
    analyst = client_for("analyst@iotumkm.local")

    purchase, detail = create_and_submit_purchase(purchasing, product, refs, 50)
    assert stock_of(product, refs["warehouse"]) == Decimal("0")
    assert receive(warehouse, purchase, detail, 50).status_code == 201
    assert stock_of(product, refs["warehouse"]) == Decimal("50")

    end = date.today() - timedelta(days=1)
    start = end - timedelta(days=19)
    for offset in range(20):
        sale = owner.post("/sales", json={
            "id_pelanggan": None,
            "id_gudang": refs["warehouse"],
            "tanggal_penjualan": (start + timedelta(days=offset)).isoformat(),
            "catatan": "[AUTOMATED-ACCEPTANCE] chronological history",
            "items": [{"id_produk": product, "jumlah": 1, "harga_satuan": 2000}],
        })
        assert sale.status_code == 201, sale.text
        completed = owner.post(f"/sales/{sale.json()['id_penjualan']}/complete")
        assert completed.status_code == 200, completed.text
    assert stock_of(product, refs["warehouse"]) == Decimal("30")

    with SessionLocal() as db:
        models = db.execute(text("""
            SELECT id_model,algoritma FROM model_prediksi
            WHERE is_aktif AND deleted_at IS NULL
              AND algoritma IN ('LINEAR_REGRESSION','RANDOM_FOREST','ARIMA')
            ORDER BY CASE algoritma WHEN 'LINEAR_REGRESSION' THEN 1 WHEN 'RANDOM_FOREST' THEN 2 ELSE 3 END
        """)).mappings().all()
    assert {item["algoritma"] for item in models} == {"LINEAR_REGRESSION", "RANDOM_FOREST", "ARIMA"}
    processes = []
    for model in models:
        prediction = analyst.post("/analytics/run", json={
            "id_model": model["id_model"],
            "id_produk": product,
            "data_mulai": start.isoformat(),
            "data_sampai": end.isoformat(),
            "horizon_hari": 7,
        })
        assert prediction.status_code == 201, prediction.text
        processes.append(prediction.json()["id_proses_prediksi"])
    process = processes[0]
    comparison = analyst.get(
        "/analytics/comparison",
        params={"product_id": product, "data_mulai": start.isoformat(), "data_sampai": end.isoformat()},
    )
    assert comparison.status_code == 200, comparison.text
    compared = comparison.json()
    assert len(compared["items"]) == 3
    assert compared["selection_metric"] in {"WAPE", "RMSE"}
    assert compared["best_process_id"] in processes
    assert stock_of(product, refs["warehouse"]) == Decimal("30")

    with SessionLocal() as db:
        run = db.execute(text("""
            SELECT jumlah_data,jumlah_training,jumlah_testing,evaluation_method,
                   wape,data_quality,model_snapshot,preprocessing_rule
            FROM proses_prediksi WHERE id_proses_prediksi=:id
        """), {"id": process}).mappings().one()
        assert run["jumlah_data"] == 20
        assert run["jumlah_training"] > 0 and run["jumlah_testing"] > 0
        assert run["evaluation_method"] == "CHRONOLOGICAL_HOLDOUT"
        assert run["model_snapshot"]["algoritma"] == "LINEAR_REGRESSION"
        assert run["preprocessing_rule"]["missing_days"] == "ZERO_FILL"
        recommendation = db.execute(text("""
            SELECT r.id_rekomendasi,r.jumlah_disarankan,r.status
            FROM rekomendasi_restok r
            JOIN hasil_prediksi h ON h.id_hasil_prediksi=r.id_hasil_prediksi
            WHERE h.id_proses_prediksi=:process AND h.id_produk=:product
        """), {"process": process, "product": product}).mappings().one()
        assert recommendation["jumlah_disarankan"] > 0

    draft = purchasing.post(
        f"/analytics/restock/{recommendation['id_rekomendasi']}/purchase",
        json={"id_gudang": refs["warehouse"]},
    )
    assert draft.status_code == 201, draft.text
    duplicate = purchasing.post(
        f"/analytics/restock/{recommendation['id_rekomendasi']}/purchase",
        json={"id_gudang": refs["warehouse"]},
    )
    assert duplicate.status_code == 409
    assert stock_of(product, refs["warehouse"]) == Decimal("30")
    with SessionLocal() as db:
        po = db.execute(text("""
            SELECT p.status,p.id_supplier,p.id_gudang,d.id_produk,d.jumlah,d.harga_satuan
            FROM pembelian p JOIN detail_pembelian d ON d.id_pembelian=p.id_pembelian
            WHERE p.id_pembelian=:id
        """), {"id": draft.json()["id_pembelian"]}).mappings().one()
        assert po["status"] == "DRAFT"
        assert po["id_produk"] == product and po["id_gudang"] == refs["warehouse"]
        assert po["jumlah"] == recommendation["jumlah_disarankan"]


def test_relational_delete_and_restore_unique_conflict() -> None:
    admin = client_for("admin@iotumkm.local", "admin123")
    product, refs = create_test_product("delete-used")
    purchasing = client_for("purchasing@iotumkm.local")
    purchase, _ = create_and_submit_purchase(purchasing, product, refs, 2)
    assert purchase > 0
    assert admin.delete(f"/products/{product}").status_code == 200
    blocked = admin.delete(f"/products/{product}/permanent")
    assert blocked.status_code == 409
    assert blocked.json()["detail"]["code"] == "RESOURCE_IN_USE"

    conflict_product, refs = create_test_product("restore-conflict")
    with SessionLocal() as db:
        code = db.execute(text("SELECT kode_produk FROM produk WHERE id_produk=:id"), {"id": conflict_product}).scalar_one()
    assert admin.delete(f"/products/{conflict_product}").status_code == 200
    with SessionLocal() as db:
        db.execute(text("""
            INSERT INTO produk
              (id_kategori,id_satuan,kode_produk,nama_produk,jenis_produk,stok_minimum,is_aktif)
            VALUES (:category,:unit,:code,'Replacement active product','BAHAN_BAKU',0,true)
        """), {**refs, "code": code})
        db.commit()
    restored = admin.post(f"/products/{conflict_product}/restore")
    assert restored.status_code == 409
    assert restored.json()["detail"]["code"] == "RESTORE_UNIQUE_CONFLICT"

    category_name = f"Unused {uuid4().hex[:8]}"
    created = admin.post("/categories", json={"nama_kategori": category_name})
    assert created.status_code == 201
    category = created.json()["id_kategori"]
    assert admin.delete(f"/categories/{category}").status_code == 200
    assert admin.delete(f"/categories/{category}/permanent").status_code == 200

    # Supplier dan gudang yang sudah menjadi bagian histori transaksi hanya
    # boleh di-soft-delete. Foreign key database wajib menolak penghapusan fisik.
    supplier = refs["supplier"]
    assert admin.delete(f"/suppliers/{supplier}").status_code == 200
    supplier_blocked = admin.delete(f"/suppliers/{supplier}/permanent")
    assert supplier_blocked.status_code == 409
    assert supplier_blocked.json()["detail"]["code"] == "RESOURCE_IN_USE"
    assert admin.post(f"/suppliers/{supplier}/restore").status_code == 200

    warehouse = refs["warehouse"]
    assert admin.delete(f"/warehouses/{warehouse}").status_code == 200
    warehouse_blocked = admin.delete(f"/warehouses/{warehouse}/permanent")
    assert warehouse_blocked.status_code == 409
    assert warehouse_blocked.json()["detail"]["code"] == "RESOURCE_IN_USE"
    assert admin.post(f"/warehouses/{warehouse}/restore").status_code == 200


def test_mqtt_idempotency_error_state_ranges_and_event_time() -> None:
    refs = ids()
    suffix = uuid4().hex[:8].upper()
    device_code = f"ESP32-{suffix}"
    sensor_code = f"WEIGHT-{suffix}"
    with SessionLocal() as db:
        sensor_type = db.execute(text("""
            INSERT INTO jenis_sensor (nama_jenis,satuan_ukur)
            VALUES (:name,'kg') ON CONFLICT (nama_jenis) DO UPDATE SET satuan_ukur=EXCLUDED.satuan_ukur
            RETURNING id_jenis_sensor
        """), {"name": f"Weight Test {suffix}"}).scalar_one()
        device = db.execute(text("""
            INSERT INTO perangkat_iot (id_gudang,kode_perangkat,nama_perangkat,tipe_perangkat,status)
            VALUES (:warehouse,:code,:name,'ESP32','OFFLINE') RETURNING id_perangkat
        """), {"warehouse": refs["warehouse"], "code": device_code, "name": device_code}).scalar_one()
        sensor = db.execute(text("""
            INSERT INTO sensor (id_perangkat,id_jenis_sensor,kode_sensor,nama_sensor,is_aktif)
            VALUES (:device,:kind,:code,:name,true) RETURNING id_sensor
        """), {"device": device, "kind": sensor_type, "code": sensor_code, "name": sensor_code}).scalar_one()
        temperature_type = db.execute(text("""
            INSERT INTO jenis_sensor (nama_jenis,satuan_ukur)
            VALUES (:name,'°C') ON CONFLICT (nama_jenis) DO UPDATE SET satuan_ukur=EXCLUDED.satuan_ukur
            RETURNING id_jenis_sensor
        """), {"name": f"Temperature Test {suffix}"}).scalar_one()
        humidity_type = db.execute(text("""
            INSERT INTO jenis_sensor (nama_jenis,satuan_ukur)
            VALUES (:name,'%') ON CONFLICT (nama_jenis) DO UPDATE SET satuan_ukur=EXCLUDED.satuan_ukur
            RETURNING id_jenis_sensor
        """), {"name": f"Humidity Test {suffix}"}).scalar_one()
        temperature_code = f"TEMP-{suffix}"
        humidity_code = f"HUM-{suffix}"
        temperature_sensor = db.execute(text("""
            INSERT INTO sensor (id_perangkat,id_jenis_sensor,kode_sensor,nama_sensor,is_aktif)
            VALUES (:device,:kind,:code,:name,true) RETURNING id_sensor
        """), {"device": device, "kind": temperature_type, "code": temperature_code, "name": temperature_code}).scalar_one()
        humidity_sensor = db.execute(text("""
            INSERT INTO sensor (id_perangkat,id_jenis_sensor,kode_sensor,nama_sensor,is_aktif)
            VALUES (:device,:kind,:code,:name,true) RETURNING id_sensor
        """), {"device": device, "kind": humidity_type, "code": humidity_code, "name": humidity_code}).scalar_one()
        db.execute(text("""
            INSERT INTO ambang_sensor (id_sensor,nilai_maksimum,berlaku_mulai)
            VALUES (:sensor,5,now()-interval '1 minute')
        """), {"sensor": sensor})
        db.commit()

    newer_event_time = datetime.now(timezone.utc) - timedelta(minutes=1)
    older_event_time = datetime.now(timezone.utc) - timedelta(minutes=2)
    message_id = f"msg-{uuid4()}"
    mqtt_consumer._store(device_code, sensor_code, Decimal("8.7"), "IOT", Decimal("12345"), message_id=message_id, reading_time=newer_event_time, topic=f"iotumkm/{device_code}/{sensor_code}")
    mqtt_consumer._store(device_code, sensor_code, Decimal("8.7"), "IOT", Decimal("12345"), message_id=message_id, reading_time=newer_event_time, topic=f"iotumkm/{device_code}/{sensor_code}")
    older_message_id = f"late-{uuid4()}"
    mqtt_consumer._store(device_code, sensor_code, Decimal("8.0"), "IOT", Decimal("12000"), message_id=older_message_id, reading_time=older_event_time, topic=f"iotumkm/{device_code}/{sensor_code}")
    mqtt_consumer._store(device_code, sensor_code, None, "IOT", None, message_id=f"err-{uuid4()}", reading_status="ERROR", topic=f"iotumkm/{device_code}/{sensor_code}")
    mqtt_consumer._store(device_code, sensor_code, Decimal("1000001"), "IOT", None, message_id=f"range-{uuid4()}", topic=f"iotumkm/{device_code}/{sensor_code}")
    mqtt_consumer._store(device_code, "UNKNOWN", Decimal("1"), "IOT", topic=f"iotumkm/{device_code}/UNKNOWN")
    mqtt_consumer._on_message(None, None, SimpleNamespace(topic=f"iotumkm/{device_code}/{sensor_code}", payload=b"not-a-number"))
    mqtt_consumer._on_message(None, None, SimpleNamespace(topic=f"iotumkm/{device_code}/{sensor_code}", payload=b'{"value":'))
    mqtt_consumer._on_message(None, None, SimpleNamespace(topic=f"iotumkm/{device_code}/{sensor_code}", payload=b'{"value": null, "status": "OK"}'))
    mqtt_consumer._on_message(None, None, SimpleNamespace(topic=f"iotumkm/{device_code}/{sensor_code}", payload=b'{"value": "NaN", "status": "OK"}'))
    mqtt_consumer._on_message(None, None, SimpleNamespace(topic=f"iotumkm/{device_code}/{sensor_code}", payload=b'{"value": -1, "status": "OK"}'))
    mqtt_consumer._on_message(None, None, SimpleNamespace(topic=f"iotumkm/{device_code}/{temperature_code}", payload=b'{"value": 9999, "status": "OK"}'))
    mqtt_consumer._on_message(None, None, SimpleNamespace(topic=f"iotumkm/{device_code}/{humidity_code}", payload=b'{"value": -20, "status": "OK"}'))
    mqtt_consumer._on_message(None, None, SimpleNamespace(topic=f"iotumkm/{device_code}/{humidity_code}", payload=b'{"value": 200, "status": "OK"}'))
    unknown_device_code = f"ESP32-UNKNOWN-{suffix}"
    mqtt_consumer._store(unknown_device_code, sensor_code, Decimal("1"), "IOT", topic=f"iotumkm/{unknown_device_code}/{sensor_code}")

    with SessionLocal() as db:
        rows = db.execute(text("""
            SELECT nilai,status_pembacaan,waktu_baca,waktu_diterima,message_id
            FROM pembacaan_sensor WHERE id_sensor=:sensor ORDER BY id_pembacaan
        """), {"sensor": sensor}).mappings().all()
        assert len(rows) == 3
        assert rows[0]["message_id"] == message_id
        assert rows[0]["waktu_baca"] < rows[0]["waktu_diterima"]
        assert rows[1]["message_id"] == older_message_id
        assert rows[1]["waktu_baca"] < rows[0]["waktu_baca"]
        assert rows[2]["status_pembacaan"] == "ERROR" and rows[2]["nilai"] is None
        latest_valid = db.execute(text("""
            SELECT message_id FROM pembacaan_sensor
            WHERE id_sensor=:sensor AND status_pembacaan='OK'
            ORDER BY waktu_baca DESC,id_pembacaan DESC LIMIT 1
        """), {"sensor": sensor}).scalar_one()
        assert latest_valid == message_id
        device_clock = db.execute(text("""
            SELECT d.waktu_terakhir_online,max(p.waktu_diterima) AS last_received
            FROM perangkat_iot d
            JOIN sensor s ON s.id_perangkat=d.id_perangkat
            JOIN pembacaan_sensor p ON p.id_sensor=s.id_sensor
            WHERE d.id_perangkat=:device
            GROUP BY d.waktu_terakhir_online
        """), {"device": device}).mappings().one()
        assert device_clock["waktu_terakhir_online"] >= device_clock["last_received"]
        assert db.execute(text("""
            SELECT count(*) FROM peringatan_sensor
            WHERE id_sensor=:sensor AND jenis_peringatan='DI_ATAS_MAKSIMUM'
        """), {"sensor": sensor}).scalar_one() == 1
        assert db.execute(text("""
            SELECT count(*) FROM pembacaan_sensor
            WHERE id_sensor IN (:temperature,:humidity)
        """), {"temperature": temperature_sensor, "humidity": humidity_sensor}).scalar_one() == 0
        codes = set(db.execute(text("SELECT error_code FROM log_ingest_iot WHERE kode_perangkat=:device"), {"device": device_code}).scalars())
        assert {"MQTT_VALUE_OUT_OF_RANGE", "MQTT_SENSOR_UNKNOWN", "MQTT_PAYLOAD_INVALID"} <= codes
        assert db.execute(text("""
            SELECT count(*) FROM log_ingest_iot
            WHERE kode_perangkat=:device AND error_code='MQTT_PAYLOAD_INVALID'
        """), {"device": device_code}).scalar_one() >= 4
        assert db.execute(text("""
            SELECT count(*) FROM log_ingest_iot
            WHERE kode_perangkat=:device AND error_code='MQTT_VALUE_OUT_OF_RANGE'
        """), {"device": device_code}).scalar_one() >= 4
        assert db.execute(text("""
            SELECT count(*) FROM log_ingest_iot
            WHERE kode_perangkat=:unknown_device
              AND error_code='MQTT_DEVICE_UNKNOWN'
        """), {"unknown_device": unknown_device_code}).scalar_one() == 1


def test_backup_failures_are_clear_and_audited(monkeypatch: pytest.MonkeyPatch) -> None:
    admin = client_for("admin@iotumkm.local", "admin123")
    owner = client_for("owner@iotumkm.local")
    assert owner.post("/database-admin/backup", json={"format": "postgresql", "tables": []}).status_code == 403
    assert admin.get("/database-admin/backups/does-not-exist.postgresql.sql").status_code == 404
    wrong = admin.post(
        "/database-admin/restore",
        data={"confirmation": "RESTORE DATABASE"},
        files={"file": ("wrong.mysql.sql", b"SET FOREIGN_KEY_CHECKS=0;", "application/sql")},
    )
    assert wrong.status_code == 422

    def failed_tool(*args, **kwargs):
        return SimpleNamespace(returncode=1, stderr="simulated pg_dump failure", stdout="")

    monkeypatch.setattr(database_admin.subprocess, "run", failed_tool)
    failed = admin.post("/database-admin/backup", json={"format": "postgresql", "tables": []})
    assert failed.status_code == 500
    with SessionLocal() as db:
        assert db.execute(text("""
            SELECT count(*) FROM riwayat_backup_database
            WHERE status='GAGAL' AND pesan ILIKE '%simulated pg_dump failure%'
        """)).scalar_one() >= 1
        assert db.execute(text("""
            SELECT count(*) FROM log_aktivitas WHERE aksi='DATABASE_BACKUP_FAILED'
        """)).scalar_one() >= 1


def test_y_audit_log_covers_critical_actions_without_secrets() -> None:
    with SessionLocal() as db:
        actions = set(db.execute(text("SELECT DISTINCT aksi FROM log_aktivitas")).scalars())
        assert {
            "LOGIN",
            "LOGOUT",
            "CREATE",
            "SUBMIT",
            "RECEIVE",
            "COMPLETE",
            "RUN_PREDICTION",
            "CREATE_PURCHASE",
            "PRODUK_DELETE",
            "SUPPLIER_DELETE",
            "SUPPLIER_RESTORE",
            "GUDANG_DELETE",
            "GUDANG_RESTORE",
            "DATABASE_BACKUP_FAILED",
        } <= actions
        leaked = db.execute(text("""
            SELECT count(*) FROM log_aktivitas
            WHERE lower(detail) LIKE '%admin123%'
               OR lower(detail) LIKE '%demo1234%'
               OR lower(detail) LIKE '%access_token%'
               OR lower(detail) LIKE '%bearer %'
        """)).scalar_one()
        assert leaked == 0


def test_z_backup_modify_restore_round_trip_on_isolated_database() -> None:
    assert "/iotumkm_validation_" in settings.database_url, "Restore test must only run on the isolated validation database"
    admin = client_for("admin@iotumkm.local", "admin123")
    backup = admin.post("/database-admin/backup", json={"format": "postgresql", "tables": []})
    assert backup.status_code == 200, backup.text
    name = backup.json()["name"]
    path = database_admin.BACKUP_DIR / name
    database_admin.validate_backup_file(path, "postgresql")

    marker = f"restore-marker-{uuid4()}"
    with SessionLocal() as db:
        db.execute(text("INSERT INTO pengaturan_sistem(kunci,nilai) VALUES (:key,'must disappear')"), {"key": marker})
        db.commit()
    restored = admin.post(
        "/database-admin/restore",
        data={"confirmation": "RESTORE DATABASE"},
        files={"file": (name, path.read_bytes(), "application/sql")},
    )
    assert restored.status_code == 200, restored.text
    with SessionLocal() as db:
        assert db.execute(text("SELECT count(*) FROM pengaturan_sistem WHERE kunci=:key"), {"key": marker}).scalar_one() == 0
        assert db.execute(text("""
            SELECT count(*) FROM riwayat_backup_database
            WHERE jenis='RESTORE' AND status='BERHASIL'
        """)).scalar_one() >= 1
