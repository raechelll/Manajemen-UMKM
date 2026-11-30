# Deploy SIMPAS UMKM ke server

| Domain tunnel | Origin pada server |
| --- | --- |
| `https://simpas-umkm.rachel.my.id` | `http://localhost:8093` |
| `https://api-simpas-umkm.rachel.my.id` | `http://localhost:8092` |
| `wss://mqtt-simpas-umkm.rachel.my.id` | `http://localhost:9002` |

Frontend menggunakan `/api` pada domain web supaya cookie login juga tersedia untuk halaman dashboard. Domain API terpisah dapat digunakan untuk health check dan integrasi yang tidak bergantung pada cookie browser. Konfigurasi port mengasumsikan tunnel berjalan pada host server. Jika tunnel dijalankan di container, `localhost` mengarah ke container tunnel itu sendiri. Hubungkan tunnel ke jaringan Compose dan pakai nama layanan serta port internal `frontend:3000`, `backend:8000`, dan `mqtt:9001`.

## Upload

Dari PowerShell di Windows:

```powershell
$arsip = Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'simpas-umkm-server.tar.gz'
scp "$arsip" rachel@100.78.161.35:/home/rachel/apps/
ssh rachel@100.78.161.35
```

Di server, jika proyek sudah berjalan, backup database dengan konfigurasi Compose yang sedang dipakai sebelum mengekstrak arsip. Simpan juga salinan `.env` dan `backend/uploads` server. Gunakan direktori, nama proyek Compose, dan nilai PostgreSQL yang sama agar volume lama tetap dipakai.

```bash
cd /home/rachel/apps/simpas-umkm
umask 077
docker compose exec -T postgres sh -c 'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc' > "../simpas-before-update-$(date +%Y%m%d-%H%M%S).dump"
```

Ekstrak paket:

```bash
cd /home/rachel/apps
mkdir -p simpas-umkm
tar -xzf simpas-umkm-server.tar.gz -C simpas-umkm
cd simpas-umkm
mkdir -p backend/uploads backend/backups
umask 077
test -f .env || cp .env.server.example .env
chmod 600 .env
nano .env
```

Isi `POSTGRES_DB`, `POSTGRES_USER`, dan `POSTGRES_PASSWORD` sesuai volume lama jika sudah ada. Untuk instalasi baru, buat kata sandi database, JWT, dan MQTT yang berbeda dengan `openssl rand -hex 32`. Pakai port 8093, 8092, dan 9002. Atur SMTP jika fitur reset kata sandi lewat email akan dipakai.

Buat berkas kata sandi MQTT jika belum ada. Ganti `simpas` dengan nilai `MQTT_USERNAME` dari `.env`, lalu masukkan kata sandi yang sama dengan `MQTT_PASSWORD` saat diminta.

```bash
if [ ! -f mqtt/config/server.passwd ]; then
  docker run --rm -it --user 0:0 \
    -v "$PWD/mqtt/config:/config" --entrypoint /bin/sh \
    eclipse-mosquitto:2.1.2-alpine \
    -ec 'umask 077; mosquitto_passwd -c /config/server.passwd "$1"; chown 1883:1883 /config/server.passwd; chmod 600 /config/server.passwd' sh simpas
fi
```

## Docker

```bash
docker compose -f compose.server.yml config --quiet
docker compose -f compose.server.yml build
docker compose -f compose.server.yml up -d postgres mqtt
docker compose -f compose.server.yml run --rm backend alembic upgrade head
```

Untuk instalasi baru atau jika superadmin masih memakai kata sandi demo, jalankan perintah berikut dan isi kata sandi baru saat diminta. Lewati langkah ini jika superadmin server sudah memakai kata sandi sendiri dan akun serta hak akses sudah disiapkan.

```bash
docker compose -f compose.server.yml run --rm backend python scripts/seed.py
```

Mulai aplikasi. Jika instalasi lama masih menjalankan pgAdmin, hentikan layanan tersebut dari konfigurasi lama atau batasi aksesnya.

```bash
docker compose -f compose.server.yml up -d
docker compose -f compose.server.yml ps
curl -fsS http://127.0.0.1:8092/health
curl -fsS http://127.0.0.1:8093/api/health
curl -fsS https://simpas-umkm.rachel.my.id/api/health
```

Buka domain web dan uji login serta logout. MQTT memakai WebSocket melalui domain tunnel pada port 443. Port MQTT TCP 1883 hanya tersedia di jaringan Docker. Perangkat yang hanya mendukung MQTT TCP memerlukan jalur jaringan terpisah, misalnya VPN dengan broker yang bisa diakses lewat VPN.

## Akun demo

Masuk sebagai Superadmin, buka Pengaturan → Akun Demo, dan aktifkan **Tampilkan akun demo di halaman login**. Tambah akun dengan nama, email, role, dan kata sandi, atau ubah kata sandi akun demo lama. Di server, tombol demo hanya mengisi email dan akun dengan kata sandi bawaan tidak muncul. Akun Admin dan Superadmin masuk lewat formulir biasa.

## Pembaruan ke 20261129_19

Backup database sebelum migrasi. Setelah mengekstrak arsip, build image terbaru dan jalankan migrasi sebelum menjalankan ulang backend. Perintah memakai direktori/nama proyek Compose yang sama dengan instalasi server sebelumnya.

```bash
docker compose -f compose.server.yml build backend frontend
docker compose -f compose.server.yml run --rm backend alembic upgrade head
docker compose -f compose.server.yml up -d backend frontend
```

Pengaturan → Notifikasi menyediakan tombol pengiriman otomatis. Isi Email dukungan dan SMTP terlebih dahulu, lalu pilih kategori notifikasi dan simpan pengaturan. Pengiriman otomatis tidak aktif secara bawaan. Evaluasi pembanding prediksi muncul setelah prediksi dijalankan ulang dengan histori yang cukup.
