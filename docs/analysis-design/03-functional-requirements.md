# Kebutuhan Fungsional

Format: ID, deskripsi, aktor, prasyarat, input, proses, dan output.

## Akses dan administrasi

| ID | Deskripsi | Aktor | Prasyarat | Input | Proses | Output |
|---|---|---|---|---|---|---|
| FR-AUTH-001 | Masuk ke aplikasi | Semua pengguna | Akun aktif dan tidak dihapus | Email, password | Verifikasi hash, role, lalu buat cookie JWT | Sesi dan data user |
| FR-AUTH-002 | Keluar dari aplikasi | Pengguna login | Sesi valid | - | Catat audit dan hapus cookie | Sesi berakhir |
| FR-RBAC-001 | Mengelola role dan permission | Superadmin | Permission sesuai | Role, daftar permission | Validasi backend dan simpan relasi | Hak akses terbaru |
| FR-USR-001 | Mengelola pengguna | Admin berizin | Role tersedia | Identitas, role, status | Create/update/soft delete/restore | Data pengguna terkontrol |
| FR-BKP-001 | Membuat backup | Admin berizin | Tool PostgreSQL tersedia | Format, pilihan tabel | Dump, verifikasi file, simpan metadata | File backup valid |
| FR-RST-001 | Memulihkan database | Admin berizin | Backup penuh valid | File, konfirmasi | Safety backup dan restore satu transaksi | Database dipulihkan atau rollback |

## Master data dan transaksi

| ID | Deskripsi | Aktor | Prasyarat | Input | Proses | Output |
|---|---|---|---|---|---|---|
| FR-MST-001 | Mengelola produk, supplier, gudang, pelanggan, kategori, satuan | Admin/Purchasing | Permission modul | Field master | Validasi unik/FK dan soft delete | Master data aktif/dihapus |
| FR-PUR-001 | Membuat purchase order | Purchasing | Supplier, gudang, produk aktif | Header dan item PO | Simpan status DRAFT tanpa movement | Draft PO |
| FR-PUR-002 | Submit/cancel PO | Purchasing | PO masih DRAFT | ID PO | Lock row dan ubah status | DIPESAN/DIBATALKAN |
| FR-REC-001 | Menerima barang sebagian/penuh | Petugas Gudang | PO DIPESAN | Qty per detail | Lock PO/detail, cek sisa, buat receipt dan movement masuk | Receipt serta stok bertambah |
| FR-SAL-001 | Membuat penjualan | Owner/Admin berizin | Gudang dan produk aktif | Header dan item sale | Simpan DRAFT | Draft penjualan |
| FR-SAL-002 | Menyelesaikan penjualan | Aktor berizin | Sale DRAFT, stok cukup | ID sale | Lock, validasi stok, movement keluar, status SELESAI | Stok berkurang sekali |
| FR-INV-001 | Menyesuaikan stok | Petugas berizin | Alasan koreksi tersedia | Produk, gudang, jenis, qty | Validasi lalu movement adjustment | Audit koreksi stok |

## IoT, analitik, dan laporan

| ID | Deskripsi | Aktor | Prasyarat | Input | Proses | Output |
|---|---|---|---|---|---|---|
| FR-IOT-001 | Menerima reading MQTT | Consumer | Device dan sensor terdaftar | Topic, JSON/value | Validasi identitas, range, status, message ID | Reading atau log error |
| FR-IOT-002 | Membuat alert threshold | Consumer | Reading OK dan threshold aktif | Nilai sensor | Bandingkan batas tanpa menduplikasi alert | Alert BARU bila menyimpang |
| FR-IOT-003 | Membandingkan stok fisik | User monitoring | Sensor berat dipetakan ke produk | Filter produk/gudang | Bandingkan latest OK reading dengan aggregate movement | Selisih dan status pemeriksaan |
| FR-PRED-001 | Menjalankan forecast | Data Analyst | Minimum 3 hari aktif dan coverage 14 hari | Model, produk, rentang, horizon | Daily zero-fill, split waktu, train/evaluate/forecast | Run, metric, result, restock |
| FR-PRED-002 | Membandingkan model | Data Analyst | Run pada produk/periode sama | Produk dan periode | Urutkan WAPE, fallback RMSE | Model terbaik dan alasan berbasis metric |
| FR-RESTOCK-001 | Membuat draft PO dari restock | Purchasing | Rekomendasi belum diproses, supplier utama ada | Rekomendasi, gudang | Guard status dan create satu draft PO | Draft PO serta rekomendasi DIPROSES |
| FR-REP-001 | Melihat/export laporan | User berizin | Data tersedia | Tanggal dan filter modul | Query aggregate/pagination di backend | Preview dan file export |

