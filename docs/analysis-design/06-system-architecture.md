# Arsitektur Sistem

## Arsitektur logis

```mermaid
flowchart LR
    U[Browser] -->|HTTPS / JSON| N[Next.js]
    N -->|Cookie JWT HTTP-only| F[FastAPI]
    F -->|SQLAlchemy / SQL| P[(PostgreSQL)]
    F --> A[Analytics Engine]
    A --> P
    E[ESP32 / Simulator] -->|MQTT topic| M[Mosquitto]
    M --> C[MQTT Consumer]
    C --> P
    N -->|Read monitoring/report| F
```

## Komponen

| Komponen | Tanggung jawab |
|---|---|
| Next.js | Routing UI, form/filter, visualisasi, i18n, tema, request API |
| FastAPI | Validasi request, autentikasi/RBAC, transaksi bisnis, report/export |
| PostgreSQL | Sumber kebenaran, constraint, locking, histori, audit, metadata model |
| Mosquitto | Broker pesan device/sensor |
| MQTT consumer | Validasi provisioning/payload, idempotensi, threshold, heartbeat |
| Analytics engine | Preprocessing time series, training, testing, metric, forecast |
| Docker Compose | Menjalankan frontend, backend, PostgreSQL, MQTT, pgAdmin |

## Trust boundary

- Browser tidak dipercaya untuk otorisasi; permission selalu dicek API.
- Payload MQTT tidak dipercaya; device/sensor, tipe nilai, range, status, dan ID diverifikasi.
- File restore tidak dipercaya; nama, ukuran, format, marker scope, encoding, dan SQL diperiksa.
- Constraint PostgreSQL menjadi lapisan terakhir bila validasi aplikasi terlewati.

## Alur analytics

```mermaid
flowchart TD
    S[Penjualan SELESAI] --> D[Agregasi demand harian]
    D --> Z[Zero-fill hari kosong]
    Z --> Q[Data sufficiency dan quality]
    Q --> T[Chronological train/test]
    T --> V[Holdout atau rolling-origin]
    V --> M[Linear / Random Forest / ARIMA]
    M --> E[MAE RMSE MAPE WAPE R2]
    E --> H[Hasil forecast]
    H --> R[Rekomendasi restok]
    R --> P[Draft purchase order]
```

## Konsistensi transaksi

Penyelesaian penjualan dan penerimaan barang berjalan di dalam transaction.
Row yang menentukan state dan kuantitas dikunci sebelum validasi. Commit dilakukan
setelah header, detail, movement, status, dan audit log siap; kegagalan melakukan
rollback sehingga tidak meninggalkan perubahan parsial.

