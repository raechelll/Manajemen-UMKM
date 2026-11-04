# Kebutuhan Nonfungsional

| ID | Aspek | Kebutuhan | Evidence implementasi | Status |
|---|---|---|---|---|
| NFR-SEC-001 | Security | Endpoint dilindungi autentikasi dan permission backend | Dependency `get_current_user`/`require_permission`, cookie HTTP-only | Implemented |
| NFR-SEC-002 | Security | Password/token tidak masuk audit log | Hash Argon2, detail audit terkontrol, automated secret scan | Tested |
| NFR-INT-001 | Data integrity | Qty positif, price nonnegatif, status valid, relasi konsisten | PostgreSQL CHECK, UNIQUE, FK, transaction lock | Implemented/Tested |
| NFR-CON-001 | Concurrency | Sale/receipt paralel tidak menyebabkan stok negatif/over-receive | `FOR UPDATE` dan integration test paralel | Tested |
| NFR-AUD-001 | Auditability | Aksi kritis menyimpan user, waktu, IP, dan detail aman | `log_aktivitas`; lokasi bila browser mengizinkan | Implemented/Tested |
| NFR-IOT-001 | Reliability | Satu payload buruk tidak menghentikan consumer | Exception isolation, ingest error log, reconnect | Tested secara software |
| NFR-PERF-001 | Performance | Summary/report dihitung di database, bukan menghitung semua row di UI | COUNT/SUM/AVG/GROUP BY dan pagination backend | Implemented |
| NFR-PERF-002 | Performance | Kolom filter/join penting memiliki index terarah | Migration `20261011_16` | Implemented |
| NFR-USA-001 | Usability | UI responsif dan teks tidak pecah di tengah kata | Table wrapper horizontal, min-width, badge nowrap | Implemented; regression visual formal belum dijalankan |
| NFR-I18N-001 | Localization | UI mendukung ID/EN dan preferensi bertahan | Provider i18n dan penyimpanan preferensi browser | Implemented |
| NFR-MTN-001 | Maintainability | Perubahan schema versioned dan instalasi bersih dapat dibangun | Alembic base sampai revision 16 | Tested |
| NFR-BKP-001 | Recoverability | Backup diverifikasi dan restore tidak setengah jalan | Metadata, safety backup, `psql --single-transaction` | Tested pada database isolasi |
| NFR-AVL-001 | Availability | Service dapat restart dan mendeteksi dependency | Docker restart policy, healthcheck DB/MQTT, `/health` API | Implemented |

## Target deployment produksi

Fitur berikut adalah pekerjaan deployment, bukan klaim kondisi development:

- TLS HTTPS serta secure cookie melalui konfigurasi production.
- MQTT username/password, ACL topic, dan TLS.
- Secret non-default di secret manager/environment.
- Retention backup dan penyimpanan di luar host aplikasi.
- Monitoring resource, error, latency, dan kapasitas database.

