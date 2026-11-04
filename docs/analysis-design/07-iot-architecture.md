# Arsitektur IoT

## Jalur data

```mermaid
sequenceDiagram
    participant S as SHT31/HX711
    participant E as ESP32
    participant M as Mosquitto
    participant C as Consumer FastAPI
    participant D as PostgreSQL
    participant W as Website
    S->>E: reading / error state
    E->>M: publish QoS 1 + message_id
    M->>C: iotumkm/{device}/{sensor}
    C->>D: validate provisioning and persist
    C->>D: threshold alert when required
    W->>D: via API monitoring/comparison
```

## Kontrak payload yang disiapkan

```json
{
  "message_id": "ESP32-GD001-BOOT42-000123",
  "value": 27.5,
  "timestamp": "2026-10-11T08:30:00Z",
  "status": "OK",
  "raw_value": 123456,
  "firmware_version": "1.0.0",
  "boot_reason": "POWER_ON"
}
```

`status` dapat berupa `OK`, `ERROR`, atau `NO_DATA`. Untuk dua status terakhir,
nilai disimpan `NULL`; angka nol tetap merupakan reading yang sah bila lolos range.
Payload angka sederhana tetap didukung untuk simulator/development, tetapi payload
JSON diperlukan untuk idempotensi perangkat.

## Reliability software

1. `message_id` memiliki unique index sehingga delivery ulang QoS 1 tidak menggandakan data.
2. `waktu_baca` menyimpan event time; `waktu_diterima` menyimpan server receive time.
3. Reading lama tetap menjadi histori, tetapi query latest memilih waktu sensor terbaru.
4. Device/sensor asing atau mismatch tidak dibuat otomatis dan dicatat di `log_ingest_iot`.
5. Nilai invalid, NaN, null yang salah, dan out-of-range tidak menjadi reading normal.
6. Reconnect menggunakan loop consumer; exception per pesan diisolasi.
7. Heartbeat memperbarui status/metadata perangkat, sedangkan watchdog menandai offline.

## Range konfigurasi

Default software disimpan pada `pengaturan_sistem`: temperature -100..150,
humidity 0..100, dan weight 0..1.000.000. Batas ini adalah sanity range, bukan
toleransi bisnis. Threshold alert disimpan terpisah per sensor.

## Rekonsiliasi stok

```mermaid
flowchart LR
    L[Pergerakan stok] --> SS[Stok sistem]
    LC[Load cell] --> E[ESP32] --> MQ[MQTT] --> PS[Pembacaan sensor]
    SS --> C[Perbandingan]
    PS --> C
    C -->|Normal| N[Monitoring]
    C -->|Selisih| I[Perlu pemeriksaan]
    I --> O[Stock opname]
    O --> A[Penyesuaian stok]
```

Tidak ada klaim pembacaan atau kalibrasi fisik pada dokumen ini. Seluruh test
hardware tetap `PENDING_HARDWARE`.

