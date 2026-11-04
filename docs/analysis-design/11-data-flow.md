# Aliran Data

## Pembelian dan penerimaan

```mermaid
sequenceDiagram
    actor P as Purchasing
    participant API as FastAPI
    participant DB as PostgreSQL
    actor G as Petugas Gudang
    P->>API: POST /purchases
    API->>DB: pembelian + detail (DRAFT)
    P->>API: POST /purchases/{id}/submit
    API->>DB: lock dan status DIPESAN
    Note over DB: stok belum berubah
    G->>API: POST /receipts
    API->>DB: lock PO/detail dan hitung sisa
    API->>DB: penerimaan + detail + movement MASUK
    API->>DB: status DIPESAN/DITERIMA
```

## Penjualan dan stok

```mermaid
sequenceDiagram
    actor U as User berizin
    participant API as FastAPI
    participant DB as PostgreSQL
    U->>API: POST /sales
    API->>DB: penjualan + detail (DRAFT)
    U->>API: POST /sales/{id}/complete
    API->>DB: lock sale dan pasangan produk-gudang
    API->>DB: aggregate stok dan validasi
    alt stok cukup
        API->>DB: movement KELUAR + status SELESAI + audit
    else stok kurang
        API-->>U: 409 STOCK_INSUFFICIENT
    end
```

Stok saat ini bukan angka master yang di-overwrite. Nilainya dihitung dari
`pergerakan_stok`: MASUK/PENYESUAIAN_MASUK dikurangi
KELUAR/PENYESUAIAN_KELUAR.

## IoT

1. ESP32/simulator publish ke `iotumkm/{device_code}/{sensor_code}`.
2. Consumer mencocokkan device-sensor yang aktif.
3. Payload divalidasi: status, number finite, range, timestamp, message ID.
4. Reading valid disimpan; duplicate diabaikan; invalid dicatat.
5. Threshold aktif dievaluasi dan dapat membuat `peringatan_sensor`.
6. API hanya mengambil reading `OK` untuk chart dan stok fisik.

## Prediksi dan restock

```mermaid
flowchart TD
    A[detail_penjualan + penjualan SELESAI] --> B[Daily aggregate]
    B --> C[Calendar zero-fill]
    C --> D[Sufficiency + quality + outlier diagnostic]
    D --> E[Chronological validation]
    E --> F[Metric testing]
    F --> G[hasil_prediksi]
    G --> H[rekomendasi_restok]
    H -->|approve/create once| I[pembelian DRAFT]
```

## Laporan

Filter tanggal dan filter modul dikirim ke endpoint `/reports/{kind}`. Backend
menerapkan WHERE, aggregate, order, dan pagination di PostgreSQL. Preview dan
export menggunakan basis query yang sama agar hasil konsisten.

