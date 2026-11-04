# Acceptance Test SIMPAS UMKM

Dokumen ini membedakan pengujian software otomatis, pengujian manual yang belum
dijalankan, dan pengujian fisik yang menunggu hardware. `PASS` hanya boleh
dicantumkan setelah test benar-benar dijalankan pada database isolasi.

## Lingkungan dan aturan

- Database otomatis harus bernama dengan awalan `iotumkm_validation_` dan bukan database utama.
- Semua transaksi pengujian dibuat melalui endpoint bisnis; SQL langsung hanya dipakai untuk fixture terisolasi dan assertion.
- Pengujian restore wajib memakai database isolasi.
- Sensor fisik belum tersedia. Semua kasus fisik berstatus `PENDING_HARDWARE`.
- Bukti otomatis utama: `backend/tests/`, JUnit XML, dan `docs/software-test-report.md`.

## Matriks acceptance software

| ID | Modul | Prasyarat | Langkah ringkas | Hasil yang diharapkan | Hasil aktual | Status | Evidence |
|---|---|---|---|---|---|---|---|
| TC-PUR-001 | Pembelian | Supplier, produk, gudang aktif | Buat lalu submit PO | PO `DIPESAN`; stok tidak berubah | Diverifikasi otomatis pada siklus penuh | PASS | `test_full_supply_chain_prediction_restock_cycle` |
| TC-REC-001 | Penerimaan | PO qty 10 | Terima 4 lalu 6 | Status `DIPESAN` lalu `DITERIMA`; stok +4 lalu +10 | Assertion database sesuai | PASS | `test_partial_receipt_and_over_receive_are_transactional` |
| TC-REC-002 | Penerimaan | PO sudah diterima penuh | Terima ekstra 1 | HTTP 409; stok dan movement tidak bertambah | Ditolak tanpa perubahan stok | PASS | test yang sama |
| TC-REC-003 | Penerimaan | Sisa PO 5 | Dua receipt qty 3 paralel | Hanya satu berhasil; total 3, bukan 6 | Satu 201 dan satu 409 | PASS | `test_concurrent_receipts_cannot_exceed_purchase` |
| TC-SAL-001 | Penjualan | Stok tersedia | Selesaikan sale | Satu movement keluar; stok berkurang tepat sekali | Assertion database sesuai | PASS | `test_full_supply_chain_prediction_restock_cycle` |
| TC-SAL-002 | Penjualan | Stok 10 | Dua sale qty 8 paralel | Hanya satu selesai; stok akhir 2 | Satu 200 dan satu 409 | PASS | `test_concurrent_sales_never_make_stock_negative_and_completion_is_idempotent` |
| TC-SAL-003 | Penjualan | Sale sudah selesai | Kirim complete kedua kali | HTTP 409; tidak ada movement ganda | Movement keluar tetap satu | PASS | test yang sama |
| TC-PRED-001 | Prediksi | <3 hari aktif / <14 titik | Jalankan evaluasi | Ditolak; tidak membuat forecast palsu | Rule kekurangan data tervalidasi | PASS | `test_insufficient_data_is_rejected_instead_of_fabricated` |
| TC-PRED-002 | Prediksi | 20 hari histori valid | Jalankan model | Split kronologis dan metadata tersimpan | Training/testing, snapshot, preprocessing tervalidasi | PASS | `test_full_supply_chain_prediction_restock_cycle` |
| TC-PRED-003 | Prediksi | Periode/produk sama | Jalankan Linear, RF, ARIMA | Dibandingkan dengan WAPE atau RMSE terendah | Endpoint comparison dan best process diuji | PASS | test yang sama |
| TC-PRED-004 | Prediksi | Actual mengandung nol | Hitung MAPE/WAPE | Tidak membagi nol; WAPE tetap tersedia | Nilai eksak tervalidasi | PASS | `test_zero_actuals_do_not_break_percentage_metrics` |
| TC-RST-001 | Restock | Forecast menghasilkan kekurangan | Buat draft PO | Supplier, produk, qty, harga, gudang sesuai | Row PO/detail sesuai rekomendasi | PASS | `test_full_supply_chain_prediction_restock_cycle` |
| TC-RST-002 | Restock | Rekomendasi sudah diproses | Klik buat PO lagi | HTTP 409; tidak ada PO kedua | Guard state tervalidasi | PASS | test yang sama |
| TC-IOT-001 | MQTT | Device/sensor test terdaftar | Kirim message_id sama dua kali | Satu reading saja | Unique idempotency tervalidasi | PASS | `test_mqtt_idempotency_error_state_ranges_and_event_time` |
| TC-IOT-002 | MQTT | Reading timestamp lama | Terima setelah reading baru | Histori memakai event time; last seen server tidak mundur | Event dan receive time terpisah | PASS | test yang sama |
| TC-IOT-003 | MQTT | Consumer aktif | Kirim malformed/out-of-range | Consumer tidak mati; reading normal tidak dibuat; error dicatat | Kode ingest tercatat | PASS | test yang sama |
| TC-IOT-004 | MQTT | Sensor melapor ERROR | Kirim status ERROR tanpa value | Nilai tetap NULL, bukan 0 | State `ERROR` tersimpan | PASS | test yang sama |
| TC-IOT-005 | MQTT | Kode tidak terdaftar | Kirim reading unknown | Tidak auto-create; warning tersimpan | `MQTT_SENSOR_UNKNOWN` tercatat | PASS | test yang sama |
| TC-BKP-001 | Backup | Database isolasi | Backup penuh | File ada, terbaca, ukuran dan metadata tercatat | File SQL tervalidasi | PASS | `test_z_backup_modify_restore_round_trip_on_isolated_database` |
| TC-BKP-002 | Restore | Backup penuh valid | Ubah marker lalu restore | Marker kembali ke kondisi backup; restore atomik | Marker hilang setelah restore | PASS | test yang sama |
| TC-BKP-003 | Backup | Tool gagal/corrupt/wrong format | Simulasikan kegagalan | Error jelas dan failure audit tersimpan | HTTP 500/422/404/403 sesuai kasus | PASS | `test_backup_failures_are_clear_and_audited`, `test_backup_validation.py` |
| TC-DEL-001 | Deleted | Produk sudah dipakai PO | Soft delete lalu permanent delete | HTTP 409, histori tidak rusak | `RESOURCE_IN_USE` | PASS | `test_relational_delete_and_restore_unique_conflict` |
| TC-DEL-002 | Deleted | Kode soft-deleted dipakai row aktif | Restore row lama | HTTP 409 | `RESTORE_UNIQUE_CONFLICT` | PASS | test yang sama |
| TC-DEL-003 | Deleted | Kategori tidak dipakai | Soft lalu permanent delete | Berhasil | Row dapat dihapus | PASS | test yang sama |
| TC-DEL-004 | Deleted | Supplier sudah dipakai transaksi | Soft delete lalu permanent delete | HTTP 409; supplier dan histori tetap ada | `RESOURCE_IN_USE`, lalu restore sukses | PASS | test yang sama |
| TC-DEL-005 | Deleted | Gudang sudah dipakai transaksi/movement | Soft delete lalu permanent delete | HTTP 409; gudang dan histori tetap ada | `RESOURCE_IN_USE`, lalu restore sukses | PASS | test yang sama |
| TC-RBAC-001 | RBAC | Role Owner/Warehouse | Akses endpoint mutasi/admin langsung | HTTP 403 | Backend menolak langsung | PASS | `test_rbac_session_refresh_and_superadmin_protection` |
| TC-SES-001 | Session | JWT invalid/expired | Akses `/auth/me` | HTTP 401 | Ditolak | PASS | test yang sama |
| TC-SES-002 | Session | Session aktif | Disable/delete/change role | Request berikut memakai kondisi DB terbaru | 401/403 sesuai kondisi | PASS | test yang sama |
| TC-SES-003 | Session | Login aktif | Logout lalu akses lagi | Cookie invalidated, HTTP 401 | Ditolak | PASS | test yang sama |
| TC-AUD-001 | Audit | Aksi acceptance sudah dijalankan | Periksa aksi kritis dan scan detail | Login/logout/transaksi/prediksi/delete/backup tercatat; tidak ada password/token | Semua aksi wajib ada; secret scan 0 row | PASS | `test_y_audit_log_covers_critical_actions_without_secrets` |
| TC-UI-001 | UI | Desktop/tablet/mobile | Audit seluruh route ID/EN, dark/light, wrapping | Layout dan terjemahan konsisten | Belum dijalankan sebagai regression visual formal | NOT_RUN | Isi screenshot/manual log saat diuji |

