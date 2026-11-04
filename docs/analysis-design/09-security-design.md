# Desain Keamanan

## Authentication dan session

- Password disimpan sebagai hash Argon2.
- Login menghasilkan JWT pada cookie HTTP-only, `SameSite=Lax`.
- Cookie `Secure` aktif saat `APP_ENV=production`.
- Setiap request mengambil user dan role terbaru dari database; user disabled,
  soft-deleted, atau kehilangan permission ditolak tanpa menunggu token berakhir.
- Logout menghapus cookie dan mencatat audit log.

## Authorization

Endpoint menggunakan `require_permission(...)`. Penyembunyian menu hanya UX dan
bukan kontrol keamanan. Automated test mengakses API secara langsung untuk
membuktikan Owner/Petugas Gudang/Data Analyst tidak dapat memakai endpoint di
luar kewenangan.

## Proteksi data

- Pydantic memvalidasi bentuk input; PostgreSQL menjaga FK, CHECK, dan UNIQUE.
- Transaction dan row lock melindungi race condition stok.
- Permanent delete dependency menghasilkan `RESOURCE_IN_USE`.
- Superadmin utama dilindungi dari soft/permanent delete.
- Audit log tidak menyimpan password, JWT, atau bearer token; test memindai detail log.

## Backup/restore

- Nama file dibatasi ke basename aman dan file memiliki batas ukuran.
- Restore memerlukan marker backup penuh SIMPAS dan format PostgreSQL.
- File diperiksa sebagai UTF-8/SQL yang dapat dibaca.
- Safety backup dibuat sebelum restore.
- `psql --set ON_ERROR_STOP=1 --single-transaction` mencegah half-restore.
- Operasi sukses dan gagal dicatat ke riwayat backup serta activity log.

## Risiko tersisa sebelum produksi

| Risiko | Mitigasi deployment |
|---|---|
| MQTT anonymous pada development | Aktifkan credential, ACL per device, TLS |
| Default development accounts | Ganti/hapus credential sebelum production |
| Secret environment lokal | Gunakan secret store dan rotasi key |
| Tidak ada rate limit eksplisit | Tambahkan reverse proxy/rate limiting |
| Backup berada di host yang sama | Salin terenkripsi ke storage terpisah |
| Lokasi termasuk data sensitif | Consent satu kali, minimisasi, retention policy |

