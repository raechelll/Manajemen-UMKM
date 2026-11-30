import sys
from getpass import getpass
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from sqlalchemy import select, text

from app.core.database import SessionLocal
from app.core.config import settings
from app.core.security import hash_password
from app.models import Permission, Role, SystemSetting, User
from app.routers.settings import DEFAULTS

PERMISSIONS = [
    ("dashboard.read", "Lihat dashboard", "Dashboard"),
    ("users.read", "Lihat pengguna", "Administrasi"),
    ("users.update", "Ubah pengguna", "Administrasi"),
    ("users.reset_password", "Reset password pengguna", "Administrasi"),
    ("roles.read", "Lihat role dan hak akses", "Administrasi"),
    ("roles.update", "Ubah hak akses", "Administrasi"),
    ("logs.read", "Lihat log aktivitas", "Administrasi"),
    ("database.manage", "Kelola backup dan pemulihan", "Administrasi"),
    ("settings.update", "Ubah pengaturan aplikasi", "Administrasi"),
    ("master.read", "Lihat master data", "Master Data"),
    ("master.update", "Kelola master data", "Master Data"),
    ("inventory.read", "Lihat persediaan", "Persediaan"),
    ("inventory.update", "Kelola persediaan", "Persediaan"),
    ("inventory.adjust", "Buat penyesuaian stok", "Persediaan"),
    ("purchases.read", "Lihat pembelian", "Transaksi"),
    ("purchases.create", "Buat pembelian", "Transaksi"),
    ("purchases.update", "Kelola pembelian", "Transaksi"),
    ("purchases.submit", "Kirim pesanan pembelian", "Transaksi"),
    ("purchases.cancel", "Batalkan pembelian", "Transaksi"),
    ("receipts.read", "Lihat penerimaan barang", "Transaksi"),
    ("receipts.create", "Catat penerimaan barang", "Transaksi"),
    ("sales.read", "Lihat penjualan", "Transaksi"),
    ("sales.create", "Buat penjualan", "Transaksi"),
    ("sales.update", "Ubah penjualan draft", "Transaksi"),
    ("sales.complete", "Selesaikan penjualan dan keluarkan stok", "Transaksi"),
    ("sales.cancel", "Batalkan penjualan", "Transaksi"),
    ("iot.read", "Lihat IoT monitoring", "IoT"),
    ("iot.update", "Kelola perangkat dan sensor", "IoT"),
    ("analytics.read", "Lihat predictive analytics", "Analytics"),
    ("analytics.update", "Jalankan predictive analytics", "Analytics"),
    ("reports.read", "Lihat dan ekspor laporan", "Laporan"),
    ("products.deleted.read", "Lihat produk dihapus", "Produk"),
    ("products.deleted.restore", "Pulihkan produk", "Produk"),
    ("products.deleted.delete", "Hapus permanen produk", "Produk"),
    ("categories.deleted.read", "Lihat kategori dihapus", "Kategori Produk"),
    ("categories.deleted.restore", "Pulihkan kategori", "Kategori Produk"),
    ("categories.deleted.delete", "Hapus permanen kategori", "Kategori Produk"),
    ("units.deleted.read", "Lihat satuan dihapus", "Satuan"),
    ("units.deleted.restore", "Pulihkan satuan", "Satuan"),
    ("units.deleted.delete", "Hapus permanen satuan", "Satuan"),
    ("suppliers.deleted.read", "Lihat supplier dihapus", "Supplier"),
    ("suppliers.deleted.restore", "Pulihkan supplier", "Supplier"),
    ("suppliers.deleted.delete", "Hapus permanen supplier", "Supplier"),
    ("warehouses.deleted.read", "Lihat gudang dihapus", "Gudang"),
    ("warehouses.deleted.restore", "Pulihkan gudang", "Gudang"),
    ("warehouses.deleted.delete", "Hapus permanen gudang", "Gudang"),
    ("customers.deleted.read", "Lihat pelanggan dihapus", "Pelanggan"),
    ("customers.deleted.restore", "Pulihkan pelanggan", "Pelanggan"),
    ("customers.deleted.delete", "Hapus permanen pelanggan", "Pelanggan"),
    ("users.deleted.read", "Lihat pengguna dihapus", "Pengguna"),
    ("users.deleted.restore", "Pulihkan pengguna", "Pengguna"),
    ("users.deleted.delete", "Hapus permanen pengguna", "Pengguna"),
    ("iot.devices.deleted.read", "Lihat perangkat IoT dihapus", "IoT - Perangkat"),
    ("iot.devices.deleted.restore", "Pulihkan perangkat IoT", "IoT - Perangkat"),
    ("iot.devices.deleted.delete", "Hapus permanen perangkat IoT", "IoT - Perangkat"),
    ("iot.sensors.deleted.read", "Lihat sensor dihapus", "IoT - Sensor"),
    ("iot.sensors.deleted.restore", "Pulihkan sensor", "IoT - Sensor"),
    ("iot.sensors.deleted.delete", "Hapus permanen sensor", "IoT - Sensor"),
    ("iot.thresholds.deleted.read", "Lihat ambang sensor dihapus", "IoT - Ambang Sensor"),
    ("iot.thresholds.deleted.restore", "Pulihkan ambang sensor", "IoT - Ambang Sensor"),
    ("iot.thresholds.deleted.delete", "Hapus permanen ambang sensor", "IoT - Ambang Sensor"),
    ("analytics.models.deleted.read", "Lihat model prediksi dihapus", "Analitik - Model"),
    ("analytics.models.deleted.restore", "Pulihkan model prediksi", "Analitik - Model"),
    ("analytics.models.deleted.delete", "Hapus permanen model prediksi", "Analitik - Model"),
]

