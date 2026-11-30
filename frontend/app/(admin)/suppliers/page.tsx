"use client";

import { useListFilters, useLatestRequest } from "@/lib/useListFilters";
import { FilterTools } from "@/components/FilterTools";
import { FormEvent, useEffect, useState } from "react";
import { Icon } from "@/components/Icons";
import { FilterField } from "@/components/FilterField";
import { Modal } from "@/components/Modal";
import { Pagination } from "@/components/Pagination";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";
import type { User } from "@/lib/types";

type Supplier = {
  id_supplier: number;
  nama: string;
  telepon: string | null;
  email: string | null;
  alamat: string | null;
  deleted_at?: string;
  deleted_by?: string;
};
type SupplierProduct = {
  id_supplier_produk: number;
  id_produk: number;
  kode_produk: string;
  nama_produk: string;
  harga_beli: number | null;
  lead_time_hari: number;
  is_supplier_utama: boolean;
  satuan: string;
};
type Product = { id_produk: number; kode_produk: string; nama_produk: string };
type Page<T> = { items: T[]; total: number; total_pages: number };
type Counts = { active_count: number; deleted_count: number };
type Mode =
  | "create"
  | "edit"
  | "confirm-edit"
  | "confirm-delete"
  | "confirm-restore"
  | "confirm-permanent"
  | "product"
  | "delete-product"
  | null;
const emptySupplier = { nama: "", telepon: "", email: "", alamat: "" };
const emptyRelation = {
  id_produk: "",
  harga_beli: "",
  lead_time_hari: "0",
  is_supplier_utama: false,
};

