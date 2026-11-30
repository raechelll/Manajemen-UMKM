"""Date validation and server-side ordering before pagination and export."""
from uuid import uuid4

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import text

from app.core.config import settings
from app.core.database import SessionLocal
from app.main import app

pytestmark = pytest.mark.integration


@pytest.fixture
def client():
    assert "iotumkm_validation_" in settings.database_url
    client = TestClient(app)
    response = client.post("/auth/login", json={"email": "admin@iotumkm.local", "password": "admin123"})
    assert response.status_code == 200
    return client


def test_product_sorting_is_applied_before_pagination(client):
    prefix = f"FILTER-{uuid4().hex[:8]}"
    with SessionLocal() as db:
        category = db.execute(text("SELECT id_kategori FROM kategori_produk LIMIT 1")).scalar_one()
        unit = db.execute(text("SELECT id_satuan FROM satuan LIMIT 1")).scalar_one()
        for name in ["Zebra", "Apple", "Mango"]:
            db.execute(text("""
                INSERT INTO produk(id_kategori,id_satuan,kode_produk,nama_produk,jenis_produk,stok_minimum,is_aktif)
                VALUES (:category,:unit,:code,:name,'BAHAN_BAKU',0,true)
            """), {"category": category, "unit": unit, "code": prefix + name, "name": name})
        db.commit()
    first = client.get("/products", params={"search": prefix, "sort": "name_asc", "page_size": 1}).json()
    second = client.get("/products", params={"search": prefix, "sort": "name_asc", "page_size": 1, "page": 2}).json()
    last = client.get("/products", params={"search": prefix, "sort": "name_desc", "page_size": 1}).json()
    assert first["total"] == 3
    assert first["items"][0]["nama_produk"] == "Apple"
    assert second["items"][0]["nama_produk"] == "Mango"
    assert last["items"][0]["nama_produk"] == "Zebra"
    assert client.get("/products", params={"sort": "nama_produk; DROP TABLE produk"}).status_code == 422


@pytest.mark.parametrize("endpoint", ["/sales", "/purchases", "/inventory/movements", "/reports/purchases", "/reports/iot", "/reports/purchases/export"])
def test_invalid_date_range_is_rejected_consistently(client, endpoint):
    response = client.get(endpoint, params={"date_from": "2026-11-20", "date_to": "2026-11-01"})
    assert response.status_code == 422, response.text


def test_sorting_transactions_inventory_and_reports(client):
    for endpoint, sort, column in [
        ("/purchases", "total_desc", "total"),
        ("/sales", "total_desc", "total"),
        ("/inventory", "stock_desc", "stok_saat_ini"),
    ]:
        response = client.get(endpoint, params={"sort": sort, "page_size": 100})
        assert response.status_code == 200, response.text
        values = [float(row[column]) for row in response.json()["items"]]
        assert values and values == sorted(values, reverse=True)
    ascending = client.get("/reports/purchases", params={"sort": "asc", "page_size": 100}).json()["items"]
    descending = client.get("/reports/purchases", params={"sort": "desc", "page_size": 100}).json()["items"]
    assert ascending and ascending == list(reversed(descending))
    assert client.get("/reports/purchases", params={"sort": "unsafe"}).status_code == 422
    assert client.get("/reports/purchases/export", params={"sort": "unsafe"}).status_code == 422
