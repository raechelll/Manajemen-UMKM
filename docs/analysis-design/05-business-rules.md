# Aturan Bisnis

| ID | Aturan | Enforcement |
|---|---|---|
| BR-STK-001 | PO DRAFT/DIPESAN tidak mengubah stok. | Movement hanya dibuat oleh receipt. |
| BR-STK-002 | Receipt menambah stok sesuai jumlah aktual diterima. | Transaction receipt dan `MASUK`. |
| BR-STK-003 | Total receipt tidak boleh melebihi qty detail PO. | Row lock + validasi remaining; 409 `OVER_RECEIVE`. |
| BR-STK-004 | Sale SELESAI mengurangi stok tepat satu kali. | State guard + movement `KELUAR`. |
| BR-STK-005 | Stok hasil agregasi movement tidak boleh negatif. | Lock produk-gudang + 409 `STOCK_INSUFFICIENT`. |
| BR-STK-006 | Koreksi resmi hanya melalui stock adjustment. | Movement `PENYESUAIAN_MASUK/KELUAR`. |
| BR-STK-007 | Movement finalized tidak diedit langsung. | Referensi transaksi dan ledger append-oriented. |
| BR-IOT-001 | Stok fisik IoT tidak otomatis mengubah stok sistem. | Endpoint comparison bersifat read-only. |
| BR-IOT-002 | Hanya reading berstatus OK yang dipakai trend/comparison. | Filter backend; ERROR/NO_DATA bernilai NULL. |
| BR-IOT-003 | Device/sensor asing tidak dibuat otomatis. | Payload diabaikan dan masuk `log_ingest_iot`. |
| BR-IOT-004 | `message_id` yang sama hanya menghasilkan satu reading. | Unique partial index. |
| BR-PRED-001 | Forecast ditolak bila kurang dari 3 hari aktif atau coverage <14 hari. | 409 `PREDICTION_DATA_INSUFFICIENT`. |
| BR-PRED-002 | Tanggal tanpa sale menjadi demand 0; transaksi asli tidak diubah. | Preprocessing daily zero-fill. |
| BR-PRED-003 | Data testing harus setelah training. | Chronological holdout/rolling-origin. |
| BR-PRED-004 | Outlier hanya ditandai, tidak otomatis dihapus. | Diagnostic IQR count. |
| BR-RST-001 | Restock dihitung dari kebutuhan forecast, stok minimum, dan stok tersedia. | Service analytics dan hasil database. |
| BR-RST-002 | Satu rekomendasi hanya dapat membuat satu draft PO. | Status lock/guard menjadi DIPROSES. |
| BR-DEL-001 | Data dihapus ditampilkan per modul. | `deleted_at` dan permission `.deleted.*`. |
| BR-DEL-002 | Data yang menopang histori tidak boleh dihapus permanen. | FK tanpa cascade dan 409 `RESOURCE_IN_USE`. |
| BR-DEL-003 | Restore ditolak bila nilai unik sudah dipakai row aktif. | Constraint unik dan 409 `RESTORE_UNIQUE_CONFLICT`. |
| BR-ADM-001 | Superadmin utama tidak dapat dihapus. | Guard backend berdasarkan flag/policy. |
| BR-BKP-001 | Restore UI hanya menerima backup PostgreSQL penuh yang tervalidasi. | Scope marker, format/content check, size limit. |

