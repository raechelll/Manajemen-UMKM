# Strategi Pengujian

## Lapisan pengujian

| Lapisan | Tujuan | Implementasi |
|---|---|---|
| Unit | Rumus metric, split, sparse data, validasi backup | `test_analytics_engine.py`, `test_backup_validation.py` |
| Integration API/DB | Transaksi, concurrency, RBAC, session, delete, audit | `test_core_acceptance.py` |
| MQTT software | Duplicate, out-of-order, invalid, error state, unknown sensor | Test consumer langsung dengan PostgreSQL isolasi |
| Restore nyata | Backup-modify-restore dan verifikasi marker | Database bernama `iotumkm_validation_*` |
| Compile/build | Konsistensi Python, TypeScript, Next.js production | compileall, `tsc`, `next build` |
| Manual UI | Responsive, bilingual, tema, wrapping | Checklist; belum regression visual formal |
| Hardware | Sensor, tare, kalibrasi, Wi-Fi, drift | `PENDING_HARDWARE` |

## Isolasi dan data

Skrip `scripts/run_acceptance_tests.ps1` membuat database baru dengan prefix
`iotumkm_validation_`, meng-clone struktur/data development, menjalankan migration
dan seed secara idempotent, lalu menjalankan Pytest. Restore test memiliki guard
yang gagal bila URL database tidak mengandung prefix tersebut.

Data transaksi pengujian dibuat melalui API resmi. SQL langsung hanya dipakai
untuk fixture unik, mengatur kondisi keamanan sementara, dan assertion database.
Setiap run menghasilkan JUnit XML di
`backend/test-results/acceptance-junit.xml`.

## Kasus risiko tinggi

1. Dua sale qty 8 pada stok 10: hanya satu complete.
2. Dua receipt qty 3 pada sisa PO 5: hanya satu diterima.
3. Complete sale/rekomendasi yang sama dua kali: aksi kedua 409.
4. Message ID MQTT yang sama: satu reading dan tidak ada alert ganda.
5. Backup, ubah marker, restore: marker hilang kembali.
6. Product/supplier/warehouse historis: permanent delete 409.
7. Role/session berubah setelah login: backend memakai kondisi terbaru.

## Status dan evidence

Status rinci ada di `docs/acceptance-test.md`; hasil run terakhir dicatat pada
`docs/software-test-report.md`. `PASS` hanya digunakan bila assertion benar-benar
dijalankan. UAT dan SUS tidak diberi skor sebelum diisi responden nyata.

