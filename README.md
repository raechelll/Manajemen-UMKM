# Supply Chain UMKM - Docker Starter

Stack development:

- Next.js frontend
- FastAPI backend
- PostgreSQL database
- pgAdmin
- Eclipse Mosquitto MQTT broker
- Python libraries prepared for predictive analytics

## 1. Persiapan

Pastikan Docker Desktop sudah berjalan.

Copy environment file bila belum ada:

```bash
cp .env.example .env
```

Pada Windows PowerShell:

```powershell
Copy-Item .env.example .env
```

## 2. Jalankan

```bash
docker compose up -d --build
```

Jalankan migrasi dan seed development pada instalasi pertama:

```bash
docker compose exec backend alembic upgrade head
docker compose exec backend python scripts/seed.py
```

Lihat container:

```bash
docker compose ps
```

Lihat log:

```bash
docker compose logs -f
```

## 3. URL development

- Frontend: http://localhost:3000
- FastAPI: http://localhost:8000
- Swagger: http://localhost:8000/docs
- FastAPI health: http://localhost:8000/health
- pgAdmin: http://localhost:5050
- MQTT: localhost:1883
- MQTT WebSocket: ws://localhost:9001

## 4. Login aplikasi

- Email: `admin@iotumkm.local`
- Password: `admin123`

Akun ini hanya untuk development. Segera ganti password melalui menu pengguna setelah login.

## 5. Login pgAdmin

Gunakan nilai pada `.env`:

- Email: `admin@gmail.com`
- Password: `admin`

Tambahkan server PostgreSQL di pgAdmin dengan:

- Host: `postgres`
- Port: `5432`
- Database: `iotumkm`
- Username: `admin`
- Password: `admin`

Penting: dari pgAdmin yang berjalan di Docker, host database adalah `postgres`, bukan `localhost`.

## 6. Database dari komputer host

Jika memakai Navicat, DBeaver, atau psql dari Windows:

- Host: `localhost`
- Port: `5435`
- Database: `iotumkm`
- Username: `admin`
- Password: `admin`

## 7. MQTT

Container lain memakai hostname:

```text
mqtt:1883
```

Perangkat ESP32 atau aplikasi dari komputer host memakai:

```text
<IP-komputer>:1883
```

Konfigurasi sekarang mengizinkan anonymous connection untuk development saja. Sebelum deployment production, aktifkan username/password dan TLS.

## 8. Fitur administrasi

- Landing page dan login berbasis cookie HTTP-only
- Dashboard operasional dan IoT monitoring
- Manajemen pengguna dengan modal detail dan edit
- Role dan hak akses yang divalidasi backend
- Reset dan ganti password dengan hashing Argon2
- Pengaturan nama serta identitas website
- Log aktivitas untuk tindakan penting

## 9. Stop

```bash
docker compose down
```

Untuk menghapus database/volume development juga:

```bash
docker compose down -v
```

PERINGATAN: `-v` menghapus data PostgreSQL yang tersimpan di Docker volume.

## 10. Firmware ESP32 dan pengujian IoT

Firmware untuk ESP32 + SHT31 + HX711 tersedia di `firmware/esp32_simpas`.
Pin, Wi-Fi, alamat broker, dan kalibrasi berada di
`firmware/esp32_simpas/include/device_config.h`.

Simulator satu pembacaan deterministik:

```bash
docker compose exec backend python scripts/iot_simulator.py --device IOT-GW-001 --sensor SNS-001 --value 24.5
```

Heartbeat tanpa membuat pembacaan sensor:

```bash
docker compose exec backend python scripts/iot_simulator.py --device IOT-GW-001 --heartbeat
```

Acceptance test reversibel untuk MQTT, consumer, PostgreSQL, threshold, dan alert:

```bash
docker compose exec backend python scripts/iot_acceptance_test.py --device IOT-GW-001 --sensor SNS-001
```

Acceptance test hanya boleh dijalankan pada perangkat development ketika hardware
aslinya sedang offline. Data tes dibersihkan dan status perangkat dikembalikan
setelah pemeriksaan selesai.

Verifikasi watchdog offline secara reversibel:

```bash
docker compose exec backend python scripts/iot_watchdog_test.py --device IOT-GW-001
```

Checklist lengkap siklus bisnis, IoT, analytics, RBAC, laporan, dan ketahanan
data tersedia di `docs/acceptance-test.md`. Script persiapan histori penjualan
berjalan dalam mode preview secara default dan hanya memakai workflow API resmi.

## 11. Validasi software formal

Jalankan seluruh acceptance test pada database isolasi (script menolak nama
database tanpa prefix `iotumkm_validation_`):

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run_acceptance_tests.ps1
```

Output JUnit ditulis ke `backend/test-results/acceptance-junit.xml`. Database uji
dipertahankan setelah run agar dapat diperiksa dan harus dihapus manual hanya
setelah evidence tidak lagi diperlukan. Jangan arahkan pengujian restore ke
database utama.

Dokumentasi terkait:

- `docs/software-test-report.md`: hasil run software terakhir;
- `docs/uat-template.md`: formulir UAT yang belum diisi;
- `docs/sus-template.md`: formulir SUS yang belum diisi;
- `docs/test-data-policy.md`: pemisahan data real/demo/simulasi;
- `docs/analysis-design/`: dasar analisis dan perancangan teknis.
