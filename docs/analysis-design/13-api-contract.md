# Kontrak API Kritis

Dokumentasi interaktif tersedia dari FastAPI pada `/docs`. Tabel ini merangkum
kontrak bisnis yang paling penting dan kode kegagalan stabil.

## Authentication

| Method/path | Fungsi | Sukses | Error utama |
|---|---|---|---|
| `POST /auth/login` | Membuat cookie sesi | 200 | 401 credential salah; 403 akun nonaktif |
| `POST /auth/logout` | Menghapus cookie | 200 | 401 sesi invalid |
| `GET /auth/me` | User/role/permission terbaru | 200 | 401 invalid, expired, disabled, deleted |

## Transaksi

| Method/path | Fungsi | Sukses | Error utama |
|---|---|---|---|
| `POST /purchases` | Membuat PO DRAFT | 201 | 403 permission; 422 input |
| `POST /purchases/{id}/submit` | Submit PO | 200 | 409 state conflict |
| `POST /receipts` | Receipt partial/penuh | 201 | 409 `OVER_RECEIVE`; 403 permission |
| `POST /sales` | Membuat sale DRAFT | 201 | 403/422 |
| `POST /sales/{id}/complete` | Movement keluar atomik | 200 | 409 `STOCK_INSUFFICIENT`/state conflict |
| `POST /inventory/adjustments` | Koreksi stok resmi | 201 | 409 bila stok keluar tidak cukup |

## Analytics

| Method/path | Fungsi | Sukses | Error utama |
|---|---|---|---|
| `POST /analytics/run` | Train/evaluate/forecast | 201 | 409 `PREDICTION_DATA_INSUFFICIENT` |
| `GET /analytics/comparison` | Bandingkan run produk/periode sama | 200 | 403 permission |
| `POST /analytics/restock/{id}/status` | Setujui/tolak | 200 | 409 state conflict |
| `POST /analytics/restock/{id}/purchase` | Buat satu draft PO | 201 | 409 sudah diproses/supplier tidak tersedia |

## Deleted dan backup

| Method/path | Fungsi | Error stabil |
|---|---|---|
| `DELETE /{resource}/{id}/permanent` | Hapus data soft-deleted | 409 `RESOURCE_IN_USE` |
| `POST /{resource}/{id}/restore` | Pulihkan data | 409 `RESTORE_UNIQUE_CONFLICT` |
| `POST /database-admin/backup` | Dump terpilih/penuh | 403; 500 kegagalan tool/file |
| `POST /database-admin/restore` | Restore backup penuh | 403; 404 file; 422 format/scope/corrupt |

## Format error stabil

Endpoint yang sudah distandarkan mengembalikan:

```json
{
  "detail": {
    "code": "OVER_RECEIVE",
    "message": "Jumlah penerimaan melebihi sisa pesanan"
  }
}
```

Frontend menerjemahkan `code`; `message` menjadi fallback. Error autentikasi dan
sebagian endpoint lama masih memakai string detail. Standardisasi seluruh error
lama dapat dilakukan bertahap tanpa mengubah kontrak kritis di atas.

## Permission dan pagination

Semua endpoint bisnis membaca user dari sesi dan memverifikasi permission.
Endpoint daftar yang besar menerima `page`/`page_size` dan filter relevan; report
memproses filter tanggal/modul di backend. Batas page size mencegah request daftar
tanpa batas.

