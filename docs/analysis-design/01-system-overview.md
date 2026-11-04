# Ikhtisar Sistem SIMPAS UMKM

## Tujuan

SIMPAS UMKM adalah sistem informasi manajemen rantai pasok yang menghubungkan
master data, pembelian, penerimaan, penjualan, persediaan, pemantauan IoT, dan
prediksi permintaan. Sistem mempertahankan dua konsep yang berbeda:

- **stok sistem** berasal dari transaksi bisnis yang sah;
- **stok fisik IoT** adalah pembanding hasil sensor, bukan sumber transaksi stok.

Hasil prediksi menghasilkan rekomendasi restok yang dapat dikembalikan ke alur
pembelian sebagai draft PO. Dengan demikian, kontribusi utama sistem membentuk
siklus tertutup dari transaksi, monitoring, analitik, sampai tindakan pembelian.

## Aktor

| Aktor | Tanggung jawab utama |
|---|---|
| Superadmin | Konfigurasi sistem, pengguna, role, backup/restore, dan audit |
| Owner | Memantau KPI, penjualan, laporan, dan keputusan bisnis |
| Purchasing | Supplier, PO, dan tindak lanjut rekomendasi restok |
| Petugas Gudang | Penerimaan, stok, penyesuaian, dan operasional gudang |
| Data Analyst | Menjalankan dan membandingkan model prediksi |

Akses aktual ditentukan oleh permission di backend, bukan hanya penyembunyian
menu. Role di atas adalah konfigurasi awal yang dapat diaudit melalui tabel
`role`, `permission`, dan `role_permission`.

## Ruang lingkup implementasi

- UI Next.js responsif, bilingual Indonesia/English, dark/light mode.
- API FastAPI dengan cookie JWT HTTP-only dan RBAC.
- PostgreSQL sebagai sumber kebenaran transaksi dan audit.
- MQTT consumer untuk ingestion sensor serta watchdog online/offline.
- Linear Regression, Random Forest, dan ARIMA dengan evaluasi kronologis.
- Laporan terfilter dari backend, export, backup/restore, dan activity log.

## Batasan saat ini

- Hardware ESP32, SHT31, HX711, dan load cell belum tersedia; kasus fisik belum diuji.
- MQTT development masih mengizinkan anonymous connection; deployment produksi
  harus menambahkan autentikasi dan TLS.
- Generator histori hanya untuk development dan tidak berjalan otomatis.
- UAT dengan pelaku UMKM nyata belum dilaksanakan; template sudah disiapkan.

