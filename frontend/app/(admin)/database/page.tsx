"use client";

import { useEffect, useState } from "react";
import { FilePicker } from "@/components/FilePicker";
import { Icon } from "@/components/Icons";
import { Modal } from "@/components/Modal";
import { Pagination } from "@/components/Pagination";
import { useI18n } from "@/i18n/I18nProvider";
import { API_URL, api } from "@/lib/api";
import type { User } from "@/lib/types";

type Backup = { name: string; size: number; created_at: string };
type Mode = "restore" | "reset" | null;

export default function DatabasePage() {
  const { locale, formatDate, formatNumber } = useI18n();
  const [tables, setTables] = useState<string[]>([]);
  const [selected, setSelected] = useState<string[]>([]);
  const [backups, setBackups] = useState<Backup[]>([]);
  const [format, setFormat] = useState<"postgresql" | "mysql">("postgresql");
  const [file, setFile] = useState<File | null>(null);
  const [confirmation, setConfirmation] = useState("");
  const [mode, setMode] = useState<Mode>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [toast, setToast] = useState("");
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(10);
  const [currentUser, setCurrentUser] = useState<User | null>(null);
  const id = locale === "id";
  const pages = Math.max(1, Math.ceil(backups.length / pageSize));
  const visibleBackups = backups.slice((page - 1) * pageSize, page * pageSize);
  async function load() {
    const [tableData, backupData, userData] = await Promise.all([
      api<{ tables: string[] }>("/database-admin/tables"),
      api<Backup[]>("/database-admin/backups"),
      api<User>("/auth/me"),
    ]);
    setTables(tableData.tables);
    setSelected((current) => (current.length ? current : tableData.tables));
    setBackups(backupData);
    setCurrentUser(userData);
  }
  useEffect(() => {
    load().catch((reason) =>
      setError(
        reason instanceof Error ? reason.message : "Database data failed",
      ),
    );
  }, []);
  function notify(message: string) {
    setToast(message);
    window.setTimeout(() => setToast(""), 3500);
  }
  function toggle(table: string) {
    setSelected((value) =>
      value.includes(table)
        ? value.filter((item) => item !== table)
        : [...value, table],
    );
  }
  async function backup() {
    setBusy(true);
    setError("");
    try {
      const result = await api<{ name: string }>("/database-admin/backup", {
        method: "POST",
        body: JSON.stringify({ format, tables: selected }),
      });
      notify(
        id
          ? `Backup ${result.name} berhasil dibuat`
          : `Backup ${result.name} was created`,
      );
      await load();
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : "Backup failed");
    } finally {
      setBusy(false);
    }
  }
  async function restore() {
    if (!file) return;
    setBusy(true);
    setError("");
    const body = new FormData();
    body.set("confirmation", confirmation);
    body.set("file", file);
    try {
      const result = await api<{ message: string }>("/database-admin/restore", {
        method: "POST",
        body,
      });
      setMode(null);
      setConfirmation("");
      setFile(null);
      notify(result.message);
      await load();
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : "Restore failed");
    } finally {
      setBusy(false);
    }
  }
  async function reset() {
    setBusy(true);
    setError("");
    try {
      const result = await api<{ message: string }>("/database-admin/reset", {
        method: "POST",
        body: JSON.stringify({ confirmation }),
      });
      setMode(null);
      setConfirmation("");
      notify(result.message);
      await load();
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : "Reset failed");
    } finally {
      setBusy(false);
    }
  }
  return (
    <>
      <div className="page-head">
        <div>
          <h2>
            {id ? "Backup & restore database" : "Database backup & restore"}
          </h2>
          <p>
            {id
              ? "Cadangkan satu tabel atau seluruh database, lalu pulihkan dengan pengaman otomatis."
              : "Back up one table or the full database, then restore it with an automatic safety backup."}
          </p>
        </div>
      </div>
      {error && !mode ? <div className="error-box">{error}</div> : null}
      <section className="database-grid">
        <article className="panel database-card">
          <div className="database-card-icon">
            <Icon name="database" />
          </div>
          <h3>{id ? "Buat backup" : "Create backup"}</h3>
          <p>
            {id
              ? "Pilih format dan tabel yang ingin dicadangkan."
              : "Choose the format and tables to back up."}
          </p>
          <div className="field">
            <label>{id ? "Format" : "Format"}</label>
            <div className="segmented">
              <button
                className={format === "postgresql" ? "active" : ""}
                onClick={() => setFormat("postgresql")}
              >
                PostgreSQL
              </button>
              <button
                className={format === "mysql" ? "active" : ""}
                onClick={() => setFormat("mysql")}
              >
                MySQL SQL
              </button>
            </div>
          </div>
          <div className="table-picker-head">
            <strong>{id ? "Tabel" : "Tables"}</strong>
            <button
              className="table-picker-action"
              type="button"
              onClick={() =>
                setSelected(selected.length === tables.length ? [] : tables)
              }
            >
              {selected.length === tables.length
                ? id
                  ? "Kosongkan"
                  : "Clear"
                : id
                  ? "Pilih semua"
                  : "Select all"}
            </button>
          </div>
          <div className="table-picker">
            {tables.map((table) => (
              <label className="check-row" key={table}>
                <input
                  type="checkbox"
                  checked={selected.includes(table)}
                  onChange={() => toggle(table)}
                />
                <span>{table}</span>
              </label>
            ))}
          </div>
          <button
            className="button button-primary"
            disabled={busy || !selected.length}
            onClick={backup}
          >
            <Icon name="download" />{" "}
            {busy
              ? id
                ? "Memproses…"
                : "Processing…"
              : id
                ? "Buat backup"
                : "Create backup"}
          </button>
        </article>
        <article className="panel database-card">
          <div className="database-card-icon amber">
            <Icon name="history" />
          </div>
          <h3>{id ? "Pulihkan atau kosongkan" : "Restore or clear"}</h3>
          <p>
            {id
              ? "Sistem selalu membuat backup pengaman sebelum tindakan berisiko."
              : "The system always creates a safety backup before a risky action."}
          </p>
          <button
            className="button button-ghost"
            onClick={() => {
              setError("");
              setMode("restore");
            }}
          >
            <Icon name="upload" />{" "}
            {id ? "Restore PostgreSQL" : "Restore PostgreSQL"}
          </button>
          <button
            className="button button-danger"
            disabled={!currentUser?.is_superadmin}
            onClick={() => {
              setError("");
              setMode("reset");
            }}
          >
            <Icon name="trash" />{" "}
            {id
              ? "Hapus seluruh data operasional"
              : "Delete all operational data"}
          </button>
          <div className="safety-note">
            <Icon name="shield" />
            <span>
              {id
                ? "Superadmin utama, role, pengaturan, log audit, serta menu Backup & Restore tetap dipertahankan."
                : "The primary superadmin, roles, settings, audit logs, and Backup & Restore menu are preserved."}
            </span>
          </div>
          {!currentUser?.is_superadmin ? (
            <div className="permission-note">
              <Icon name="shield" />
              <span>
                {id
                  ? "Hanya superadmin utama yang dapat menghapus seluruh data operasional."
                  : "Only the primary superadmin can delete all operational data."}
              </span>
            </div>
          ) : null}
        </article>
      </section>
      <section className="panel backup-history">
        <header className="panel-head">
          <div>
            <h3>{id ? "Riwayat backup" : "Backup history"}</h3>
            <p>
              {id
                ? "File tersimpan di server dan dapat diunduh."
                : "Files are stored on the server and can be downloaded."}
            </p>
          </div>
        </header>
        <div className="table-wrap">
          <table className="data-table">
            <thead>
              <tr>
                <th>{id ? "Nama file" : "File name"}</th>
                <th>{id ? "Dibuat" : "Created"}</th>
                <th>{id ? "Ukuran" : "Size"}</th>
                <th>{id ? "Aksi" : "Action"}</th>
              </tr>
            </thead>
            <tbody>
              {visibleBackups.map((item) => (
                <tr key={item.name}>
                  <td className="mono">{item.name}</td>
                  <td>
                    {formatDate(item.created_at, {
                      dateStyle: "medium",
                      timeStyle: "short",
                    })}
                  </td>
                  <td>{formatNumber(Math.ceil(item.size / 1024))} KB</td>
                  <td>
                    <a
                      className="button button-ghost button-sm"
                      href={`${API_URL}/database-admin/backups/${encodeURIComponent(item.name)}`}
                    >
                      <Icon name="download" /> {id ? "Unduh" : "Download"}
                    </a>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        <Pagination
          page={page}
          pages={pages}
          pageSize={pageSize}
          onPage={setPage}
          onPageSize={(size) => {
            setPageSize(size);
            setPage(1);
          }}
        />
      </section>
      {mode === "restore" ? (
        <Modal
          title={id ? "Restore database?" : "Restore database?"}
          subtitle={
            id
              ? "Backup otomatis dibuat sebelum file dijalankan."
              : "An automatic backup is created before the file is applied."
          }
          onClose={() => setMode(null)}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode(null)}
              >
                {id ? "Batal" : "Cancel"}
              </button>
              <button
                className="button button-primary"
                disabled={busy || !file || confirmation !== "RESTORE DATABASE"}
                onClick={restore}
              >
                {id ? "Restore" : "Restore"}
              </button>
            </>
          }
        >
          <div className="field">
            <label>{id ? "File PostgreSQL" : "PostgreSQL file"}</label>
            <FilePicker
              accept=".sql"
              buttonLabel={id ? "Pilih file SQL" : "Choose SQL file"}
              emptyLabel={id ? "Belum ada file" : "No file selected"}
              onChange={(selectedFile) => setFile(selectedFile ?? null)}
            />
          </div>
          <div className="field">
            <label>
              {id ? "Ketik RESTORE DATABASE" : "Type RESTORE DATABASE"}
            </label>
            <input
              className="input"
              value={confirmation}
              onChange={(event) => setConfirmation(event.target.value)}
            />
          </div>
          {error ? <div className="error-box">{error}</div> : null}
        </Modal>
      ) : null}
      {mode === "reset" ? (
        <Modal
          title={
            id
              ? "Hapus seluruh data operasional?"
              : "Delete all operational data?"
          }
          subtitle={
            id
              ? "Transaksi, stok, master data, dan data IoT akan dikosongkan setelah backup pengaman dibuat."
              : "Transactions, stock, master data, and IoT data will be cleared after creating a safety backup."
          }
          onClose={() => setMode(null)}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode(null)}
              >
                {id ? "Batal" : "Cancel"}
              </button>
              <button
                className="button button-danger"
                disabled={busy || confirmation !== "HAPUS SELURUH DATABASE"}
                onClick={reset}
              >
                {id ? "Hapus data" : "Delete data"}
              </button>
            </>
          }
        >
          <div className="field">
            <label>
              {id
                ? "Ketik HAPUS SELURUH DATABASE"
                : "Type HAPUS SELURUH DATABASE"}
            </label>
            <input
              className="input"
              value={confirmation}
              onChange={(event) => setConfirmation(event.target.value)}
            />
          </div>
          {error ? <div className="error-box">{error}</div> : null}
        </Modal>
      ) : null}
      {toast ? <div className="toast">{toast}</div> : null}
    </>
  );
}
