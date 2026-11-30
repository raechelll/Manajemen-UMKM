"use client";

import { useListFilters, useLatestRequest } from "@/lib/useListFilters";
import { FilterTools } from "@/components/FilterTools";
import { FormEvent, useEffect, useState } from "react";
import { Icon } from "@/components/Icons";
import { Modal } from "@/components/Modal";
import { FilterField } from "@/components/FilterField";
import { Pagination } from "@/components/Pagination";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";
import type { User } from "@/lib/types";

type Product = {
  id_produk: number;
  kode_produk: string;
  nama_produk: string;
  id_kategori: number;
  kategori: string;
  id_satuan: number;
  satuan: string;
  jenis_produk: string;
  stok_minimum: number;
  is_aktif: boolean;
  stok_per_gudang?: { nama_gudang: string; stok: number }[];
  deleted_at?: string;
  deleted_by?: string;
};
type Category = { id_kategori: number; nama_kategori: string };
type Unit = { id_satuan: number; nama_satuan: string; simbol: string | null };
type Page<T> = { items: T[]; total: number; total_pages: number };
type Counts = { active_count: number; deleted_count: number };
type Mode =
  | "create"
  | "edit"
  | "confirm-edit"
  | "confirm-delete"
  | "confirm-restore"
  | "confirm-permanent"
  | null;
const emptyForm = {
  kode_produk: "",
  nama_produk: "",
  id_kategori: "",
  id_satuan: "",
  jenis_produk: "BAHAN_BAKU",
  stok_minimum: "0",
  is_aktif: true,
};

