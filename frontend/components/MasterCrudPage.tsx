"use client";

import { FormEvent, ReactNode, useEffect, useMemo, useState } from "react";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";
import type { User } from "@/lib/types";
import { Icon } from "./Icons";
import { Modal } from "./Modal";
import { FilterField } from "./FilterField";

type Row = Record<string, unknown>;
type Field = {
  key: string;
  label: string;
  type?: "text" | "email" | "textarea";
  required?: boolean;
  placeholder?: string;
};
type Column = { key: string; label: string; render?: (row: Row) => ReactNode };
type PageResult = { items: Row[]; total: number; total_pages: number };
type Counts = { active_count: number; deleted_count: number };
type Mode =
  | "create"
  | "edit"
  | "confirmEdit"
  | "confirmDelete"
  | "confirmRestore"
  | "confirmPermanent"
  | null;
type Props = {
  title: string;
  description: string;
  singular: string;
  endpoint: string;
  resource: string;
  idKey: string;
  nameKey: string;
  fields: Field[];
  columns: Column[];
  paginated?: boolean;
  allowDelete?: boolean;
};

export function MasterCrudPage({
  title,
  description,
  singular,
  endpoint,
  resource,
  idKey,
  nameKey,
  fields,
  columns,
  paginated = false,
  allowDelete = true,
}: Props) {
  const { t, formatDate } = useI18n();
  const [rows, setRows] = useState<Row[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [query, setQuery] = useState("");
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(10);
  const [total, setTotal] = useState(0);
  const [pages, setPages] = useState(0);
  const [counts, setCounts] = useState<Counts>({
    active_count: 0,
    deleted_count: 0,
  });
  const [tab, setTab] = useState<"active" | "deleted">("active");
  const [selected, setSelected] = useState<Row | null>(null);
  const [mode, setMode] = useState<Mode>(null);
  const [form, setForm] = useState<Record<string, string>>({});
  const [toast, setToast] = useState("");
  const [permissions, setPermissions] = useState<Set<string>>(new Set());
  const [isAdmin, setIsAdmin] = useState(false);

  const canWrite = isAdmin || permissions.has("master.update");
  const canReadDeleted = isAdmin || permissions.has(`${resource}.deleted.read`);
  const canRestore = isAdmin || permissions.has(`${resource}.deleted.restore`);
  const canPermanentDelete =
    isAdmin || permissions.has(`${resource}.deleted.delete`);

  async function load() {
    setLoading(true);
    setError("");
    try {
      const suffix =
        tab === "deleted" || paginated
          ? `?page=${page}&page_size=${pageSize}&search=${encodeURIComponent(query)}`
          : "";
      const path =
        tab === "deleted"
          ? `${endpoint}/deleted${suffix}`
          : `${endpoint}${suffix}`;
      const result = await api<Row[] | PageResult>(path);
      if (Array.isArray(result)) {
        setRows(result);
        setTotal(result.length);
        setPages(result.length ? 1 : 0);
      } else {
        setRows(result.items);
        setTotal(result.total);
        setPages(result.total_pages);
      }
      setCounts(await api<Counts>(`${endpoint}/counts`));
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : t("common.loadFailed"));
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    api<User>("/auth/me")
      .then((user) => {
        setIsAdmin(["ADMIN", "SUPERADMIN"].includes(user.role.nama_role));
        setPermissions(new Set(user.role.permissions.map((item) => item.kode)));
      })
      .catch(() => null);
  }, []);
  useEffect(() => {
    const timer = window.setTimeout(
      load,
      paginated || tab === "deleted" ? 300 : 0,
    );
    return () => window.clearTimeout(timer);
  }, [page, pageSize, query, paginated, endpoint, tab]); // eslint-disable-line react-hooks/exhaustive-deps
  useEffect(() => {
    setPage(1);
  }, [query, tab, pageSize]);
  useEffect(() => {
    if (tab === "deleted" && !canReadDeleted) setTab("active");
  }, [tab, canReadDeleted]);

  const filteredRows = useMemo(
    () =>
      paginated || tab === "deleted"
        ? rows
        : rows.filter((row) =>
            columns.some((column) =>
              String(row[column.key] ?? "")
                .toLowerCase()
                .includes(query.toLowerCase()),
            ),
          ),
    [rows, query, columns, paginated, tab],
  );
  const visibleRows =
    paginated || tab === "deleted"
      ? filteredRows
      : filteredRows.slice((page - 1) * pageSize, page * pageSize);
  const pageCount =
    paginated || tab === "deleted"
      ? pages
      : Math.ceil(filteredRows.length / pageSize);
  function notify(message: string) {
    setToast(message);
    window.setTimeout(() => setToast(""), 3000);
  }
  function fillForm(row?: Row | null) {
    setForm(
      Object.fromEntries(
        fields.map((field) => [field.key, String(row?.[field.key] ?? "")]),
      ),
    );
  }
  function openCreate() {
    setSelected(null);
    setError("");
    fillForm();
    setMode("create");
  }
  function openForm(row: Row) {
    setSelected(row);
    setError("");
    fillForm(row);
    setMode("edit");
  }
  function openDeleted(row: Row, next: "confirmRestore" | "confirmPermanent") {
    setSelected(row);
    setError("");
    setMode(next);
  }

  async function submitCreate(event: FormEvent) {
    event.preventDefault();
    setError("");
    try {
      await api(endpoint, { method: "POST", body: JSON.stringify(form) });
      setMode(null);
      notify(t("master.created", { name: singular }));
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.saveFailed"),
      );
    }
  }
  function requestEdit(event: FormEvent) {
    event.preventDefault();
    setError("");
    setMode("confirmEdit");
  }
  async function confirmEdit() {
    if (!selected) return;
    setError("");
    try {
      await api(`${endpoint}/${selected[idKey]}`, {
        method: "PUT",
        body: JSON.stringify(form),
      });
      setMode(null);
      notify(t("master.updated", { name: singular }));
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.saveFailed"),
      );
    }
  }
  async function softDelete() {
    if (!selected) return;
    setError("");
    try {
      await api(`${endpoint}/${selected[idKey]}`, { method: "DELETE" });
      setMode(null);
      notify(t("master.deleted", { name: singular }));
      await load();
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : t("common.deleteFailed"));
    }
  }
  async function restore() {
    if (!selected) return;
    setError("");
    try {
      await api(`${endpoint}/${selected[idKey]}/restore`, { method: "POST" });
      setMode(null);
      notify(t("master.restored", { name: singular }));
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.restoreFailed"),
      );
    }
  }
  async function permanentDelete() {
    if (!selected) return;
    setError("");
    try {
      await api(`${endpoint}/${selected[idKey]}/permanent`, {
        method: "DELETE",
      });
      setMode(null);
      notify(t("master.permanentDeleted", { name: singular }));
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error
          ? reason.message
          : t("common.permanentDeleteFailed"),
      );
    }
  }

  const formModal = mode === "create" || mode === "edit";
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{title}</h2>
          <p>{description}</p>
        </div>
        {canWrite && tab === "active" ? (
          <button
            className="button button-primary button-sm"
            onClick={openCreate}
          >
            <Icon name="plus" /> {t("master.add", { name: singular })}
          </button>
        ) : null}
      </div>
      <section className="panel">
        <div className="resource-toolbar">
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
          <FilterField label={t("common.search")} className="filter-search">
            <div className="search-box">
              <Icon name="search" />
              <input
                className="input"
                placeholder={t("master.search", {
                  name: singular.toLowerCase(),
                })}
                value={query}
                onChange={(event) => setQuery(event.target.value)}
              />
            </div>
          </FilterField>
        </div>
        {error && !mode ? (
          <div className="error-box table-error">
            {error}
            <button className="button button-ghost button-sm" onClick={load}>
              {t("common.retry")}
            </button>
          </div>
        ) : null}
        <div className="table-wrap">
          {loading ? (
            <div className="loading-state">{t("common.loading")}</div>
          ) : visibleRows.length === 0 ? (
            <div className="empty-state">
              <Icon name="inbox" />
              <strong>{t("common.noData")}</strong>
              <span>
                {query
                  ? t("master.notFound")
                  : t("master.empty", { name: singular })}
              </span>
            </div>
          ) : tab === "active" ? (
            <table className="data-table">
              <thead>
                <tr>
                  {columns.map((column) => (
                    <th key={column.key}>{column.label}</th>
                  ))}
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {visibleRows.map((row) => (
                  <tr key={String(row[idKey])}>
                    {columns.map((column, index) => (
                      <td key={column.key}>
                        {index === 0 ? (
                          <strong className="table-primary">
                            {column.render
                              ? column.render(row)
                              : String(row[column.key] ?? "—")}
                          </strong>
                        ) : column.render ? (
                          column.render(row)
                        ) : (
                          String(row[column.key] ?? "—")
                        )}
                      </td>
                    ))}
                    <td>
                      <div className="actions">
                        <button
                          className="icon-button"
                          title={t("common.detail")}
                          onClick={() => openForm(row)}
                        >
                          <Icon name="eye" />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          ) : (
            <table className="data-table">
              <thead>
                <tr>
                  <th>{singular}</th>
                  <th>{t("common.deletedAt")}</th>
                  <th>{t("common.deletedBy")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {visibleRows.map((row) => (
                  <tr key={String(row[idKey])}>
                    <td>
                      <strong className="table-primary">
                        {String(row[nameKey] ?? "—")}
                      </strong>
                    </td>
                    <td>
                      {row.deleted_at
                        ? formatDate(String(row.deleted_at), {
                            dateStyle: "medium",
                            timeStyle: "short",
                          })
                        : "—"}
                    </td>
                    <td>{String(row.deleted_by ?? t("common.system"))}</td>
                    <td>
                      <div className="actions">
                        {canRestore ? (
                          <button
                            className="icon-button"
                            title={t("common.restore")}
                            onClick={() => openDeleted(row, "confirmRestore")}
                          >
                            <Icon name="history" />
                          </button>
                        ) : null}
                        {canPermanentDelete ? (
                          <button
                            className="icon-button danger-icon"
                            title={t("common.deletePermanently")}
                            onClick={() => openDeleted(row, "confirmPermanent")}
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
        <div className="pagination">
          <label className="page-size">
            {t("common.show")}{" "}
            <select
              className="input"
              value={pageSize}
              onChange={(event) => setPageSize(Number(event.target.value))}
            >
              <option value={10}>10</option>
              <option value={25}>25</option>
              <option value={50}>50</option>
              <option value={100}>100</option>
            </select>
          </label>
          <span>
            {t("common.page")} {page} / {Math.max(1, pageCount)}
          </span>
          <div>
            <button
              className="button button-ghost button-sm"
              disabled={page <= 1}
              onClick={() => setPage((value) => value - 1)}
            >
              {t("common.previous")}
            </button>
            <button
              className="button button-ghost button-sm"
              disabled={page >= pageCount}
              onClick={() => setPage((value) => value + 1)}
            >
              {t("common.next")}
            </button>
          </div>
        </div>
      </section>

      {formModal ? (
        <Modal
          title={`${mode === "create" ? t("common.add") : t("common.detail")} ${singular}`}
          subtitle={t("master.formSubtitle")}
          onClose={() => setMode(null)}
          actions={
            <>
              {mode === "edit" && canWrite && allowDelete ? (
                <button
                  className="button button-danger"
                  type="button"
                  onClick={() => setMode("confirmDelete")}
                >
                  <Icon name="trash" /> {t("common.delete")}
                </button>
              ) : null}
              <span className="modal-action-spacer" />
              <button
                className="button button-ghost"
                type="button"
                onClick={() => setMode(null)}
              >
                {t("common.cancel")}
              </button>
              {canWrite ? (
                <button className="button button-primary" form="master-form">
                  {mode === "create"
                    ? t("common.save")
                    : t("common.saveChanges")}
                </button>
              ) : null}
            </>
          }
        >
          <form
            id="master-form"
            onSubmit={mode === "create" ? submitCreate : requestEdit}
          >
            {error ? <div className="error-box">{error}</div> : null}
            {fields.map((field) => (
              <div className="field" key={field.key}>
                <label>{field.label}</label>
                {field.type === "textarea" ? (
                  <textarea
                    className="input textarea"
                    disabled={!canWrite}
                    required={field.required}
                    placeholder={field.placeholder}
                    value={form[field.key] ?? ""}
                    onChange={(event) =>
                      setForm((value) => ({
                        ...value,
                        [field.key]: event.target.value,
                      }))
                    }
                  />
                ) : (
                  <input
                    className="input"
                    disabled={!canWrite}
                    type={field.type ?? "text"}
                    required={field.required}
                    placeholder={field.placeholder}
                    value={form[field.key] ?? ""}
                    onChange={(event) =>
                      setForm((value) => ({
                        ...value,
                        [field.key]: event.target.value,
                      }))
                    }
                  />
                )}
              </div>
            ))}
          </form>
        </Modal>
      ) : null}
      {mode === "confirmEdit" && selected ? (
        <Modal
          title={t("confirm.editTitle")}
          subtitle={t("confirm.editBody")}
          onClose={() => setMode("edit")}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode("edit")}
              >
                {t("common.cancel")}
              </button>
              <button className="button button-primary" onClick={confirmEdit}>
                {t("common.confirm")}
              </button>
            </>
          }
        >
          <p className="confirm-copy">
            <strong>{String(selected[nameKey])}</strong>
          </p>
          {error ? <div className="error-box">{error}</div> : null}
        </Modal>
      ) : null}
      {mode === "confirmDelete" && selected ? (
        <Modal
          title={t("confirm.deleteTitle")}
          subtitle={t("confirm.deleteBody")}
          onClose={() => setMode("edit")}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode("edit")}
              >
                {t("common.cancel")}
              </button>
              <button className="button button-danger" onClick={softDelete}>
                {t("common.delete")}
              </button>
            </>
          }
        >
          <p className="confirm-copy">
            <strong>{String(selected[nameKey])}</strong>
          </p>
          {error ? <div className="error-box">{error}</div> : null}
        </Modal>
      ) : null}
      {mode === "confirmRestore" && selected ? (
        <Modal
          title={t("confirm.restoreTitle")}
          subtitle={t("confirm.restoreBody")}
          onClose={() => setMode(null)}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode(null)}
              >
                {t("common.cancel")}
              </button>
              <button className="button button-primary" onClick={restore}>
                {t("common.restore")}
              </button>
            </>
          }
        >
          <p className="confirm-copy">
            <strong>{String(selected[nameKey])}</strong>
          </p>
          {error ? <div className="error-box">{error}</div> : null}
        </Modal>
      ) : null}
      {mode === "confirmPermanent" && selected ? (
        <Modal
          title={t("confirm.permanentTitle")}
          subtitle={t("confirm.permanentBody")}
          onClose={() => setMode(null)}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode(null)}
              >
                {t("common.cancel")}
              </button>
              <button
                className="button button-danger"
                onClick={permanentDelete}
              >
                {t("common.deletePermanently")}
              </button>
            </>
          }
        >
          <p className="confirm-copy">
            <strong>{String(selected[nameKey])}</strong>
          </p>
          {error ? <div className="error-box">{error}</div> : null}
        </Modal>
      ) : null}
      {toast ? <div className="toast">{toast}</div> : null}
    </>
  );
}
