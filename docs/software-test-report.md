# Laporan Pengujian Software SIMPAS UMKM

## Run terbaru

| Pemeriksaan | Hasil |
| --- | --- |
| Tanggal | 29 November 2026 |
| Database isolasi | iotumkm_validation_hardening_20261129213400 |
| Migrasi terbaru | 20261129_19 |
| Unit dan integration test | 34 lulus, 0 gagal, 0 dilewati; 26,13 detik |
| Evidence mesin | backend/test-results/filter-ui-junit.xml |
| TypeScript | npx tsc --noEmit --incremental false lulus |
| Build produksi | Dockerfile.server / Next.js optimized build lulus |
| Localhost | /health, /iot/devices, /settings/notification-deliveries dan /login HTTP 200 |
| Backup sebelum migrasi lokal | before-hardening-20261129-143708-199601.postgresql.sql |
| Pengiriman email lokal | Belum diaktifkan; tidak ada job atau email operasional yang dikirim |

## Cakupan yang diuji

- Pembelian, partial receipt, pencegahan over-receive, dan pencatatan stok atomik.
- Penjualan paralel, pencegahan stok negatif dan penyelesaian transaksi idempoten.
- Siklus penjualan historis, prediksi, rekomendasi restok, dan draft pembelian.
- Pencabutan permission ADMIN tanpa login ulang, JWT, serta perlindungan Superadmin.
- Device ONLINE dari heartbeat/pembacaan IOT, OFFLINE dari LWT dan watchdog.
- Pesan retained dan simulasi tidak memperbarui kehadiran perangkat.
- Perangkat NONAKTIF tetap nonaktif saat pesan masuk, dan formulir tidak dapat memalsukan ONLINE.
- Duplikasi pesan MQTT, nilai/error sensor, rentang valid, dan waktu kejadian.
- Notifikasi stok dan ringkasan dideduplikasi, toggle dihormati, hanya alert IOT masuk antrean email.
- Keberhasilan dan kegagalan SMTP diuji melalui pengganti layanan SMTP, maksimal tiga percobaan dengan jeda lima menit.
- Perbandingan model dengan rata-rata tujuh hari memakai bagian training dari masing-masing fold; data testing tidak ikut menghitung pembanding.
- Penghapusan permanen historis, restore konflik unik, audit log, serta backup-modify-restore pada database isolasi.

## Perilaku yang berubah

- Izin role ADMIN sekarang mengikuti permission yang tersimpan pada seluruh komponen frontend yang sebelumnya melewati pengecekan tersebut.
- Daftar perangkat diperbarui setiap 15 detik dan saat window kembali aktif. Polling berhenti saat modal terbuka.
- Status perangkat pada formulir menjadi aktif/nonaktif. ONLINE/OFFLINE ditentukan komunikasi IoT.
- Pengaturan Notifikasi menyediakan pengiriman otomatis yang perlu diaktifkan, dengan penerima Email dukungan, status SMTP, dan riwayat 30 pengiriman terakhir.
- Stok menipis/habis dikirim paling sering satu kali per produk/gudang per hari, alert IoT baru satu kali per kejadian, dan ringkasan satu kali pada pemeriksaan pertama setiap hari menurut zona waktu aplikasi.
- SMTP harus diisi sebelum email nyata bisa dikirim. Riwayat gagal menunjukkan penyebab umum dan jumlah percobaan.
- Evaluasi pembanding tersedia pada hasil prediksi yang dijalankan ulang. Hasil lama tetap dapat dibaca.
- Respons 409 untuk data penjualan belum cukup tetap berlaku.
- Filter daftar tersimpan di URL, dapat dihapus satu per satu atau direset; perubahan filter kembali ke halaman pertama.
- Pilihan periode tersedia pada penjualan, pergerakan stok, alert IoT, dan laporan. Rentang terbalik ditolak backend dan ditandai pada UI.
- Pengurutan produk, pembelian, penjualan, persediaan, serta laporan dilakukan sebelum pagination; ekspor laporan mengikuti pengurutan yang sama.
- Permintaan daftar lama dibatalkan atau diabaikan agar tidak menimpa hasil pencarian terbaru.
- Modal mendukung fokus awal, Tab/Shift+Tab, Escape, dan pengembalian fokus. Pagination menampilkan rentang dan jumlah data.

## Verifikasi browser filter

- Chrome headless pada localhost: pencarian produk bertahan setelah reload dan reset membersihkan parameter URL.
- Modal produk diuji dengan 25 Tab, empat Shift+Tab, Escape, fokus kembali ke pemicu, serta pelepasan kunci scroll.
- Penjualan diuji pada viewport desktop 1440 px, tablet 900 px, dan ponsel 390 px tanpa overflow halaman.
- Laporan diuji untuk tanggal terbalik, preset tujuh hari, URL setelah reload, dan tampilan ponsel.
- Kontrol filter diverifikasi pada persediaan, pergerakan, perbandingan IoT, penyesuaian, penerimaan, pembelian, pengguna, supplier, log aktivitas, perangkat, sensor, dan kategori.
- Tidak ada error JavaScript halaman yang tertangkap pada alur tersebut. Screenshot tersimpan di backend/test-results/ui-filters/.

## Batas verifikasi

- Dua peringatan konvergensi ARIMA muncul pada data pengujian. Tidak ada test gagal.
- Data transaksi pengujian bersifat sintetis di database isolasi. Database operasional localhost saat diperiksa baru memiliki satu hari penjualan selesai; validasi akurasi bisnis nyata masih membutuhkan histori yang cukup.
- Uji fisik cabut/colok ESP32, Wi-Fi, kalibrasi beban, dan drift sensor belum dilakukan pada run ini.
- Pengiriman ke mailbox nyata, audit visual seluruh alur aplikasi, UAT UMKM, dan SUS belum dijalankan. QA browser di atas terbatas pada filter dan modal.
- Tidak ada perubahan yang dipasang ke server publik pada run ini.
- Skrip lint belum dijalankan karena ESLint belum menjadi dependency proyek.
