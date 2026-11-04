"""software-ready IoT devices, sensors, thresholds, and alerts"""

from alembic import op
import sqlalchemy as sa


revision = "20261009_08"
down_revision = "20261009_07"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.drop_constraint("chk_perangkat_status", "perangkat_iot", type_="check")
    op.execute("UPDATE perangkat_iot SET status='ONLINE' WHERE status='AKTIF'")
    op.create_check_constraint(
        "chk_perangkat_status",
        "perangkat_iot",
        "status IN ('ONLINE','OFFLINE','GANGGUAN','NONAKTIF')",
    )
    op.execute(
        """
        INSERT INTO jenis_sensor (nama_jenis,satuan_ukur)
        VALUES ('Suhu','°C'),('Kelembapan','%'),('Berat','kg')
        ON CONFLICT (nama_jenis) DO UPDATE
        SET satuan_ukur=EXCLUDED.satuan_ukur
        """
    )
    op.create_table(
        "peringatan_sensor",
        sa.Column("id_peringatan", sa.BigInteger(), primary_key=True),
        sa.Column(
            "id_sensor",
            sa.Integer(),
            sa.ForeignKey("sensor.id_sensor"),
            nullable=False,
        ),
        sa.Column(
            "waktu_peringatan",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
        sa.Column("nilai", sa.Numeric(15, 4), nullable=False),
        sa.Column("nilai_minimum", sa.Numeric(15, 4)),
        sa.Column("nilai_maksimum", sa.Numeric(15, 4)),
        sa.Column("jenis_peringatan", sa.String(40), nullable=False),
        sa.Column("pesan", sa.Text(), nullable=False),
        sa.Column(
            "status",
            sa.String(20),
            nullable=False,
            server_default="BARU",
        ),
        sa.Column(
            "ditangani_oleh",
            sa.Integer(),
            sa.ForeignKey("pengguna.id_pengguna", ondelete="SET NULL"),
        ),
        sa.Column("ditangani_pada", sa.DateTime(timezone=True)),
        sa.Column("catatan", sa.Text()),
        sa.CheckConstraint(
            "status IN ('BARU','DITANGANI','SELESAI')",
            name="chk_peringatan_status",
        ),
        sa.CheckConstraint(
            "jenis_peringatan IN ('DI_BAWAH_MINIMUM','DI_ATAS_MAKSIMUM')",
            name="chk_peringatan_jenis",
        ),
    )
    op.create_index(
        "ix_peringatan_sensor_waktu", "peringatan_sensor", ["waktu_peringatan"]
    )
    op.create_index(
        "ix_peringatan_sensor_status", "peringatan_sensor", ["status"]
    )


def downgrade() -> None:
    op.drop_table("peringatan_sensor")
    op.drop_constraint("chk_perangkat_status", "perangkat_iot", type_="check")
    op.execute("UPDATE perangkat_iot SET status='AKTIF' WHERE status='ONLINE'")
    op.execute("UPDATE perangkat_iot SET status='NONAKTIF' WHERE status='OFFLINE'")
    op.create_check_constraint(
        "chk_perangkat_status",
        "perangkat_iot",
        "status IN ('AKTIF','NONAKTIF','GANGGUAN')",
    )