ROLE_ACCESS = {
    "SUPERADMIN": [code for code, _, _ in PERMISSIONS],
    "ADMIN": [code for code, _, _ in PERMISSIONS],
    "OWNER": ["dashboard.read", "master.read", "inventory.read", "purchases.read", "receipts.read", "sales.read", "sales.create", "sales.update", "sales.complete", "sales.cancel", "analytics.read", "reports.read", "iot.read"],
    "PURCHASING": ["dashboard.read", "master.read", "master.update", "purchases.read", "purchases.create", "purchases.update", "purchases.submit", "purchases.cancel", "receipts.read", "inventory.read", "analytics.read"],
    "PETUGAS_GUDANG": ["dashboard.read", "master.read", "master.update", "inventory.read", "inventory.adjust", "iot.read", "iot.update", "purchases.read", "receipts.read", "receipts.create"],
    "DATA_ANALYST": ["dashboard.read", "master.read", "inventory.read", "analytics.read", "analytics.update", "reports.read"],
}


def seed() -> None:
    production = settings.app_env == "production"
    with SessionLocal() as db:
        permission_map = {}
        for code, name, group in PERMISSIONS:
            item = db.scalar(select(Permission).where(Permission.kode == code))
            if not item:
                item = Permission(kode=code, nama=name, grup=group)
                db.add(item)
            permission_map[code] = item
        db.flush()

        role_map = {}
        for name, codes in ROLE_ACCESS.items():
            role = db.scalar(select(Role).where(Role.nama_role == name))
            if not role:
                description = None if name == "OWNER" else f"Hak akses standar untuk {name.replace('_', ' ').title()}"
                role = Role(nama_role=name, deskripsi=description)
                role.permissions = [permission_map[code] for code in codes]
                db.add(role)
            elif not production or name == "SUPERADMIN":
                if name == "OWNER":
                    role.deskripsi = None
                role.permissions = [permission_map[code] for code in codes]
            role_map[name] = role
        db.flush()

        admin = db.scalar(select(User).where(User.is_superadmin.is_(True)))
        if production:
            if admin and admin.deleted_at is not None:
                raise SystemExit("Superadmin ditandai terhapus. Periksa database sebelum melanjutkan.")
            email = admin.email if admin else input("Email superadmin: ").strip().lower()
            if not email or "@" not in email:
                raise SystemExit("Email superadmin tidak valid.")
            if not admin and db.scalar(select(User).where(User.email == email)):
                raise SystemExit("Email sudah digunakan.")
            print(f"Menetapkan kata sandi superadmin untuk {email}.")
            password = getpass("Kata sandi baru (minimal 16 karakter): ")
            if len(password) < 16 or password != getpass("Ulangi kata sandi: "):
                raise SystemExit("Kata sandi terlalu pendek atau tidak cocok.")
            if not admin:
                admin = User(nama="Superadmin SIMPAS", email=email, role=role_map["SUPERADMIN"])
                db.add(admin)
            admin.password_hash = hash_password(password)
            admin.status_aktif = True
            admin.is_superadmin = True
            admin.is_demo = False
            for key, value in DEFAULTS.items():
                if not db.get(SystemSetting, key):
                    db.add(SystemSetting(kunci=key, nilai=value))
            db.commit()
            print("Superadmin dan konfigurasi dasar server siap.")
            return

        if not admin:
            admin = db.scalar(select(User).where(User.email == "admin@iotumkm.local"))
        if not admin:
            admin = User(
                nama="Superadmin SIMPAS",
                email="admin@iotumkm.local",
                password_hash=hash_password("admin123"),
                role=role_map["SUPERADMIN"],
                status_aktif=True,
                is_superadmin=True,
                is_demo=True,
            )
            db.add(admin)
        else:
            admin.nama = "Superadmin SIMPAS"
            admin.email = "admin@iotumkm.local"
            admin.role = role_map["SUPERADMIN"]
            admin.status_aktif = True
            admin.is_superadmin = True
        demo_users = [
            ("Admin SIMPAS", "staff@iotumkm.local", "ADMIN"),
            ("Ratna Pemilik", "owner@iotumkm.local", "OWNER"),
            ("Bima Purchasing", "purchasing@iotumkm.local", "PURCHASING"),
            ("Dian Petugas Gudang", "gudang@iotumkm.local", "PETUGAS_GUDANG"),
            ("Arif Data Analyst", "analyst@iotumkm.local", "DATA_ANALYST"),
        ]
        for name, email, role_name in demo_users:
            if not db.scalar(select(User).where(User.email == email)):
                db.add(User(nama=name, email=email, password_hash=hash_password("demo1234"), role=role_map[role_name], status_aktif=True, is_demo=True))
        for key, value in DEFAULTS.items():
            if not db.get(SystemSetting, key):
                db.add(SystemSetting(kunci=key, nilai=value))

        # Seed data operasional pada schema existing. Semua perintah aman dijalankan ulang.
        db.execute(text("INSERT INTO kategori_produk (nama_kategori) VALUES ('Bahan Pangan'), ('Kemasan') ON CONFLICT DO NOTHING"))
        if not db.execute(text("SELECT 1 FROM satuan WHERE nama_satuan='Kilogram'")).first():
            db.execute(text("INSERT INTO satuan (nama_satuan, simbol) VALUES ('Kilogram', 'kg'), ('Pcs', 'pcs')"))
        category_id = db.execute(text("SELECT id_kategori FROM kategori_produk WHERE nama_kategori='Bahan Pangan'")).scalar_one()
        unit_id = db.execute(text("SELECT id_satuan FROM satuan WHERE nama_satuan='Kilogram'")).scalar_one()
        db.execute(text("""
            INSERT INTO produk (id_kategori,id_satuan,kode_produk,nama_produk,jenis_produk,stok_minimum)
            VALUES (:category,:unit,'PRD-BB-001','Tepung Premium','BAHAN_BAKU',50),
                   (:category,:unit,'PRD-BB-002','Gula Kristal','BAHAN_BAKU',30)
            ON CONFLICT DO NOTHING
        """), {"category": category_id, "unit": unit_id})
        if not db.execute(text("SELECT 1 FROM supplier WHERE nama_supplier='CV Pangan Nusantara'")).first():
            db.execute(text("INSERT INTO supplier (nama_supplier,telepon,email,alamat) VALUES ('CV Pangan Nusantara','021-555-0148','halo@pangan.test','Jakarta')"))
        supplier_id = db.execute(text("SELECT id_supplier FROM supplier WHERE nama_supplier='CV Pangan Nusantara'")).scalar_one()
        db.execute(text("""
            INSERT INTO supplier_produk (id_supplier,id_produk,harga_beli,lead_time_hari,is_supplier_utama)
            SELECT :supplier,p.id_produk,CASE p.kode_produk WHEN 'PRD-BB-001' THEN 12000 ELSE 15000 END,3,true
            FROM produk p WHERE p.kode_produk IN ('PRD-BB-001','PRD-BB-002')
            ON CONFLICT (id_supplier,id_produk) DO NOTHING
        """), {"supplier": supplier_id})
        if not db.execute(text("SELECT 1 FROM gudang WHERE nama_gudang='Gudang Utama'")).first():
            db.execute(text("INSERT INTO gudang (nama_gudang,alamat,keterangan) VALUES ('Gudang Utama','Jakarta Timur','Pusat penyimpanan dan IoT monitoring')"))
        db.execute(text("INSERT INTO jenis_sensor (nama_jenis,satuan_ukur) VALUES ('Suhu','°C'),('Kelembapan','%RH'),('Gas VOC','ppm'),('Getaran','mm/s') ON CONFLICT (nama_jenis) DO NOTHING"))
        warehouse_id = db.execute(text("SELECT id_gudang FROM gudang WHERE nama_gudang='Gudang Utama'")).scalar_one()
        db.execute(text("""
            INSERT INTO perangkat_iot (id_gudang,kode_perangkat,nama_perangkat,tipe_perangkat,status,waktu_terakhir_online)
            VALUES (:warehouse,'IOT-GW-001','Gateway Gudang Utama','ESP32 Gateway','ONLINE',now()),
                   (:warehouse,'IOT-GW-002','Gateway Zona B','ESP32 Gateway','GANGGUAN',now() - interval '12 minutes')
            ON CONFLICT DO NOTHING
        """), {"warehouse": warehouse_id})
        gateway_id = db.execute(text("SELECT id_perangkat FROM perangkat_iot WHERE kode_perangkat='IOT-GW-001'")).scalar_one()
        for index, sensor_type in enumerate(("Suhu", "Kelembapan", "Gas VOC", "Getaran"), start=1):
            sensor_type_id = db.execute(text("SELECT id_jenis_sensor FROM jenis_sensor WHERE nama_jenis=:name"), {"name": sensor_type}).scalar_one()
            db.execute(text("""
                INSERT INTO sensor (id_perangkat,id_jenis_sensor,kode_sensor,nama_sensor,is_aktif)
                VALUES (:gateway,:sensor_type,:code,:name,true)
                ON CONFLICT DO NOTHING
            """), {"gateway": gateway_id, "sensor_type": sensor_type_id, "code": f"SNS-{index:03d}", "name": f"Sensor {sensor_type} Zona A"})
        if db.execute(text("SELECT to_regclass('public.model_prediksi')")).scalar_one():
            model_seeds = (
                ("Demand Linear V1", "LINEAR_REGRESSION", "{}"),
                ("Demand Forest V1", "RANDOM_FOREST", '{"n_estimators":100,"max_depth":10}'),
                ("Demand ARIMA V1", "ARIMA", '{"order":[1,1,1]}'),
            )
            for model_name, algorithm, parameters in model_seeds:
                db.execute(text("""
                    INSERT INTO model_prediksi
                        (nama_model,algoritma,versi,parameter_model,is_aktif,tanggal_dibuat)
                    SELECT CAST(:name AS varchar),CAST(:algorithm AS varchar),'v1.0',CAST(:parameters AS jsonb),true,now()
                    WHERE NOT EXISTS (
                        SELECT 1 FROM model_prediksi WHERE nama_model=CAST(:name AS varchar)
                    )
                """), {"name": model_name, "algorithm": algorithm, "parameters": parameters})
        db.commit()
        print("Seed selesai: role, permission, pengaturan, dan akun development tersedia.")


if __name__ == "__main__":
    seed()