export default function ProductsPage() {
  const { t, formatDate, formatNumber } = useI18n();
  const [products, setProducts] = useState<Product[]>([]);
  const [categories, setCategories] = useState<Category[]>([]);
  const [units, setUnits] = useState<Unit[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [toast, setToast] = useState("");
  const [permissions, setPermissions] = useState<Set<string>>(new Set());
  const [admin, setAdmin] = useState(false);
  const filters = useListFilters({ query: "", category: "", kind: "", active: "", page: 1, pageSize: 10, tab: "active", sort: "" });
  const [sort] = filters.field("sort");
  const [query, setQuery] = filters.field("query");
  const [category, setCategory] = filters.field("category");
  const [kind, setKind] = filters.field("kind");
  const [active, setActive] = filters.field("active");
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const [pages, setPages] = useState(0);
  const [total, setTotal] = useState(0);
  const [counts, setCounts] = useState<Counts>({
    active_count: 0,
    deleted_count: 0,
  });
  const [tab, setTab] = filters.field("tab");
  const [selected, setSelected] = useState<Product | null>(null);
  const [mode, setMode] = useState<Mode>(null);
  const [form, setForm] = useState(emptyForm);
  const canWrite = admin || permissions.has("master.update");
  const canReadDeleted = admin || permissions.has("products.deleted.read");
  const canRestore = admin || permissions.has("products.deleted.restore");
  const canPermanent = admin || permissions.has("products.deleted.delete");

  const latestRequest = useLatestRequest(JSON.stringify(filters.values));

  async function load() {
    if (!filters.ready) return;
    const request = latestRequest.start();
    setLoading(true);
    setError("");
    try {
      const params = new URLSearchParams({
        page: String(page),
        page_size: String(pageSize),
        search: query,
      });
      if (sort) params.set("sort", sort);
      if (category) params.set("category_id", category);
      if (kind) params.set("type", kind);
      if (active) params.set("is_active", active);
      const [result, nextCounts] = await Promise.all([
        api<Page<Product>>(
          `${tab === "deleted" ? "/products/deleted" : "/products"}?${params}`, { signal: request.signal }),
        api<Counts>("/products/counts", { signal: request.signal }),
      ]);
      if (!request.current()) return;
      setProducts(result.items);
      if (!request.current()) return;
      setTotal(result.total);
      if (!request.current()) return;
      setPages(result.total_pages);
      if (!request.current()) return;
      setCounts(nextCounts);
    } catch (reason) {
      if (!request.current()) return;
      setError(
        reason instanceof Error ? reason.message : t("common.loadFailed"),
      );
    } finally {
      if (!request.current()) return;
      setLoading(false);
    }
  }
  useEffect(() => {
    Promise.all([
      api<Category[]>("/categories"),
      api<Unit[]>("/units"),
      api<User>("/auth/me"),
    ])
      .then(([categoryRows, unitRows, user]) => {
        setCategories(categoryRows);
        setUnits(unitRows);
        setAdmin(user.is_superadmin);
        setPermissions(new Set(user.role.permissions.map((item) => item.kode)));
      })
      .catch((reason) =>
        setError(
          reason instanceof Error
            ? reason.message
            : t("common.loadFailed"),
        ),
      );
  }, []);
  useEffect(() => {
    const timer = window.setTimeout(load, 300);
    return () => window.clearTimeout(timer);
  }, [page, pageSize, query, category, kind, active, tab, filters.ready, sort]); // eslint-disable-line react-hooks/exhaustive-deps
  useEffect(() => {
    if (tab === "deleted" && !canReadDeleted && !loading) setTab("active");
  }, [tab, canReadDeleted, loading]);
  function notify(message: string) {
    setToast(message);
    window.setTimeout(() => setToast(""), 3000);
  }
  function fill(item: Product) {
    setForm({
      kode_produk: item.kode_produk,
      nama_produk: item.nama_produk,
      id_kategori: String(item.id_kategori),
      id_satuan: String(item.id_satuan),
      jenis_produk: item.jenis_produk,
      stok_minimum: String(item.stok_minimum),
      is_aktif: item.is_aktif,
    });
  }
  function openCreate() {
    setSelected(null);
    setError("");
    setForm({
      ...emptyForm,
      id_kategori: String(categories[0]?.id_kategori ?? ""),
      id_satuan: String(units[0]?.id_satuan ?? ""),
    });
    setMode("create");
  }
  async function openDetail(item: Product) {
    setError("");
    try {
      const detail = await api<Product>(`/products/${item.id_produk}`);
      setSelected(detail);
      fill(detail);
      setMode("edit");
    } catch (reason) {
      notify(reason instanceof Error ? reason.message : t("common.loadFailed"));
    }
  }
  function payload() {
    return {
      ...form,
      id_kategori: Number(form.id_kategori),
      id_satuan: Number(form.id_satuan),
      stok_minimum: Number(form.stok_minimum),
    };
  }
  async function submit(event: FormEvent) {
    event.preventDefault();
    if (mode === "edit") {
      setMode("confirm-edit");
      return;
    }
    setError("");
    try {
      await api("/products", {
        method: "POST",
        body: JSON.stringify(payload()),
      });
      setMode(null);
      notify(t("master.created", { name: t("nav.products") }));
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.saveFailed"),
      );
    }
  }
  async function update() {
    if (!selected) return;
    setError("");
    try {
      await api(`/products/${selected.id_produk}`, {
        method: "PUT",
        body: JSON.stringify(payload()),
      });
      setMode(null);
      notify(t("master.updated", { name: t("nav.products") }));
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.saveFailed"),
      );
    }
  }
  async function action(
    path: string,
    method: "POST" | "DELETE",
    message: string,
  ) {
    if (!selected) return;
    setError("");
    try {
      await api(path, { method });
      setMode(null);
      notify(message);
      await load();
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : t("common.actionFailed"));
    }
  }
  const typeLabel = (value: string) =>
    ({
      BAHAN_BAKU: t("products.raw"),
      BARANG_JADI: t("products.finished"),
      KEMASAN: t("products.packaging"),
    })[value] ?? value;

  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("products.title")}</h2>
          <p>{t("products.description")}</p>
        </div>
        {canWrite && tab === "active" ? (
          <button
            className="button button-primary button-sm"
            onClick={openCreate}
          >
            <Icon name="plus" /> {t("products.add")}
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
        </div>
        <div className="product-filters">
          <FilterField label={t("common.search")} className="filter-search">
            <div className="search-box">
              <Icon name="search" />
              <input
                className="input"
                placeholder={t("products.search")}
                value={query}
                onChange={(event) => setQuery(event.target.value)}
              />
            </div>
          </FilterField>
          <FilterField label={t("inventory.category")}>
            <select
              className="input"
              value={category}
              onChange={(event) => setCategory(event.target.value)}
            >
              <option value="">{t("products.allCategories")}</option>
              {categories.map((item) => (
                <option key={item.id_kategori} value={item.id_kategori}>
                  {item.nama_kategori}
                </option>
              ))}
            </select>
          </FilterField>
          <FilterField label={t("movements.type")}>
            <select
              className="input"
              value={kind}
              onChange={(event) => setKind(event.target.value)}
            >
              <option value="">{t("products.allTypes")}</option>
              <option value="BAHAN_BAKU">{t("products.raw")}</option>
              <option value="BARANG_JADI">{t("products.finished")}</option>
              <option value="KEMASAN">{t("products.packaging")}</option>
            </select>
          </FilterField>
          <FilterField label={t("common.status")}>
            <select
              className="input"
              value={active}
              onChange={(event) => setActive(event.target.value)}
            >
              <option value="">{t("products.allStatuses")}</option>
              <option value="true">{t("common.active")}</option>
              <option value="false">{t("common.inactive")}</option>
            </select>
          </FilterField>
          <span className="badge blue">
            {total} {t("nav.products").toUpperCase()}
          </span>
        </div>
        <FilterTools filters={filters} displayValues={{ category: categories.find((item) => String(item.id_kategori) === category)?.nama_kategori }} sortOptions={[{ value: "name_asc", label: t("filters.nameAsc") }, { value: "name_desc", label: t("filters.nameDesc") }]} />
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
          ) : products.length === 0 ? (
            <div className="empty-state">
              <Icon name="inbox" />
              <strong>{t("products.notFound")}</strong>
              <span>{t("products.emptyHint")}</span>
            </div>
          ) : tab === "active" ? (
            <table className="data-table">
              <thead>
                <tr>
                  <th>{t("nav.products")}</th>
                  <th>{t("products.category")}</th>
                  <th>{t("products.type")}</th>
                  <th>{t("products.unit")}</th>
                  <th>{t("products.minimum")}</th>
                  <th>{t("common.status")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {products.map((item) => (
                  <tr key={item.id_produk}>
                    <td>
                      <div className="product-cell">
                        <span className="product-code">{item.kode_produk}</span>
                        <strong>{item.nama_produk}</strong>
                      </div>
                    </td>
                    <td>{item.kategori}</td>
                    <td>{typeLabel(item.jenis_produk)}</td>
                    <td>{item.satuan}</td>
                    <td className="mono">
                      {formatNumber(Number(item.stok_minimum))}
                    </td>
                    <td>
                      <span
                        className={`badge ${item.is_aktif ? "" : "inactive"}`}
                      >
                        {item.is_aktif
                          ? t("common.active")
                          : t("common.inactive")}
                      </span>
                    </td>
                    <td>
                      <button
                        className="icon-button"
                        title={t("common.detail")}
                        onClick={() => openDetail(item)}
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
                  <th>{t("nav.products")}</th>
                  <th>{t("products.category")}</th>
                  <th>{t("products.type")}</th>
                  <th>{t("products.unit")}</th>
                  <th>{t("common.status")}</th>
                  <th>{t("common.deletedAt")}</th>
                  <th>{t("common.deletedBy")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {products.map((item) => (
                  <tr key={item.id_produk}>
                    <td>
                      <div className="product-cell">
                        <span className="product-code">{item.kode_produk}</span>
                        <strong>{item.nama_produk}</strong>
                      </div>
                    </td>
                    <td>{item.kategori}</td>
                    <td>{typeLabel(item.jenis_produk)}</td>
                    <td>{item.satuan}</td>
                    <td>
                      <span
                        className={`badge ${item.is_aktif ? "" : "inactive"}`}
                      >
                        {item.is_aktif
                          ? t("common.active")
                          : t("common.inactive")}
                      </span>
                    </td>
                    <td>
                      {item.deleted_at
                        ? formatDate(item.deleted_at, {
                            dateStyle: "medium",
                            timeStyle: "short",
                          })
                        : "—"}
                    </td>
                    <td>{item.deleted_by ?? t("common.system")}</td>
                    <td>
                      <div className="actions">
                        {canRestore ? (
                          <button
                            className="icon-button"
                            onClick={() => {
                              setSelected(item);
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
                              setSelected(item);
                              setMode("confirm-permanent");
                            }}
                            title={t("common.deletePermanently")}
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
          title={`${mode === "create" ? t("common.add") : t("common.detail")} ${t("nav.products")}`}
          subtitle={t("master.formSubtitle")}
          onClose={() => setMode(null)}
          actions={
            <>
              {mode === "edit" && canWrite ? (
                <button
                  className="button button-danger"
                  onClick={() => setMode("confirm-delete")}
                >
                  <Icon name="trash" /> {t("common.delete")}
                </button>
              ) : null}
              <span className="modal-action-spacer" />
              <button
                className="button button-ghost"
                onClick={() => setMode(null)}
              >
                {t("common.cancel")}
              </button>
              {canWrite ? (
                <button className="button button-primary" form="product-form">
                  {mode === "create"
                    ? t("common.save")
                    : t("common.saveChanges")}
                </button>
              ) : null}
            </>
          }
        >
          <form id="product-form" onSubmit={submit}>
            {error ? <div className="error-box">{error}</div> : null}
            <div className="form-grid">
              <Field label={t("products.code")}>
                <input
                  className="input"
                  disabled={!canWrite}
                  required
                  value={form.kode_produk}
                  onChange={(event) =>
                    setForm({ ...form, kode_produk: event.target.value })
                  }
                />
              </Field>
              <Field label={t("products.name")}>
                <input
                  className="input"
                  disabled={!canWrite}
                  required
                  value={form.nama_produk}
                  onChange={(event) =>
                    setForm({ ...form, nama_produk: event.target.value })
                  }
                />
              </Field>
              <Field label={t("products.category")}>
                <select
                  className="input"
                  disabled={!canWrite}
                  required
                  value={form.id_kategori}
                  onChange={(event) =>
                    setForm({ ...form, id_kategori: event.target.value })
                  }
                >
                  {categories.map((item) => (
                    <option key={item.id_kategori} value={item.id_kategori}>
                      {item.nama_kategori}
                    </option>
                  ))}
                </select>
              </Field>
              <Field label={t("products.unit")}>
                <select
                  className="input"
                  disabled={!canWrite}
                  required
                  value={form.id_satuan}
                  onChange={(event) =>
                    setForm({ ...form, id_satuan: event.target.value })
                  }
                >
                  {units.map((item) => (
                    <option key={item.id_satuan} value={item.id_satuan}>
                      {item.nama_satuan} {item.simbol ? `(${item.simbol})` : ""}
                    </option>
                  ))}
                </select>
              </Field>
              <Field label={t("products.type")}>
                <select
                  className="input"
                  disabled={!canWrite}
                  value={form.jenis_produk}
                  onChange={(event) =>
                    setForm({ ...form, jenis_produk: event.target.value })
                  }
                >
                  <option value="BAHAN_BAKU">{t("products.raw")}</option>
                  <option value="BARANG_JADI">{t("products.finished")}</option>
                  <option value="KEMASAN">{t("products.packaging")}</option>
                </select>
              </Field>
              <Field label={t("products.minimum")}>
                <input
                  className="input"
                  disabled={!canWrite}
                  type="number"
                  min="0"
                  step="0.01"
                  required
                  value={form.stok_minimum}
                  onChange={(event) =>
                    setForm({ ...form, stok_minimum: event.target.value })
                  }
                />
              </Field>
            </div>
            <label className="check-row">
              <input
                type="checkbox"
                disabled={!canWrite}
                checked={form.is_aktif}
                onChange={(event) =>
                  setForm({ ...form, is_aktif: event.target.checked })
                }
              />{" "}
              {t("common.active")}
            </label>
            {mode === "edit" ? (
              <div className="stock-list">
                <h4>{t("products.stockByWarehouse")}</h4>
                {selected?.stok_per_gudang?.length ? (
                  selected.stok_per_gudang.map((item) => (
                    <div key={item.nama_gudang}>
                      <span>{item.nama_gudang}</span>
                      <strong>
                        {formatNumber(Number(item.stok))} {selected.satuan}
                      </strong>
                    </div>
                  ))
                ) : (
                  <p>{t("products.noWarehouse")}</p>
                )}
              </div>
            ) : null}
          </form>
        </Modal>
      ) : null}
      {mode === "confirm-edit" && selected ? (
        <Confirm
          title={t("confirm.editTitle")}
          body={t("confirm.editBody")}
          label={selected.nama_produk}
          cancel={() => setMode("edit")}
          action={update}
          actionLabel={t("common.confirm")}
          error={error}
        />
      ) : null}
      {mode === "confirm-delete" && selected ? (
        <Confirm
          title={t("confirm.deleteTitle")}
          body={t("confirm.deleteBody")}
          label={selected.nama_produk}
          cancel={() => setMode("edit")}
          action={() =>
            action(
              `/products/${selected.id_produk}`,
              "DELETE",
              t("master.deleted", { name: t("nav.products") }),
            )
          }
          actionLabel={t("common.delete")}
          danger
          error={error}
        />
      ) : null}
      {mode === "confirm-restore" && selected ? (
        <Confirm
          title={t("confirm.restoreTitle")}
          body={t("confirm.restoreBody")}
          label={selected.nama_produk}
          cancel={() => setMode(null)}
          action={() =>
            action(
              `/products/${selected.id_produk}/restore`,
              "POST",
              t("master.restored", { name: t("nav.products") }),
            )
          }
          actionLabel={t("common.restore")}
          error={error}
        />
      ) : null}
      {mode === "confirm-permanent" && selected ? (
        <Confirm
          title={t("confirm.permanentTitle")}
          body={t("confirm.permanentBody")}
          label={selected.nama_produk}
          cancel={() => setMode(null)}
          action={() =>
            action(
              `/products/${selected.id_produk}/permanent`,
              "DELETE",
              t("master.permanentDeleted", { name: t("nav.products") }),
            )
          }
          actionLabel={t("common.deletePermanently")}
          danger
          error={error}
        />
      ) : null}
      {toast ? <div className="toast">{toast}</div> : null}
    </>
  );
}

function Field({
  label,
  children,
}: {
  label: string;
  children: React.ReactNode;
}) {
  return (
    <div className="field">
      <label>{label}</label>
      {children}
    </div>
  );
}
function Confirm({
  title,
  body,
  label,
  cancel,
  action,
  actionLabel,
  danger,
  error,
}: {
  title: string;
  body: string;
  label: string;
  cancel: () => void;
  action: () => void;
  actionLabel: string;
  danger?: boolean;
  error: string;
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
            {actionLabel}
          </button>
        </>
      }
    >
      <p className="confirm-copy">
        <strong>{label}</strong>
      </p>
      {error ? <div className="error-box">{error}</div> : null}
    </Modal>
  );
}