export default function SuppliersPage() {
  const { t, formatDate, locale } = useI18n();
  const [suppliers, setSuppliers] = useState<Supplier[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
  const [supplierProducts, setSupplierProducts] = useState<SupplierProduct[]>(
    [],
  );
  const filters = useListFilters({ query: "", page: 1, pageSize: 10, tab: "active" });
  const [query, setQuery] = filters.field("query");
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const [pages, setPages] = useState(0);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [toast, setToast] = useState("");
  const [permissions, setPermissions] = useState<Set<string>>(new Set());
  const [admin, setAdmin] = useState(false);
  const [tab, setTab] = filters.field("tab");
  const [counts, setCounts] = useState<Counts>({
    active_count: 0,
    deleted_count: 0,
  });
  const [selected, setSelected] = useState<Supplier | null>(null);
  const [selectedRelation, setSelectedRelation] =
    useState<SupplierProduct | null>(null);
  const [mode, setMode] = useState<Mode>(null);
  const [form, setForm] = useState(emptySupplier);
  const [relation, setRelation] = useState(emptyRelation);
  const canWrite = admin || permissions.has("master.update"),
    canReadDeleted = admin || permissions.has("suppliers.deleted.read"),
    canRestore = admin || permissions.has("suppliers.deleted.restore"),
    canPermanent = admin || permissions.has("suppliers.deleted.delete");

  const latestRequest = useLatestRequest(JSON.stringify(filters.values));

  async function load() {
    if (!filters.ready) return;
    const request = latestRequest.start();
    setLoading(true);
    setError("");
    try {
      const path =
        tab === "deleted"
          ? `/suppliers/deleted?page=${page}&page_size=${pageSize}&search=${encodeURIComponent(query)}`
          : `/suppliers?page=${page}&page_size=${pageSize}&search=${encodeURIComponent(query)}`;
      const [result, nextCounts] = await Promise.all([
        api<Page<Supplier>>(path, { signal: request.signal }),
        api<Counts>("/suppliers/counts", { signal: request.signal }),
      ]);
      if (!request.current()) return;
      setSuppliers(result.items);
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
      api<Page<Product>>("/products?page_size=100"),
      api<User>("/auth/me"),
    ])
      .then(([result, user]) => {
        setProducts(result.items);
        setAdmin(user.is_superadmin);
        setPermissions(
          new Set(user.role.permissions.map((permission) => permission.kode)),
        );
      })
      .catch(() => null);
  }, []);
  useEffect(() => {
    const timer = window.setTimeout(load, 300);
    return () => window.clearTimeout(timer);
  }, [page, pageSize, query, tab, filters.ready]); // eslint-disable-line react-hooks/exhaustive-deps
  useEffect(() => {
    if (tab === "deleted" && !canReadDeleted && !loading) setTab("active");
  }, [tab, canReadDeleted, loading]);
  function notify(message: string) {
    setToast(message);
    window.setTimeout(() => setToast(""), 3000);
  }
  function openCreate() {
    setSelected(null);
    setForm(emptySupplier);
    setError("");
    setMode("create");
  }
  async function openDetail(item: Supplier) {
    setSelected(item);
    setForm({
      nama: item.nama,
      telepon: item.telepon ?? "",
      email: item.email ?? "",
      alamat: item.alamat ?? "",
    });
    setError("");
    try {
      setSupplierProducts(
        await api<SupplierProduct[]>(`/suppliers/${item.id_supplier}/products`),
      );
      setMode("edit");
    } catch (reason) {
      notify(
        reason instanceof Error
          ? reason.message
          : t("common.loadFailed"),
      );
    }
  }
  async function save(event: FormEvent) {
    event.preventDefault();
    setError("");
    if (mode === "edit") {
      setMode("confirm-edit");
      return;
    }
    try {
      await api("/suppliers", { method: "POST", body: JSON.stringify(form) });
      setMode(null);
      notify(t("master.created", { name: t("suppliers.singular") }));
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
      await api(`/suppliers/${selected.id_supplier}`, {
        method: "PUT",
        body: JSON.stringify(form),
      });
      setMode(null);
      notify(t("master.updated", { name: t("suppliers.singular") }));
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.saveFailed"),
      );
    }
  }
  async function resourceAction(kind: "delete" | "restore" | "permanent") {
    if (!selected) return;
    setError("");
    const path =
      kind === "delete"
        ? `/suppliers/${selected.id_supplier}`
        : `/suppliers/${selected.id_supplier}/${kind}`;
    const method = kind === "restore" ? "POST" : "DELETE";
    try {
      await api(path, { method });
      setMode(null);
      notify(
        kind === "delete"
          ? t("master.deleted", { name: t("suppliers.singular") })
          : kind === "restore"
            ? t("master.restored", { name: t("suppliers.singular") })
            : t("master.permanentDeleted", { name: t("suppliers.singular") }),
      );
      await load();
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : t("common.actionFailed"));
    }
  }
  function openProduct() {
    setRelation({
      ...emptyRelation,
      id_produk: String(products[0]?.id_produk ?? ""),
    });
    setError("");
    setMode("product");
  }
  async function addProduct(event: FormEvent) {
    event.preventDefault();
    if (!selected) return;
    setError("");
    try {
      await api(`/suppliers/${selected.id_supplier}/products`, {
        method: "POST",
        body: JSON.stringify({
          ...relation,
          id_produk: Number(relation.id_produk),
          harga_beli:
            relation.harga_beli === "" ? null : Number(relation.harga_beli),
          lead_time_hari: Number(relation.lead_time_hari),
        }),
      });
      setSupplierProducts(
        await api<SupplierProduct[]>(
          `/suppliers/${selected.id_supplier}/products`,
        ),
      );
      setMode("edit");
      notify(t("suppliers.productAdded"));
    } catch (reason) {
      setError(
        reason instanceof Error
          ? reason.message
          : t("common.saveFailed"),
      );
    }
  }
  async function removeProduct() {
    if (!selected || !selectedRelation) return;
    setError("");
    try {
      await api(
        `/suppliers/${selected.id_supplier}/products/${selectedRelation.id_supplier_produk}`,
        { method: "DELETE" },
      );
      setSupplierProducts(
        await api<SupplierProduct[]>(
          `/suppliers/${selected.id_supplier}/products`,
        ),
      );
      setMode("edit");
      notify(t("suppliers.productRemoved"));
    } catch (reason) {
      setError(
        reason instanceof Error
          ? reason.message
          : t("common.deleteFailed"),
      );
    }
  }
  const money = (value: number | null) =>
    value === null
      ? t("suppliers.notSet")
      : new Intl.NumberFormat(locale === "id" ? "id-ID" : "en-GB", {
          style: "currency",
          currency: "IDR",
          maximumFractionDigits: 0,
        }).format(Number(value));
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("suppliers.title")}</h2>
          <p>{t("suppliers.description")}</p>
        </div>
        {canWrite && tab === "active" ? (
          <button
            className="button button-primary button-sm"
            onClick={openCreate}
          >
            <Icon name="plus" /> {t("suppliers.add")}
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
                placeholder={t("suppliers.search")}
                value={query}
                onChange={(event) => setQuery(event.target.value)}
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
          ) : suppliers.length === 0 ? (
            <div className="empty-state">
              <Icon name="inbox" />
              <strong>{t("suppliers.empty")}</strong>
              <span>{t("suppliers.emptyHint")}</span>
            </div>
          ) : tab === "active" ? (
            <table className="data-table">
              <thead>
                <tr>
                  <th>{t("suppliers.singular")}</th>
                  <th>{t("suppliers.phone")}</th>
                  <th>{t("common.email")}</th>
                  <th>{t("suppliers.address")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {suppliers.map((item) => (
                  <tr key={item.id_supplier}>
                    <td>
                      <strong className="table-primary">{item.nama}</strong>
                    </td>
                    <td>{item.telepon || "—"}</td>
                    <td>{item.email || "—"}</td>
                    <td>{item.alamat || "—"}</td>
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
                  <th>{t("suppliers.singular")}</th>
                  <th>{t("common.deletedAt")}</th>
                  <th>{t("common.deletedBy")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {suppliers.map((item) => (
                  <tr key={item.id_supplier}>
                    <td>
                      <strong className="table-primary">{item.nama}</strong>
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
                            title={t("common.restore")}
                            onClick={() => {
                              setSelected(item);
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
                              setSelected(item);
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
          title={`${mode === "create" ? t("common.add") : t("common.detail")} ${t("suppliers.singular")}`}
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
                <button className="button button-primary" form="supplier-form">
                  {mode === "create"
                    ? t("common.save")
                    : t("common.saveChanges")}
                </button>
              ) : null}
            </>
          }
        >
          <form id="supplier-form" onSubmit={save}>
            {error ? <div className="error-box">{error}</div> : null}
            <Field label={t("suppliers.name")}>
              <input
                className="input"
                disabled={!canWrite}
                required
                value={form.nama}
                onChange={(event) =>
                  setForm({ ...form, nama: event.target.value })
                }
              />
            </Field>
            <div className="form-grid">
              <Field label={t("suppliers.phone")}>
                <input
                  className="input"
                  disabled={!canWrite}
                  value={form.telepon}
                  onChange={(event) =>
                    setForm({ ...form, telepon: event.target.value })
                  }
                />
              </Field>
              <Field label={t("common.email")}>
                <input
                  className="input"
                  disabled={!canWrite}
                  type="email"
                  value={form.email}
                  onChange={(event) =>
                    setForm({ ...form, email: event.target.value })
                  }
                />
              </Field>
            </div>
            <Field label={t("suppliers.address")}>
              <textarea
                className="input textarea"
                disabled={!canWrite}
                value={form.alamat}
                onChange={(event) =>
                  setForm({ ...form, alamat: event.target.value })
                }
              />
            </Field>
            {mode === "edit" ? (
              <div className="supplier-product-list">
                <h4>{t("suppliers.products")}</h4>
                {supplierProducts.length ? (
                  supplierProducts.map((item) => (
                    <div key={item.id_supplier_produk}>
                      <div>
                        <strong>{item.nama_produk}</strong>
                        <span>
                          {item.kode_produk} · {money(item.harga_beli)}/
                          {item.satuan} · {item.lead_time_hari} hari
                          {item.is_supplier_utama
                            ? ` · ${t("suppliers.primary")}`
                            : ""}
                        </span>
                      </div>
                      {canWrite ? (
                        <button
                          type="button"
                          className="icon-button danger-icon"
                          title={t("common.delete")}
                          onClick={() => {
                            setSelectedRelation(item);
                            setMode("delete-product");
                          }}
                        >
                          <Icon name="trash" />
                        </button>
                      ) : null}
                    </div>
                  ))
                ) : (
                  <p>{t("suppliers.noProducts")}</p>
                )}
                {canWrite ? (
                  <button
                    type="button"
                    className="button button-ghost button-sm"
                    onClick={openProduct}
                  >
                    <Icon name="plus" /> {t("suppliers.addProduct")}
                  </button>
                ) : null}
              </div>
            ) : null}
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
          label={t("common.confirm")}
          error={error}
        />
      ) : null}
      {mode === "confirm-delete" && selected ? (
        <Confirm
          title={t("confirm.deleteTitle")}
          body={t("confirm.deleteBody")}
          name={selected.nama}
          cancel={() => setMode("edit")}
          action={() => resourceAction("delete")}
          label={t("common.delete")}
          danger
          error={error}
        />
      ) : null}
      {mode === "confirm-restore" && selected ? (
        <Confirm
          title={t("confirm.restoreTitle")}
          body={t("confirm.restoreBody")}
          name={selected.nama}
          cancel={() => setMode(null)}
          action={() => resourceAction("restore")}
          label={t("common.restore")}
          error={error}
        />
      ) : null}
      {mode === "confirm-permanent" && selected ? (
        <Confirm
          title={t("confirm.permanentTitle")}
          body={t("confirm.permanentBody")}
          name={selected.nama}
          cancel={() => setMode(null)}
          action={() => resourceAction("permanent")}
          label={t("common.deletePermanently")}
          danger
          error={error}
        />
      ) : null}
      {mode === "product" && selected ? (
        <Modal
          title={t("suppliers.addProduct")}
          subtitle={selected.nama}
          onClose={() => setMode("edit")}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode("edit")}
              >
                {t("common.cancel")}
              </button>
              <button
                className="button button-primary"
                form="supplier-product-form"
              >
                {t("common.add")}
              </button>
            </>
          }
        >
          <form id="supplier-product-form" onSubmit={addProduct}>
            {error ? <div className="error-box">{error}</div> : null}
            <Field label={t("nav.products")}>
              <select
                className="input"
                required
                value={relation.id_produk}
                onChange={(event) =>
                  setRelation({ ...relation, id_produk: event.target.value })
                }
              >
                {products.map((item) => (
                  <option value={item.id_produk} key={item.id_produk}>
                    {item.kode_produk} · {item.nama_produk}
                  </option>
                ))}
              </select>
            </Field>
            <div className="form-grid">
              <Field label={t("suppliers.price")}>
                <input
                  className="input"
                  type="number"
                  min="0"
                  step="0.01"
                  value={relation.harga_beli}
                  onChange={(event) =>
                    setRelation({ ...relation, harga_beli: event.target.value })
                  }
                />
              </Field>
              <Field label={t("suppliers.lead")}>
                <input
                  className="input"
                  type="number"
                  min="0"
                  required
                  value={relation.lead_time_hari}
                  onChange={(event) =>
                    setRelation({
                      ...relation,
                      lead_time_hari: event.target.value,
                    })
                  }
                />
              </Field>
            </div>
            <label className="check-row">
              <input
                type="checkbox"
                checked={relation.is_supplier_utama}
                onChange={(event) =>
                  setRelation({
                    ...relation,
                    is_supplier_utama: event.target.checked,
                  })
                }
              />{" "}
              {t("suppliers.primary")}
            </label>
          </form>
        </Modal>
      ) : null}
      {mode === "delete-product" && selectedRelation ? (
        <Confirm
          title={`${t("common.delete")} ${t("suppliers.products")}?`}
          body={t("confirm.deleteBody")}
          name={selectedRelation.nama_produk}
          cancel={() => setMode("edit")}
          action={removeProduct}
          label={t("common.delete")}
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
  name,
  cancel,
  action,
  label,
  danger,
  error,
}: {
  title: string;
  body: string;
  name: string;
  cancel: () => void;
  action: () => void;
  label: string;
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
            {label}
          </button>
        </>
      }
    >
      <p className="confirm-copy">
        <strong>{name}</strong>
      </p>
      {error ? <div className="error-box">{error}</div> : null}
    </Modal>
  );
}
