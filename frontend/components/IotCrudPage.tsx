"use client";

import { useListFilters } from "@/lib/useListFilters";
import { FilterTools } from "./FilterTools";
import { FormEvent, ReactNode, useEffect, useRef, useState } from "react";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";
import type { User } from "@/lib/types";
import { FilterField } from "./FilterField";
import { Icon } from "./Icons";
import { Modal } from "./Modal";
import { Pagination } from "./Pagination";

type Row = Record<string, unknown>;
type Option = { value: string | number; label: string };
export type IotField = {
  normalizeValue?: (value: unknown) => unknown;
  key: string;
  label: string;
  type?: "text" | "number" | "select" | "checkbox" | "datetime-local" | "json";
  required?: boolean;
  nullable?: boolean;
  options?: Option[];
  defaultValue?: string | boolean;
};
export type IotColumn = {
  key: string;
  label: string;
  render?: (row: Row) => ReactNode;
};
type PageResult = { items: Row[]; total: number; total_pages: number };
type Counts = { active_count: number; deleted_count: number };
type Mode =
  | "create"
  | "edit"
  | "confirm-edit"
  | "confirm-delete"
  | "confirm-restore"
  | "confirm-permanent"
  | null;

export function IotCrudPage({
  title,
  description,
  singular,
  endpoint,
  idKey,
  nameKey,
  fields,
  columns,
  writePermission = "iot.update",
  deletedPermissionPrefix,
}: {
  title: string;
  description: string;
  singular: string;
  endpoint: string;
  idKey: string;
  nameKey: string;
  fields: IotField[];
  columns: IotColumn[];
  writePermission?: string;
  deletedPermissionPrefix: string;
}) {
  const { t, formatDate } = useI18n();
  const [rows, setRows] = useState<Row[]>([]);
  const [counts, setCounts] = useState<Counts>({
    active_count: 0,
    deleted_count: 0,
  });
  const filters = useListFilters({ tab: "active", query: "", page: 1, pageSize: 10 });
  const [tab, setTab] = filters.field("tab");
  const [query, setQuery] = filters.field("query");
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const [pages, setPages] = useState(0);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [toast, setToast] = useState("");
  const [canWrite, setCanWrite] = useState(false);
  const [canReadDeleted, setCanReadDeleted] = useState(false);
  const [canRestore, setCanRestore] = useState(false);
  const [canPermanent, setCanPermanent] = useState(false);
  const [mode, setMode] = useState<Mode>(null);
  const [selected, setSelected] = useState<Row | null>(null);
  const [form, setForm] = useState<Record<string, string | boolean>>({});
  const requestVersion = useRef(0);
  const refreshing = useRef(false);

  async function load(background = false) {
    if (!filters.ready || (background && refreshing.current)) return;
    const version = ++requestVersion.current;
    refreshing.current = true;
    if (!background) {
      setLoading(true);
      setError("");
    }
    try {
      const params = new URLSearchParams({
        page: String(page),
        page_size: String(pageSize),
        search: query,
        deleted: String(tab === "deleted"),
      });
      const [result, countData] = await Promise.all([
        api<PageResult>(`${endpoint}?${params}`),
        api<Counts>(`${endpoint}/counts`),
      ]);
      if (version !== requestVersion.current) return;
      setRows(result.items);
      setPages(result.total_pages);
      setTotal(result.total);
      setCounts(countData);
    } catch (reason) {
      if (version !== requestVersion.current) return;
      setError(reason instanceof Error ? reason.message : t("common.loadFailed"));
    } finally {
      if (version === requestVersion.current) {
        setLoading(false);
        refreshing.current = false;
      }
    }
  }
  useEffect(() => {
    let active = true;
    const refreshPermissions = () => api<User>("/auth/me")
      .then((user) => {
        if (!active) return;
        const admin = user.is_superadmin;
        const permissions = new Set(
          user.role.permissions.map((item) => item.kode),
        );
        setCanWrite(admin || permissions.has(writePermission));
        setCanReadDeleted(
          admin || permissions.has(`${deletedPermissionPrefix}.read`),
        );
        setCanRestore(
          admin || permissions.has(`${deletedPermissionPrefix}.restore`),
        );
        setCanPermanent(
          admin || permissions.has(`${deletedPermissionPrefix}.delete`),
        );
      })
      .catch(() => {
        if (!active) return;
        setCanWrite(false);
        setCanReadDeleted(false);
        setCanRestore(false);
        setCanPermanent(false);
      });
    void refreshPermissions();
    window.addEventListener("focus", refreshPermissions);
    return () => {
      active = false;
      window.removeEventListener("focus", refreshPermissions);
    };
  }, [deletedPermissionPrefix, writePermission]);
  useEffect(() => {
    const timer = window.setTimeout(load, 250);
    return () => {
      window.clearTimeout(timer);
      requestVersion.current++;
      refreshing.current = false;
    };
  }, [filters.ready, page, pageSize, query, tab, endpoint]); // eslint-disable-line react-hooks/exhaustive-deps
  useEffect(() => {
    if (endpoint !== "/iot/devices" || mode !== null) return;
    const refresh = () => {
      if (document.visibilityState === "visible") void load(true);
    };
    const timer = window.setInterval(refresh, 15000);
    window.addEventListener("focus", refresh);
    return () => {
      window.clearInterval(timer);
      window.removeEventListener("focus", refresh);
    };
  }, [endpoint, page, pageSize, query, tab, mode]);

  function notify(message: string) {
    setToast(message);
    window.setTimeout(() => setToast(""), 3000);
  }
  function fill(row?: Row) {
    setForm(
      Object.fromEntries(
        fields.map((field) => {
          const initialValue = row?.[field.key] ?? field.defaultValue ?? "";
          const source = field.normalizeValue ? field.normalizeValue(initialValue) : initialValue;
          const raw =
            field.type === "json" && typeof source === "object"
              ? JSON.stringify(source, null, 2)
              : source;
          const value =
            field.type === "checkbox"
              ? Boolean(raw)
              : field.type === "datetime-local" && raw
                ? String(raw).slice(0, 16)
                : String(raw);
          return [field.key, value];
        }),
      ),
    );
  }
  function openCreate() {
    setSelected(null);
    setError("");
    fill();
    setMode("create");
  }
  function openEdit(row: Row) {
    setSelected(row);
    setError("");
    fill(row);
    setMode("edit");
  }
  function payload() {
    return Object.fromEntries(
      fields.map((field) => {
        const value = form[field.key];
        if (field.type === "number" || field.type === "select") {
          if ((value === "" || value === undefined) && field.nullable)
            return [field.key, null];
          if (
            field.options &&
            field.options.every((item) => typeof item.value === "string")
          ) {
            return [field.key, value];
          }
          return [field.key, Number(value)];
        }
        if (field.type === "datetime-local") return [field.key, value || null];
        if (field.type === "json") {
          try {
            return [field.key, JSON.parse(String(value || "{}"))];
          } catch {
            throw new Error(t("analytics.invalidJson"));
          }
        }
        return [field.key, value];
      }),
    );
  }
  async function submit(event: FormEvent) {
    event.preventDefault();
    if (mode === "edit") {
      setMode("confirm-edit");
      return;
    }
    setError("");
    try {
      await api(endpoint, { method: "POST", body: JSON.stringify(payload()) });
      setMode(null);
      notify(t("master.created", { name: singular }));
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.saveFailed"),
      );
    }
  }
  async function perform(action: "edit" | "delete" | "restore" | "permanent") {
    if (!selected) return;
    const id = selected[idKey];
    const path =
      action === "restore" || action === "permanent"
        ? `${endpoint}/${id}/${action}`
        : `${endpoint}/${id}`;
    const method =
      action === "edit" ? "PUT" : action === "restore" ? "POST" : "DELETE";
    setError("");
    try {
      await api(path, {
        method,
        body: action === "edit" ? JSON.stringify(payload()) : undefined,
      });
      setMode(null);
      notify(
        action === "edit"
          ? t("master.updated", { name: singular })
          : action === "restore"
            ? t("master.restored", { name: singular })
            : action === "permanent"
              ? t("master.permanentDeleted", { name: singular })
              : t("master.deleted", { name: singular }),
      );
      await load();
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : t("common.actionFailed"));
    }
  }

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
                value={query}
                onChange={(event) => setQuery(event.target.value)}
                placeholder={t("master.search", {
                  name: singular.toLowerCase(),
                })}
              />
            </div>
          </FilterField>
        </div>
        <FilterTools filters={filters} />
        {error && !mode ? (
          <div className="error-box table-error">{error}</div>
        ) : null}
        <div className="table-wrap">
          {loading ? (
            <div className="loading-state">{t("common.loading")}</div>
          ) : rows.length ? (
            <table className="data-table">
              <thead>
                <tr>
                  {(tab === "active"
                    ? columns
                    : [{ key: nameKey, label: singular }]
                  ).map((column) => (
                    <th key={column.key}>{column.label}</th>
                  ))}
                  {tab === "deleted" ? (
                    <>
                      <th>{t("common.deletedAt")}</th>
                      <th>{t("common.deletedBy")}</th>
                    </>
                  ) : null}
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((row) => (
                  <tr key={String(row[idKey])}>
                    {(tab === "active"
                      ? columns
                      : [{ key: nameKey, label: singular }]
                    ).map((column, index) => (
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
                    {tab === "deleted" ? (
                      <>
                        <td className="mono">
                          {row.deleted_at
                            ? formatDate(String(row.deleted_at), {
                                dateStyle: "medium",
                                timeStyle: "short",
                              })
                            : "—"}
                        </td>
                        <td>{String(row.deleted_by ?? t("common.system"))}</td>
                      </>
                    ) : null}
                    <td>
                      <div className="actions">
                        {tab === "active" ? (
                          <button
                            className="icon-button"
                            onClick={() => openEdit(row)}
                            title={t("common.detail")}
                          >
                            <Icon name="eye" />
                          </button>
                        ) : (
                          <>
                            {canRestore ? (
                              <button
                                className="icon-button"
                                onClick={() => {
                                  setSelected(row);
                                  setMode("confirm-restore");
                                }}
                                title={t("common.restore")}
                              >
                                <Icon name="history" />
                              </button>
                            ) : null}
                            {canPermanent ? (
                              <button
                                className="icon-button danger-icon"
                                onClick={() => {
                                  setSelected(row);
                                  setMode("confirm-permanent");
                                }}
                                title={t("common.deletePermanently")}
                              >
                                <Icon name="trash" />
                              </button>
                            ) : null}
                          </>
                        )}
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          ) : (
            <div className="empty-state">
              <Icon name="inbox" />
              <strong>{t("common.noData")}</strong>
            </div>
          )}
        </div>
        <Pagination
          total={total}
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

      {mode === "create" || mode === "edit" ? (
        <Modal
          title={`${mode === "create" ? t("common.add") : t("common.detail")} ${singular}`}
          subtitle={t("master.formSubtitle")}
          onClose={() => setMode(null)}
          actions={
            <>
              <>
                {mode === "edit" && canWrite ? (
                  <button
                    className="button button-danger"
                    onClick={() => setMode("confirm-delete")}
                  >
                    <Icon name="trash" /> {t("common.delete")}
                  </button>
                ) : null}
              </>
              <span className="modal-action-spacer" />
              <button
                className="button button-ghost"
                onClick={() => setMode(null)}
              >
                {t("common.cancel")}
              </button>
              {canWrite ? (
                <button className="button button-primary" form="iot-form">
                  {t("common.save")}
                </button>
              ) : null}
            </>
          }
        >
          <form id="iot-form" onSubmit={submit}>
            {error ? <div className="error-box">{error}</div> : null}
            <div className="form-grid">
              {fields.map((field) => (
                <div
                  className={
                    field.type === "checkbox" || field.type === "json"
                      ? "field form-span"
                      : "field"
                  }
                  key={field.key}
                >
                  <label>{field.label}</label>
                  {field.type === "select" ? (
                    <select
                      className="input"
                      required={field.required}
                      disabled={!canWrite}
                      value={String(form[field.key] ?? "")}
                      onChange={(event) =>
                        setForm({ ...form, [field.key]: event.target.value })
                      }
                    >
                      {field.nullable ? <option value="">—</option> : null}
                      {field.options?.map((option) => (
                        <option key={String(option.value)} value={option.value}>
                          {option.label}
                        </option>
                      ))}
                    </select>
                  ) : field.type === "checkbox" ? (
                    <label className="check-row">
                      <input
                        type="checkbox"
                        checked={Boolean(form[field.key])}
                        disabled={!canWrite}
                        onChange={(event) =>
                          setForm({
                            ...form,
                            [field.key]: event.target.checked,
                          })
                        }
                      />{" "}
                      {field.label}
                    </label>
                  ) : field.type === "json" ? (
                    <textarea
                      className="input analytics-json-input"
                      required={field.required}
                      disabled={!canWrite}
                      value={String(form[field.key] ?? "")}
                      onChange={(event) =>
                        setForm({ ...form, [field.key]: event.target.value })
                      }
                    />
                  ) : (
                    <input
                      className="input"
                      type={field.type ?? "text"}
                      required={field.required}
                      disabled={!canWrite}
                      value={String(form[field.key] ?? "")}
                      onChange={(event) =>
                        setForm({ ...form, [field.key]: event.target.value })
                      }
                    />
                  )}
                </div>
              ))}
            </div>
          </form>
        </Modal>
      ) : null}
      {mode && mode.startsWith("confirm-") && selected ? (
        <Modal
          title={
            mode === "confirm-edit"
              ? t("confirm.editTitle")
              : mode === "confirm-delete"
                ? t("confirm.deleteTitle")
                : mode === "confirm-restore"
                  ? t("confirm.restoreTitle")
                  : t("confirm.permanentTitle")
          }
          subtitle={String(selected[nameKey] ?? singular)}
          onClose={() =>
            setMode(
              mode === "confirm-edit" || mode === "confirm-delete"
                ? "edit"
                : null,
            )
          }
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode(null)}
              >
                {t("common.cancel")}
              </button>
              <button
                className={`button ${mode === "confirm-delete" || mode === "confirm-permanent" ? "button-danger" : "button-primary"}`}
                onClick={() =>
                  void perform(
                    mode === "confirm-edit"
                      ? "edit"
                      : mode === "confirm-delete"
                        ? "delete"
                        : mode === "confirm-restore"
                          ? "restore"
                          : "permanent",
                  )
                }
              >
                {t("common.confirm")}
              </button>
            </>
          }
        >
          <p className="confirm-copy">
            {mode === "confirm-edit"
              ? t("confirm.editBody")
              : mode === "confirm-delete"
                ? t("confirm.deleteBody")
                : mode === "confirm-restore"
                  ? t("confirm.restoreBody")
                  : t("confirm.permanentBody")}
          </p>
          {error ? <div className="error-box">{error}</div> : null}
        </Modal>
      ) : null}
      {toast ? <div className="toast">{toast}</div> : null}
    </>
  );
}
