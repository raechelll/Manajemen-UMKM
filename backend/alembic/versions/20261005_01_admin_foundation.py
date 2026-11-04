"""admin foundation: auth, roles, settings, activity log"""
from alembic import op
import sqlalchemy as sa

revision = "20261005_01"
down_revision = "20261005_00"
branch_labels = None
depends_on = None


def upgrade() -> None:
    inspector = sa.inspect(op.get_bind())
    tables = set(inspector.get_table_names())
    if "role" not in tables:
        op.create_table(
            "role",
            sa.Column("id_role", sa.Integer(), primary_key=True),
            sa.Column("nama_role", sa.String(50), nullable=False, unique=True),
            sa.Column("deskripsi", sa.String(255)),
        )
    elif "deskripsi" not in {column["name"] for column in inspector.get_columns("role")}:
        op.add_column("role", sa.Column("deskripsi", sa.String(255)))

    if "pengguna" not in tables:
        op.create_table(
            "pengguna",
            sa.Column("id_pengguna", sa.Integer(), primary_key=True),
            sa.Column("id_role", sa.Integer(), sa.ForeignKey("role.id_role"), nullable=False),
            sa.Column("nama", sa.String(120), nullable=False),
            sa.Column("email", sa.String(160), nullable=False, unique=True),
            sa.Column("password_hash", sa.String(255), nullable=False),
            sa.Column("is_aktif", sa.Boolean(), nullable=False, server_default=sa.true()),
            sa.Column("terakhir_login", sa.DateTime(timezone=True)),
            sa.Column("dibuat_pada", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
            sa.Column("diperbarui_pada", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        )
    else:
        user_columns = {column["name"] for column in inspector.get_columns("pengguna")}
        if "terakhir_login" not in user_columns:
            op.add_column("pengguna", sa.Column("terakhir_login", sa.DateTime(timezone=True)))
        if "dibuat_pada" not in user_columns:
            op.add_column("pengguna", sa.Column("dibuat_pada", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()))
        if "diperbarui_pada" not in user_columns:
            op.add_column("pengguna", sa.Column("diperbarui_pada", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()))

    op.create_table(
        "permission",
        sa.Column("id_permission", sa.Integer(), primary_key=True),
        sa.Column("kode", sa.String(80), nullable=False, unique=True),
        sa.Column("nama", sa.String(100), nullable=False),
        sa.Column("grup", sa.String(50), nullable=False),
    )
    op.create_table(
        "role_permission",
        sa.Column("id_role", sa.Integer(), sa.ForeignKey("role.id_role", ondelete="CASCADE"), primary_key=True),
        sa.Column("id_permission", sa.Integer(), sa.ForeignKey("permission.id_permission", ondelete="CASCADE"), primary_key=True),
    )
    op.create_table(
        "pengaturan_sistem",
        sa.Column("kunci", sa.String(80), primary_key=True),
        sa.Column("nilai", sa.Text(), nullable=False),
        sa.Column("diperbarui_pada", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
    )
    op.create_table(
        "log_aktivitas",
        sa.Column("id_log", sa.Integer(), primary_key=True),
        sa.Column("id_pengguna", sa.Integer(), sa.ForeignKey("pengguna.id_pengguna", ondelete="SET NULL")),
        sa.Column("aksi", sa.String(80), nullable=False),
        sa.Column("entitas", sa.String(80), nullable=False),
        sa.Column("detail", sa.Text(), nullable=False),
        sa.Column("alamat_ip", sa.String(64)),
        sa.Column("dibuat_pada", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
    )
    op.create_index("ix_log_aktivitas_dibuat_pada", "log_aktivitas", ["dibuat_pada"])


def downgrade() -> None:
    op.drop_table("log_aktivitas")
    op.drop_table("pengaturan_sistem")
    op.drop_table("role_permission")
    op.drop_table("permission")
    op.drop_column("pengguna", "diperbarui_pada")
    op.drop_column("pengguna", "dibuat_pada")
    op.drop_column("pengguna", "terakhir_login")
    op.drop_column("role", "deskripsi")
