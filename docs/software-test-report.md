# Laporan Pengujian Software SIMPAS UMKM

## Identitas run

| Field | Nilai |
|---|---|
| Tanggal | 11 Oktober 2026 |
| Database isolasi | `iotumkm_validation_release_20261011_v4` |
| Migration | `20261011_16 (head)` |
| Python / FastAPI | 3.14.8 / 0.143.0 |
| PostgreSQL | 17.11 |
| Node.js / Next.js | 22.23.3 / 16.3.8 |
| scikit-learn / statsmodels | 1.9.1 / 0.15.0 |
| Evidence mesin | `backend/test-results/acceptance-junit.xml` |

## Hasil otomatis

| Pemeriksaan | Hasil | Status |
|---|---|---|
| Pytest unit + integration + restore nyata | 19 passed, 0 failed, 0 error, 0 skipped; 14.767 detik | PASS |
| Python compile (`app`, `tests`, `scripts`) | Exit code 0 | PASS |
| TypeScript `tsc --noEmit` | Exit code 0 | PASS |
| Next.js optimized production build | 33/33 route generated, compiled successfully | PASS |
| Clean database migration | 34 public tables; revision `20261011_16` | PASS |
| OpenAPI critical endpoint metadata | Summary dan respons error tersedia | PASS |
| Docker image build | Backend dan frontend image berhasil dibangun ulang | PASS |
| API health | `api=up`, `database=up` | PASS |
| Frontend `/login` | HTTP 200 | PASS |

## Cakupan risiko utama

- E2E supplier → PO → receipt → stock in → sale → stock out → prediction →
  restock → draft purchase.
- Partial receipt, over-receive, receipt paralel, sale paralel, dan retry aksi.
- Linear Regression, Random Forest, ARIMA, chronological split, metric, dan
  model comparison pada produk/periode sama.
- MQTT duplicate, out-of-order event time, ERROR/NULL, out-of-range, unknown
  device/sensor, sensor-temperature 9999, humidity -20/200, weight negatif,
  NaN/null, serta malformed payload. Duplicate alert juga diverifikasi tetap satu.
- RBAC API langsung; JWT invalid/expired; logout; user disabled/deleted; role berubah.
- Permanent delete product/supplier/warehouse historis; restore unique conflict.
- Backup failure audit dan round-trip backup-modify-restore pada database isolasi.
- Audit action coverage dan pemeriksaan tidak adanya password/token pada detail log.

## Warning non-gagal

1. `StarletteDeprecationWarning`: adapter `fastapi.testclient` saat ini memakai
   integrasi httpx lama. Ini berasal dari dependency dan tidak mengubah assertion.
2. Dua `ConvergenceWarning` statsmodels terjadi ketika ARIMA dilatih pada dataset
   acceptance sintetis kecil. Proses tidak crash dan perbandingan tiga model
   tetap diuji. Pada data nyata, warning ini harus dipantau bersama kualitas data
   dan bukan ditafsirkan sebagai akurasi fisik/bisnis.
3. Script `npm run lint` belum operasional karena package `eslint` tidak ada pada
   dependency project. TypeScript dan production build tetap PASS. Lint dicatat
   sebagai pekerjaan engineering terpisah, bukan disamarkan sebagai PASS.

## Pengujian yang belum dilakukan

| Area | Status | Alasan |
|---|---|---|
| Regression visual formal 33 route pada desktop/tablet/mobile | NOT_RUN | Belum dibuat suite screenshot terotomasi |
| UAT responden Owner/Admin/Petugas Gudang | NOT_RUN | Belum ada responden UMKM nyata |
| SUS | NOT_RUN | Belum ada responden nyata |
| SHT31/HX711/load cell, tare, 1 kg, drift, Wi-Fi, power-cycle | PENDING_HARDWARE | Hardware fisik belum tersedia |

Tidak ada hasil hardware atau UAT yang diklaim lulus pada laporan ini.

