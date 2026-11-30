"use client";
import { useListFilters, useLatestRequest } from "@/lib/useListFilters";
import { FilterTools } from "@/components/FilterTools";
import { FormEvent, useEffect, useMemo, useState } from "react";
import { Icon } from "@/components/Icons";
import { FilterField } from "@/components/FilterField";
import { Modal } from "@/components/Modal";
import { Pagination } from "@/components/Pagination";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";
import type { Role, User } from "@/lib/types";

type DeletedUser = {
  id_pengguna: number;
  nama: string;
  email: string;
  role: string;
  deleted_at: string;
  deleted_by: string;
};
type Counts = { active_count: number; deleted_count: number };
type Page<T> = { items: T[]; total: number; total_pages: number };
type RoleOption = Pick<Role, "id_role" | "nama_role">;
type Mode =
  | "edit"
  | "create"
  | "reset"
  | "confirm-edit"
  | "confirm-delete"
  | "confirm-restore"
  | "confirm-permanent"
  | null;
export default function Users() {
  const { t, formatDate } = useI18n();
  const [users, setUsers] = useState<User[]>([]);
  const [deleted, setDeleted] = useState<DeletedUser[]>([]);
  const [roles, setRoles] = useState<RoleOption[]>([]);
  const [deletedTotal, setDeletedTotal] = useState(0);
  const [deletedPages, setDeletedPages] = useState(0);
  const [loading, setLoading] = useState(true);
  const filters = useListFilters({ query: "", roleFilter: "", statusFilter: "", tab: "active", page: 1, pageSize: 10 });
  const [query, setQuery] = filters.field("query");
  const [roleFilter, setRoleFilter] = filters.field("roleFilter");
  const [statusFilter, setStatusFilter] = filters.field("statusFilter");
  const [selected, setSelected] = useState<User | null>(null);
  const [selectedDeleted, setSelectedDeleted] = useState<DeletedUser | null>(
    null,
  );
  const [mode, setMode] = useState<Mode>(null);
  const [error, setError] = useState("");
  const [toast, setToast] = useState("");
  const [form, setForm] = useState({
    nama: "",
    email: "",
    id_role: 1,
    status_aktif: true,
    password: "",
  });
  const [tab, setTab] = filters.field("tab");
  const [counts, setCounts] = useState<Counts>({
    active_count: 0,
    deleted_count: 0,
  });
  const [permissions, setPermissions] = useState<Set<string>>(new Set());
  const [admin, setAdmin] = useState(false);
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const canUpdate = admin || permissions.has("users.update"),
    canReset = admin || permissions.has("users.reset_password"),
    canReadDeleted = admin || permissions.has("users.deleted.read"),
    canRestore = admin || permissions.has("users.deleted.restore"),
    canPermanent = admin || permissions.has("users.deleted.delete");
  const latestRequest = useLatestRequest(JSON.stringify(filters.values));

  async function load() {
    if (!filters.ready) return;
    const request = latestRequest.start();
    setLoading(true);
    setError("");
    try {
      const [r, c] = await Promise.all([
        api<RoleOption[]>("/users/options", { signal: request.signal }),
        api<Counts>("/users/counts", { signal: request.signal }),
      ]);
      if (!request.current()) return;
      setRoles(r);
      if (!request.current()) return;
      setCounts(c);
      if (tab === "active") {
        const activeUsers = await api<User[]>("/users", { signal: request.signal });
        if (!request.current()) return;
        setUsers(activeUsers);
      }
      else {
        const params = new URLSearchParams({ page: String(page), page_size: String(pageSize), search: query });
        if (roleFilter) params.set("role_id", roleFilter);
        if (statusFilter) params.set("is_active", statusFilter);
        const result = await api<Page<DeletedUser>>(`/users/deleted?${params}`, { signal: request.signal });
        if (!request.current()) return;
        setDeleted(result.items);
        setDeletedTotal(result.total);
        setDeletedPages(result.total_pages);
      }
    } catch (e) {
      if (!request.current()) return;
      setError(e instanceof Error ? e.message : t("common.loadFailed"));
    } finally {
      if (!request.current()) return;
      setLoading(false);
    }
  }
  useEffect(() => {
    api<User>("/auth/me")
      .then((u) => {
        setAdmin(u.is_superadmin);
        setPermissions(new Set(u.role.permissions.map((p) => p.kode)));
      })
      .catch(() => null);
  }, []);
  useEffect(() => {
    const timer = setTimeout(load, tab === "deleted" ? 300 : 0);
    return () => clearTimeout(timer);
  }, [tab, query, roleFilter, statusFilter, page, pageSize, filters.ready]); // eslint-disable-line react-hooks/exhaustive-deps
  useEffect(() => {
    if (tab === "deleted" && !canReadDeleted && !loading) setTab("active");
  }, [tab, canReadDeleted, loading]);
  const filtered = useMemo(
    () =>
      users.filter((u) => {
        const matchesQuery = `${u.nama} ${u.email} ${u.role.nama_role}`
          .toLowerCase()
          .includes(query.toLowerCase());
        const matchesRole =
          !roleFilter || String(u.role.id_role) === roleFilter;
        const matchesStatus =
          !statusFilter || String(u.status_aktif) === statusFilter;
        return matchesQuery && matchesRole && matchesStatus;
      }),
    [users, query, roleFilter, statusFilter],
  );
  const filteredDeleted = useMemo(
    () =>
      deleted.filter((u) => {
        const matchesQuery = `${u.nama} ${u.email} ${u.role}`
          .toLowerCase()
          .includes(query.toLowerCase());
        const selectedRole = roles.find(
          (role) => String(role.id_role) === roleFilter,
        );
        return (
          matchesQuery &&
          (!selectedRole || selectedRole.nama_role === u.role)
        );
      }),
    [deleted, query, roleFilter, roles],
  );
  const sourceRows = tab === "active" ? filtered : filteredDeleted;
  const pages = tab === "active" ? Math.max(1, Math.ceil(sourceRows.length / pageSize)) : deletedPages;
  const visibleActive = filtered.slice((page - 1) * pageSize, page * pageSize);
  const visibleDeleted = filteredDeleted;
  function open(user: User) {
    setSelected(user);
    setMode("edit");
    setError("");
    setForm({
      nama: user.nama,
      email: user.email,
      id_role: user.role.id_role,
      status_aktif: user.status_aktif,
      password: "",
    });
  }
  function openCreate() {
    setSelected(null);
    setMode("create");
    setError("");
    setForm({
      nama: "",
      email: "",
      id_role: roles[0]?.id_role ?? 1,
      status_aktif: true,
      password: "",
    });
  }
  function notify(message: string) {
    setToast(message);
    setTimeout(() => setToast(""), 3000);
  }
  async function save(e: FormEvent) {
    e.preventDefault();
    setError("");
    if (mode === "edit") {
      setMode("confirm-edit");
      return;
    }
    try {
      await api("/users", {
        method: "POST",
        body: JSON.stringify({
          nama: form.nama,
          email: form.email,
          id_role: form.id_role,
          password: form.password,
        }),
      });
      setMode(null);
      notify(t("users.created"));
      await load();
    } catch (e) {
      setError(e instanceof Error ? e.message : t("common.saveFailed"));
    }
  }
  async function update() {
    if (!selected) return;
    setError("");
    try {
      await api(`/users/${selected.id_pengguna}`, {
        method: "PUT",
        body: JSON.stringify({
          nama: form.nama,
          email: form.email,
          id_role: form.id_role,
          status_aktif: form.status_aktif,
        }),
      });
      setMode(null);
      notify(t("users.updated"));
      await load();
    } catch (e) {
      setError(e instanceof Error ? e.message : t("common.saveFailed"));
    }
  }
  async function remove() {
    if (!selected) return;
    setError("");
    try {
      await api(`/users/${selected.id_pengguna}`, { method: "DELETE" });
      setMode(null);
      notify(t("users.deleted"));
      await load();
    } catch (e) {
      setError(e instanceof Error ? e.message : t("common.deleteFailed"));
    }
  }
  async function reset(e: FormEvent) {
    e.preventDefault();
    if (!selected) return;
    setError("");
    try {
      await api(`/users/${selected.id_pengguna}/reset-password`, {
        method: "POST",
        body: JSON.stringify({ new_password: form.password }),
      });
      setMode("edit");
      notify(t("users.passwordReset"));
    } catch (e) {
      setError(e instanceof Error ? e.message : t("common.actionFailed"));
    }
  }
  async function deletedAction(kind: "restore" | "permanent") {
    if (!selectedDeleted) return;
    setError("");
    try {
      await api(`/users/${selectedDeleted.id_pengguna}/${kind}`, {
        method: kind === "restore" ? "POST" : "DELETE",
      });
      setMode(null);
      notify(
        kind === "restore"
          ? t("users.restored")
          : t("users.permanentDeleted"),
      );
      await load();
    } catch (e) {
      setError(e instanceof Error ? e.message : t("common.actionFailed"));
    }
  }
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("users.title")}</h2>
          <p>{t("users.description", { count: counts.active_count })}</p>
        </div>
        {canUpdate && tab === "active" ? (
          <button
            className="button button-primary button-sm"
            onClick={openCreate}
          >
            <Icon name="users" /> {t("users.add")}
          </button>
        ) : null}
      </div>
      <section className="panel">
        <div className="resource-toolbar users-toolbar">
          <div className="resource-tabs">
            <button
              className={tab === "active" ? "active" : ""}
              onClick={() => setTab("active")}
            >
              {t("tabs.active")} <span>{counts.active_count}</span>
            </button>
            {canReadDeleted ? (
              <button
                className={tab === "deleted" ? "active" : ""}
                onClick={() => setTab("deleted")}
              >
                {t("tabs.deleted")} <span>{counts.deleted_count}</span>
              </button>
            ) : null}
          </div>
          <div className="user-filters">
            <FilterField label={t("common.search")} className="filter-search">
              <div className="search-box">
                <Icon name="search" />
                <input
                  className="input"
                  placeholder={t("users.search")}
                  value={query}
                  onChange={(e) => setQuery(e.target.value)}
                />
              </div>
            </FilterField>
            <FilterField label={t("users.role")}>
              <select
                className="input"
                value={roleFilter}
                onChange={(event) => setRoleFilter(event.target.value)}
              >
                <option value="">{t("common.all")}</option>
                {roles.map((role) => (
                  <option key={role.id_role} value={role.id_role}>
                    {role.nama_role.replaceAll("_", " ")}
                  </option>
                ))}
              </select>
            </FilterField>
            <FilterField label={t("common.status")}>
              <select
                className="input"
                value={statusFilter}
                disabled={tab === "deleted"}
                onChange={(event) => setStatusFilter(event.target.value)}
              >
                <option value="">{t("common.allStatuses")}</option>
                <option value="true">{t("common.active")}</option>
                <option value="false">{t("common.inactive")}</option>
              </select>
            </FilterField>
          </div>
        </div>
        <FilterTools filters={filters} displayValues={{ roleFilter: roles.find((item) => String(item.id_role) === roleFilter)?.nama_role }} />
        {error && !mode ? (
          <div className="error-box table-error">{error}</div>
        ) : null}
        <div className="table-wrap">
          {loading ? (
            <div className="loading-state">{t("common.loading")}</div>
          ) : tab === "active" ? (
            <table className="data-table">
              <thead>
                <tr>
                  <th>{t("nav.users")}</th>
                  <th>{t("users.role")}</th>
                  <th>{t("common.status")}</th>
                  <th>{t("users.lastLogin")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {visibleActive.map((user) => (
                  <tr key={user.id_pengguna}>
                    <td>
                      <div className="log-user">
                        <strong>{user.nama}</strong>
                        <small>{user.email}</small>
                      </div>
                    </td>
                    <td>
                      <span
                        className={`badge ${user.is_superadmin ? "superadmin" : "blue"}`}
                      >
                        {user.role.nama_role.replaceAll("_", " ")}
                      </span>
                    </td>
                    <td>
                      <span
                        className={`badge ${user.status_aktif ? "" : "inactive"}`}
                      >
                        {user.status_aktif ? t("common.active") : t("common.inactive")}
                      </span>
                    </td>
                    <td className="mono">
                      {user.terakhir_login
                        ? formatDate(user.terakhir_login, {
                            dateStyle: "medium",
                            timeStyle: "short",
                          })
                        : t("users.never")}
                    </td>
                    <td>
                      <button
                        className="icon-button"
                        title={t("common.detail")}
                        onClick={() => open(user)}
                      >
                        <Icon name="eye" />
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          ) : (
            <table className="data-table">
              <thead>
                <tr>
                  <th>{t("nav.users")}</th>
                  <th>{t("users.role")}</th>
                  <th>{t("common.deletedAt")}</th>
                  <th>{t("common.deletedBy")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {visibleDeleted.map((user) => (
                  <tr key={user.id_pengguna}>
                    <td>
                      <div className="log-user">
                        <strong>{user.nama}</strong>
                        <small>{user.email}</small>
                      </div>
                    </td>
                    <td>{user.role}</td>
                    <td>
                      {formatDate(user.deleted_at, {
                        dateStyle: "medium",
                        timeStyle: "short",
                      })}
                    </td>
                    <td>{user.deleted_by}</td>
                    <td>
                      <div className="actions">
                        {canRestore ? (
                          <button
                            className="icon-button"
                            title={t("common.restore")}
                            onClick={() => {
                              setSelectedDeleted(user);
                              setMode("confirm-restore");
                            }}
                          >
                            <Icon name="history" />
                          </button>
                        ) : null}
                        {canPermanent ? (
                          <button
                            className="icon-button danger-icon"
                            title={t("common.deletePermanently")}
                            onClick={() => {
                              setSelectedDeleted(user);
                              setMode("confirm-permanent");
                            }}
                          >
                            <Icon name="trash" />
                          </button>
                        ) : null}
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
        <Pagination
          total={tab === "active" ? sourceRows.length : deletedTotal}
          page={page}
          pages={pages}
          pageSize={pageSize}
          onPage={setPage}
          onPageSize={setPageSize}
        />
      </section>
      {mode === "edit" || mode === "create" ? (
        <Modal
          title={
            mode === "create"
              ? t("users.add")
              : `${t("common.detail")} ${t("nav.users")}`
          }
          subtitle={t("users.formSubtitle")}
          onClose={() => setMode(null)}
          actions={
            <>
              <div className="modal-actions-secondary">{mode === "edit" && canUpdate && !selected?.is_superadmin ? (
                <button
                  className="button button-danger"
                  onClick={() => setMode("confirm-delete")}
                >
                  <Icon name="trash" /> {t("common.delete")}
                </button>
              ) : null}
              {mode === "edit" && canReset ? (
                <button
                  className="button button-ghost"
                  onClick={() => {
                    setForm({ ...form, password: "" });
                    setMode("reset");
                  }}
                >
                  <Icon name="key" /> {t("users.reset")}
                </button>
              ) : null}</div>
              <div className="modal-actions-primary">
              <button
                className="button button-ghost"
                onClick={() => setMode(null)}
              >
                {t("common.cancel")}
              </button>
              {canUpdate ? (
                <button className="button button-primary" form="user-form">
                  {t("common.saveChanges")}
                </button>
              ) : null}</div>
            </>
          }
        >
          <form id="user-form" onSubmit={save}>
            {error ? <div className="error-box">{error}</div> : null}
            <div className="form-grid">
              <div className="field">
                <label>{t("users.name")}</label>
                <input
                  className="input"
                  disabled={!canUpdate}
                  required
                  minLength={2}
                  value={form.nama}
                  onChange={(e) => setForm({ ...form, nama: e.target.value })}
                />
              </div>
              <div className="field">
                <label>{t("common.email")}</label>
                <input
                  className="input"
                  disabled={!canUpdate}
                  type="email"
                  required
                  value={form.email}
                  onChange={(e) => setForm({ ...form, email: e.target.value })}
                />
              </div>
              <div className="field">
                <label>{t("users.role")}</label>
                <select
                  className="input"
                  disabled={!canUpdate || selected?.is_superadmin}
                  value={form.id_role}
                  onChange={(e) =>
                    setForm({ ...form, id_role: Number(e.target.value) })
                  }
                >
                  {roles
                    .filter(
                      (role) =>
                        role.nama_role !== "SUPERADMIN" ||
                        selected?.is_superadmin,
                    )
                    .map((role) => (
                      <option key={role.id_role} value={role.id_role}>
                        {role.nama_role.replaceAll("_", " ")}
                      </option>
                    ))}
                </select>
              </div>
              {mode === "create" ? (
                <div className="field">
                  <label>{t("users.password")}</label>
                  <input
                    className="input"
                    type="password"
                    minLength={8}
                    required
                    value={form.password}
                    onChange={(e) =>
                      setForm({ ...form, password: e.target.value })
                    }
                  />
                </div>
              ) : (
                <div className="field">
                  <label>{t("users.accountStatus")}</label>
                  <select
                    className="input"
                    disabled={!canUpdate || selected?.is_superadmin}
                    value={form.status_aktif ? "true" : "false"}
                    onChange={(e) =>
                      setForm({
                        ...form,
                        status_aktif: e.target.value === "true",
                      })
                    }
                  >
                    <option value="true">{t("common.active")}</option>
                    <option value="false">{t("common.inactive")}</option>
                  </select>
                </div>
              )}
            </div>
          </form>
        </Modal>
      ) : null}
      {mode === "reset" && selected ? (
        <Modal
          title={t("users.reset")}
          subtitle={`Tetapkan password baru untuk ${selected.nama}.`}
          onClose={() => setMode("edit")}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode("edit")}
              >
                {t("common.cancel")}
              </button>
              <button className="button button-danger" form="reset-form">
                {t("users.reset")}
              </button>
            </>
          }
        >
          <form id="reset-form" onSubmit={reset}>
            {error ? <div className="error-box">{error}</div> : null}
            <div className="field">
              <label>{t("users.newPassword")}</label>
              <input
                className="input"
                type="password"
                minLength={8}
                required
                value={form.password}
                onChange={(e) => setForm({ ...form, password: e.target.value })}
              />
            </div>
          </form>
        </Modal>
      ) : null}
      {mode === "confirm-edit" && selected ? (
        <Confirm
          title={t("confirm.editTitle")}
          body={t("confirm.editBody")}
          name={selected.nama}
          cancel={() => setMode("edit")}
          action={update}
        />
      ) : null}
      {mode === "confirm-delete" && selected ? (
        <Confirm
          title={t("confirm.deleteTitle")}
          body={t("confirm.deleteBody")}
          name={selected.nama}
          cancel={() => setMode("edit")}
          action={remove}
          danger
        />
      ) : null}
      {mode === "confirm-restore" && selectedDeleted ? (
        <Confirm
          title={t("confirm.restoreTitle")}
          body={t("confirm.restoreBody")}
          name={selectedDeleted.nama}
          cancel={() => setMode(null)}
          action={() => deletedAction("restore")}
        />
      ) : null}
      {mode === "confirm-permanent" && selectedDeleted ? (
        <Confirm
          title={t("confirm.permanentTitle")}
          body={t("confirm.permanentBody")}
          name={selectedDeleted.nama}
          cancel={() => setMode(null)}
          action={() => deletedAction("permanent")}
          danger
        />
      ) : null}
      {toast ? <div className="toast">{toast}</div> : null}
    </>
  );
}

function Confirm({
  title,
  body,
  name,
  cancel,
  action,
  danger,
}: {
  title: string;
  body: string;
  name: string;
  cancel: () => void;
  action: () => void;
  danger?: boolean;
}) {
  const { t } = useI18n();
  return (
    <Modal
      title={title}
      subtitle={body}
      onClose={cancel}
      actions={
        <>
          <button className="button button-ghost" onClick={cancel}>
            {t("common.cancel")}
          </button>
          <button
            className={`button ${danger ? "button-danger" : "button-primary"}`}
            onClick={action}
          >
            {t("common.confirm")}
          </button>
        </>
      }
    >
      <p className="confirm-copy">
        <strong>{name}</strong>
      </p>
    </Modal>
  );
}
