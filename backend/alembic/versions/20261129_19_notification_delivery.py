"""Persist notification delivery and retry history."""
from alembic import op

revision = "20261129_19"
down_revision = "20261105_18"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("""
        ALTER TABLE peringatan_sensor ADD COLUMN sumber_data VARCHAR(10);
        CREATE TABLE notifikasi_email (
            id BIGSERIAL PRIMARY KEY,
            event_key TEXT NOT NULL,
            category VARCHAR(30) NOT NULL,
            recipient VARCHAR(160) NOT NULL,
            subject TEXT NOT NULL,
            body TEXT NOT NULL,
            status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
            attempts INTEGER NOT NULL DEFAULT 0,
            error TEXT,
            created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
            attempted_at TIMESTAMPTZ,
            sent_at TIMESTAMPTZ,
            UNIQUE(event_key, recipient)
        );
        CREATE INDEX ix_notifikasi_email_pending ON notifikasi_email(status, attempted_at);
    """)


def downgrade() -> None:
    op.execute("DROP TABLE notifikasi_email")
    op.execute("ALTER TABLE peringatan_sensor DROP COLUMN sumber_data")
