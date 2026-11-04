"""protected primary superadmin"""

from alembic import op
import sqlalchemy as sa


revision = "20261006_06"
down_revision = "20261005_05"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column("pengguna", sa.Column("is_superadmin", sa.Boolean(), nullable=False, server_default=sa.false()))
    op.create_index("uq_pengguna_primary_superadmin", "pengguna", ["is_superadmin"], unique=True, postgresql_where=sa.text("is_superadmin IS TRUE"))
    op.execute("""
        INSERT INTO role (nama_role, deskripsi)
        VALUES ('SUPERADMIN', 'Akun utama sistem dengan akses penuh dan perlindungan permanen')
        ON CONFLICT (nama_role) DO NOTHING
    """)
    op.execute("""
        INSERT INTO role_permission (id_role, id_permission)
        SELECT r.id_role, p.id_permission FROM role r CROSS JOIN permission p
        WHERE r.nama_role='SUPERADMIN'
        ON CONFLICT DO NOTHING
    """)
    op.execute("""
        UPDATE pengguna SET is_superadmin=TRUE,
          id_role=(SELECT id_role FROM role WHERE nama_role='SUPERADMIN'),
          nama=CASE WHEN email='admin@iotumkm.local' THEN 'Superadmin SIMPAS' ELSE nama END
        WHERE id_pengguna=(
          SELECT id_pengguna FROM pengguna
          WHERE deleted_at IS NULL
          ORDER BY CASE WHEN email='admin@iotumkm.local' THEN 0 ELSE 1 END, id_pengguna
          LIMIT 1
        )
    """)
    op.alter_column("pengguna", "is_superadmin", server_default=None)


def downgrade() -> None:
    op.drop_index("uq_pengguna_primary_superadmin", table_name="pengguna")
    op.drop_column("pengguna", "is_superadmin")
    op.execute("DELETE FROM role_permission WHERE id_role=(SELECT id_role FROM role WHERE nama_role='SUPERADMIN')")
    op.execute("DELETE FROM role WHERE nama_role='SUPERADMIN'")
