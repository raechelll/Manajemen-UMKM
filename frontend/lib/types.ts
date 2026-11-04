export type Permission = { kode: string; nama: string; grup: string };
export type Role = { id_role: number; nama_role: string; deskripsi: string | null; permissions: Permission[] };
export type User = { id_pengguna: number; nama: string; email: string; telepon: string | null; status_aktif: boolean; is_superadmin: boolean; terakhir_login: string | null; dibuat_pada: string; role: Role };
export type Activity = { id_log: number; actor: string; role: string; aksi: string; entitas: string; detail: string; alamat_ip: string | null; latitude: number | null; longitude: number | null; dibuat_pada: string };
