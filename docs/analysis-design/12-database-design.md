# Desain Database

## Tabel utama

| Tabel | Tujuan | PK | FK/constraint penting |
|---|---|---|---|
| `pengguna` | Akun, status, role, superadmin | `id_pengguna` | `id_role`; email unik; self FK deleted_by |
| `role`, `permission`, `role_permission` | RBAC | masing-masing ID/komposit | nama/kode unik; cascade hanya pada tabel relasi RBAC |
| `produk` | Master barang | `id_produk` | kategori, satuan; kode unik; stok minimum >=0; batas IoT terurut |
| `supplier`, `gudang`, `pelanggan` | Mitra dan lokasi | ID masing-masing | FK transaksi mencegah hapus histori |
| `supplier_produk` | Harga/lead time supplier per produk | `id_supplier_produk` | pasangan supplier-produk unik; harga >=0 |
| `pembelian` | Header PO | `id_pembelian` | supplier, gudang, user; nomor unik; enum status |
| `detail_pembelian` | Item PO | `id_detail_pembelian` | parent/product; qty >0; harga >=0 |
| `penerimaan_barang` | Header receipt | `id_penerimaan` | PO, user; nomor unik |
| `detail_penerimaan_barang` | Qty penerimaan per item PO | `id_detail_penerimaan` | receipt/detail PO; qty >0 |
| `penjualan`, `detail_penjualan` | Sale dan item | ID masing-masing | gudang/user/customer/product; qty >0; status valid |
| `pergerakan_stok` | Ledger stok immutable | `id_pergerakan` | product, warehouse, user, satu referensi transaksi; qty >0 |
| `penyesuaian_stok` | Alasan koreksi stok | `id_penyesuaian` | product, warehouse, user; qty >0 |
| `perangkat_iot` | Device dan heartbeat | `id_perangkat` | gudang; kode unik; status valid |
| `sensor` | Sensor pada device dan optional product mapping | `id_sensor` | device, jenis sensor, produk; kode unik |
| `pembacaan_sensor` | Histori event sensor | `id_pembacaan` | sensor; message ID unik; status/nilai konsisten |
| `ambang_sensor` | Threshold berlaku | `id_ambang` | sensor; min <= max; rentang waktu valid |
| `peringatan_sensor` | Alert sensor | `id_peringatan` | sensor dan handler; status/jenis valid |
| `model_prediksi` | Konfigurasi algoritma | `id_model` | algoritma dibatasi ke tiga model |
| `proses_prediksi` | Run, metadata, metric, snapshot | `id_proses_prediksi` | model, product, user; horizon/rentang valid |
| `hasil_prediksi` | Forecast per produk/tanggal | `id_hasil_prediksi` | run/product; nilai >=0; lower <= upper |
| `rekomendasi_restok` | Tindakan dari forecast | `id_rekomendasi` | result/supplier_product; qty >0; state valid |
| `log_aktivitas` | Audit user action | `id_log` | user SET NULL; timestamp indexed |
| `log_ingest_iot` | Audit payload MQTT ditolak | `id_log` | error code dan timestamp indexed |
| `riwayat_backup_database` | Metadata backup/restore | `id_backup` | user SET NULL; status/format valid |

## Prinsip referential integrity

Cascade hanya digunakan pada detail yang tidak bermakna tanpa parent (misalnya
detail PO ketika header benar-benar dapat dihapus). Foreign key transaksi ke
produk, supplier, dan gudang tidak memakai cascade. Akibatnya permanent delete
master historis gagal dan diterjemahkan menjadi `RESOURCE_IN_USE`.

Soft delete memakai `deleted_at` dan `deleted_by`; query aktif selalu memfilter
`deleted_at IS NULL`. Restore bergantung pada unique constraint sehingga konflik
kode/email tidak menghasilkan dua data aktif ambigu.

## Index hasil audit

Selain PK/unique index, revision `20261011_16` menambah index terarah untuk:

- pembelian/penjualan berdasarkan status dan tanggal;
- detail transaksi berdasarkan parent dan produk;
- supplier-product lookup;
- sensor berdasarkan device/product;
- threshold aktif berdasarkan sensor dan waktu;
- hasil prediksi berdasarkan run/product/tanggal;
- rekomendasi berdasarkan status/tanggal.

Index tidak ditambahkan ke setiap kolom agar biaya write tetap proporsional.

