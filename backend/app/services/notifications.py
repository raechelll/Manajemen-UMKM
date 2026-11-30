import logging
from datetime import datetime
from threading import Event, Thread
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

from sqlalchemy import text

from app.core.config import settings
from app.core.database import SessionLocal
from app.routers.inventory import STOCK_CTE
from app.services.email_delivery import send_email

logger = logging.getLogger(__name__)
CATEGORY_SETTINGS = {"LOW_STOCK": "notify_low_stock", "IOT_ALERT": "notify_iot_alerts", "DAILY": "daily_digest"}


def preferences(db) -> dict[str, str]:
    return dict(db.execute(text("SELECT kunci,nilai FROM pengaturan_sistem")).all())


def enabled(values: dict[str, str], category: str) -> bool:
    return (
        values.get("notification_worker_enabled", "false") == "true"
        and values.get("notification_email_enabled", "true") == "true"
        and values.get(CATEGORY_SETTINGS[category], "false") == "true"
    )


def collect_notifications() -> None:
    with SessionLocal() as db:
        if not db.execute(text("SELECT pg_try_advisory_xact_lock(60720261129)")).scalar_one():
            return
        values = preferences(db)
        recipient = values.get("support_email", "").strip()
        if not recipient or not any(enabled(values, kind) for kind in CATEGORY_SETTINGS):
            return
        try:
            zone = ZoneInfo(values.get("timezone", "Asia/Jakarta"))
        except ZoneInfoNotFoundError:
            zone = ZoneInfo("Asia/Jakarta")
        day = datetime.now(zone).date().isoformat()

        def enqueue(key: str, kind: str, subject: str, body: str) -> None:
            db.execute(text("""
                INSERT INTO notifikasi_email(event_key,category,recipient,subject,body)
                VALUES (:key,:kind,:recipient,:subject,:body)
                ON CONFLICT (event_key,recipient) DO NOTHING
            """), {"key": key, "kind": kind, "recipient": recipient, "subject": subject, "body": body})

        if enabled(values, "LOW_STOCK"):
            rows = db.execute(text(STOCK_CTE + "SELECT * FROM labeled WHERE status_stok<>'AMAN'")).mappings()
            for row in rows:
                enqueue(f"stock:{day}:{row['id_produk']}:{row['id_gudang']}", "LOW_STOCK",
                        "SIMPAS — stok perlu perhatian",
                        f"{row['nama_produk']} / {row['nama_gudang']}\n"
                        f"Stok: {row['stok_saat_ini']} {row['satuan']}\nBatas minimum: {row['stok_minimum']}")
        if enabled(values, "IOT_ALERT"):
            rows = db.execute(text("""
                SELECT a.id_peringatan,a.pesan,s.kode_sensor,d.nama_perangkat,g.nama_gudang
                FROM peringatan_sensor a JOIN sensor s USING(id_sensor)
                JOIN perangkat_iot d USING(id_perangkat) JOIN gudang g USING(id_gudang)
                WHERE a.status='BARU' AND a.waktu_peringatan>=now()-interval '1 day'
                  AND s.deleted_at IS NULL AND d.deleted_at IS NULL AND g.deleted_at IS NULL
                  AND a.sumber_data='IOT'
            """)).mappings()
            for row in rows:
                enqueue(f"iot:{row['id_peringatan']}", "IOT_ALERT", "SIMPAS — peringatan sensor",
                        f"{row['nama_perangkat']} / {row['nama_gudang']} / {row['kode_sensor']}\n{row['pesan']}")
        if enabled(values, "DAILY"):
            inventory = db.execute(text(STOCK_CTE + """
                SELECT count(*) FILTER(WHERE status_stok='MENIPIS') low,
                       count(*) FILTER(WHERE status_stok='HABIS') empty FROM labeled
            """)).mappings().one()
            devices = db.execute(text("""
                SELECT count(*) FILTER(WHERE status='OFFLINE') offline
                FROM perangkat_iot WHERE deleted_at IS NULL
            """)).scalar_one()
            alerts = db.execute(text("SELECT count(*) FROM peringatan_sensor WHERE status IN ('BARU','DITANGANI')")).scalar_one()
            enqueue(f"daily:{day}", "DAILY", f"SIMPAS — ringkasan {day}",
                    f"Posisi operasional saat pengiriman\nStok menipis: {inventory['low']}\n"
                    f"Stok habis: {inventory['empty']}\nPerangkat offline: {devices}\nAlert aktif: {alerts}")
        db.commit()


def deliver_notification() -> bool:
    with SessionLocal() as db:
        row = db.execute(text("""
            SELECT * FROM notifikasi_email
            WHERE status IN ('PENDING','FAILED') AND attempts<3
              AND (attempted_at IS NULL OR attempted_at<now()-interval '5 minutes')
            ORDER BY id FOR UPDATE SKIP LOCKED LIMIT 1
        """)).mappings().first()
        if row is None:
            return False
        values = preferences(db)
        if not enabled(values, row["category"]) or values.get("support_email", "").strip() != row["recipient"]:
            db.execute(text("UPDATE notifikasi_email SET status='CANCELLED' WHERE id=:id"), {"id": row["id"]})
            db.commit()
            return True
        failure = None
        if not settings.smtp_host:
            failure = "SMTP belum dikonfigurasi"
        else:
            try:
                send_email(row["recipient"], row["subject"], row["body"])
            except Exception:
                failure = "Pengiriman SMTP gagal. Periksa koneksi dan kredensial SMTP."
                logger.warning("SMTP delivery failed for notification %s", row["id"])
        db.execute(text("""
            UPDATE notifikasi_email SET status=:status, attempts=attempts+1,
                attempted_at=now(), error=:error, sent_at=CASE WHEN :sent THEN now() ELSE NULL END
            WHERE id=:id
        """), {"id": row["id"], "status": "FAILED" if failure else "SENT", "error": failure, "sent": failure is None})
        db.commit()
        return True


class NotificationWorker:
    def __init__(self):
        self.stop_event = Event()
        self.thread = None

    def start(self):
        self.stop_event.clear()
        self.thread = Thread(target=self._run, name="notification-worker", daemon=True)
        self.thread.start()

    def stop(self):
        self.stop_event.set()
        if self.thread:
            self.thread.join(timeout=12)

    def _run(self):
        while not self.stop_event.wait(60):
            try:
                collect_notifications()
                for _ in range(20):
                    if self.stop_event.is_set() or not deliver_notification():
                        break
            except Exception:
                logger.exception("Notification processing failed")


notification_worker = NotificationWorker()