## Kasus hardware fisik

| ID | Kasus | Expected | Status |
|---|---|---|---|
| TC-HW-001 | Pembacaan SHT31 aktual | Suhu/kelembapan valid dan stabil | PENDING_HARDWARE |
| TC-HW-002 | Pembacaan HX711 aktual | Raw dan converted weight tersedia | PENDING_HARDWARE |
| TC-HW-003 | Tare load cell | Nilai kosong mendekati nol | PENDING_HARDWARE |
| TC-HW-004 | Kalibrasi beban 1 kg | Pembacaan mendekati referensi dalam toleransi yang disepakati | PENDING_HARDWARE |
| TC-HW-005 | Stabilitas jangka panjang | Drift dicatat dan dievaluasi | PENDING_HARDWARE |
| TC-HW-006 | Wi-Fi disconnect/reconnect | LWT/watchdog offline lalu reconnect | PENDING_HARDWARE |
| TC-HW-007 | ESP32 power-cycle | Boot reason, heartbeat, sequence tetap konsisten | PENDING_HARDWARE |
| TC-HW-008 | Perbandingan stok fisik nyata | Selisih tampil tanpa mengubah stok sistem otomatis | PENDING_HARDWARE |

## Cara menjalankan

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run_acceptance_tests.ps1
```

Jangan menjalankan restore test terhadap database `iotumkm` utama.
