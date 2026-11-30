"use client";

import { DatePresets } from "@/components/DatePresets";
import { useListFilters, useLatestRequest } from "@/lib/useListFilters";
import { FilterTools } from "@/components/FilterTools";
import { FormEvent, useEffect, useMemo, useState } from "react";
import { FilterField } from "@/components/FilterField";
import { Icon } from "@/components/Icons";
import { Modal } from "@/components/Modal";
import { Pagination } from "@/components/Pagination";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";
import type { User } from "@/lib/types";

type Sale = {
  id_penjualan: number;
  nomor_penjualan: string;
  tanggal_penjualan: string;
  status: "DRAFT" | "SELESAI" | "DIBATALKAN";
  id_pelanggan: number | null;
  nama_pelanggan: string;
  id_gudang: number;
  nama_gudang: string;
  dibuat_oleh: string;
  jumlah_item: number;
  total: number;
};
type SaleItem = {
  id_detail_penjualan: number;
  id_produk: number;
  kode_produk: string;
  nama_produk: string;
  satuan: string;
  jumlah: number;
  harga_satuan: number;
  subtotal: number;
};
type SaleDetail = Sale & { catatan: string | null; items: SaleItem[] };
type Customer = { id_pelanggan: number; nama: string };
type Warehouse = { id_gudang: number; nama_gudang: string };
type StockProduct = {
  id_produk: number;
  kode_produk: string;
  nama_produk: string;
  satuan: string;
  stok_saat_ini: number;
};
type Page<T> = { items: T[]; total: number; total_pages: number };
type Line = {
  id_produk: string;
  jumlah: string;
  harga_satuan: string;
};
type Mode =
  | "create"
  | "form"
  | "confirm-edit"
  | "confirm-complete"
  | "confirm-cancel"
  | null;

const today = () =>
  new Date().toLocaleDateString("en-CA", { timeZone: "Asia/Jakarta" });

export default function SalesPage() {
  const { t, locale, formatDate, formatNumber } = useI18n();
  const [rows, setRows] = useState<Sale[]>([]);
  const [customers, setCustomers] = useState<Customer[]>([]);
  const [warehouses, setWarehouses] = useState<Warehouse[]>([]);
  const [stockProducts, setStockProducts] = useState<StockProduct[]>([]);
  const [permissions, setPermissions] = useState<Set<string>>(new Set());
  const [admin, setAdmin] = useState(false);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [toast, setToast] = useState("");
  const filters = useListFilters({ query: "", status: "", customerFilter: "", warehouseFilter: "", dateFrom: "", dateTo: "", page: 1, pageSize: 10, sort: "" });
  const [sort] = filters.field("sort");
  const [query, setQuery] = filters.field("query");
  const [status, setStatus] = filters.field("status");
  const [customerFilter, setCustomerFilter] = filters.field("customerFilter");
  const [warehouseFilter, setWarehouseFilter] = filters.field("warehouseFilter");
  const [dateFrom, setDateFrom] = filters.field("dateFrom");
  const [dateTo, setDateTo] = filters.field("dateTo");
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const [pages, setPages] = useState(0);
  const [total, setTotal] = useState(0);
  const [mode, setMode] = useState<Mode>(null);
  const [selected, setSelected] = useState<SaleDetail | null>(null);
  const [form, setForm] = useState({
    id_pelanggan: "",
    id_gudang: "",
    tanggal_penjualan: today(),
    catatan: "",
  });
  const [lines, setLines] = useState<Line[]>([]);

  const can = (code: string) => admin || permissions.has(code);
  const money = (value: number) =>
    new Intl.NumberFormat(locale === "id" ? "id-ID" : "en-US", {
      style: "currency",
      currency: "IDR",
      maximumFractionDigits: 0,
    }).format(value);
  const grandTotal = useMemo(
    () =>
      lines.reduce(
        (sum, line) =>
          sum + Number(line.jumlah || 0) * Number(line.harga_satuan || 0),
        0,
      ),
    [lines],
  );

  const latestRequest = useLatestRequest(JSON.stringify(filters.values));

  async function load() {
    if (!filters.ready || (dateFrom && dateTo && dateFrom > dateTo)) { setLoading(false); return; }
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
      if (status) params.set("status", status);
      if (customerFilter) params.set("customer_id", customerFilter);
      if (warehouseFilter) params.set("warehouse_id", warehouseFilter);
      if (dateFrom) params.set("date_from", dateFrom);
      if (dateTo) params.set("date_to", dateTo);
      const result = await api<Page<Sale>>(`/sales?${params}`, { signal: request.signal });
      if (!request.current()) return;
      setRows(result.items);
      if (!request.current()) return;
      setTotal(result.total);
      if (!request.current()) return;
      setPages(result.total_pages);
    } catch (reason) {
      if (!request.current()) return;
      setError(reason instanceof Error ? reason.message : t("sales.loadError"));
    } finally {
      if (!request.current()) return;
      setLoading(false);
    }
  }
  useEffect(() => {
    Promise.all([
      api<Page<Customer>>("/customers?page=1&page_size=100"),
      api<Warehouse[]>("/warehouses"),
      api<User>("/auth/me"),
    ])
      .then(([customerData, warehouseData, user]) => {
        setCustomers(customerData.items);
        setWarehouses(warehouseData);
        setAdmin(user.is_superadmin);
        setPermissions(new Set(user.role.permissions.map((item) => item.kode)));
      })
      .catch((reason) =>
        setError(
          reason instanceof Error ? reason.message : t("sales.loadError"),
        ),
      );
  }, [t]);
  useEffect(() => {
    const timer = window.setTimeout(load, 300);
    return () => window.clearTimeout(timer);
  }, [
    page,
    pageSize,
    query,
    status,
    customerFilter,
    warehouseFilter,
    dateFrom,
    dateTo,
  , filters.ready, sort]); // eslint-disable-line react-hooks/exhaustive-deps

  async function loadStock(warehouseId: string) {
    if (!warehouseId) {
      setStockProducts([]);
      return;
    }
    const data = await api<StockProduct[]>(
      `/sales/stock-options?warehouse_id=${warehouseId}`,
    );
    setStockProducts(data);
  }
  function notify(message: string) {
    setToast(message);
    window.setTimeout(() => setToast(""), 3200);
  }
  async function openCreate() {
    const warehouseId = String(warehouses[0]?.id_gudang ?? "");
    setSelected(null);
    setError("");
    setForm({
      id_pelanggan: "",
      id_gudang: warehouseId,
      tanggal_penjualan: today(),
      catatan: "",
    });
    setLines([]);
    await loadStock(warehouseId);
    setMode("create");
  }
  async function openDetail(item: Sale) {
    setError("");
    try {
      const detail = await api<SaleDetail>(`/sales/${item.id_penjualan}`);
      const warehouseId = String(detail.id_gudang);
      await loadStock(warehouseId);
      setSelected(detail);
      setForm({
        id_pelanggan: detail.id_pelanggan ? String(detail.id_pelanggan) : "",
        id_gudang: warehouseId,
        tanggal_penjualan: detail.tanggal_penjualan.slice(0, 10),
        catatan: detail.catatan ?? "",
      });
      setLines(
        detail.items.map((item) => ({
          id_produk: String(item.id_produk),
          jumlah: String(item.jumlah),
          harga_satuan: String(item.harga_satuan),
        })),
      );
      setMode("form");
    } catch (reason) {
      notify(reason instanceof Error ? reason.message : t("sales.loadError"));
    }
  }
  function addLine() {
    const product = stockProducts.find(
      (item) =>
        !lines.some((line) => line.id_produk === String(item.id_produk)),
    );
    if (!product) return;
    setLines((current) => [
      ...current,
      { id_produk: String(product.id_produk), jumlah: "1", harga_satuan: "0" },
    ]);
  }
  function updateLine(index: number, values: Partial<Line>) {
    setLines((current) =>
      current.map((line, lineIndex) =>
        lineIndex === index ? { ...line, ...values } : line,
      ),
    );
  }
  function payload() {
    return {
      id_pelanggan: form.id_pelanggan ? Number(form.id_pelanggan) : null,
      id_gudang: Number(form.id_gudang),
      tanggal_penjualan: form.tanggal_penjualan,
      catatan: form.catatan || null,
      items: lines.map((line) => ({
        id_produk: Number(line.id_produk),
        jumlah: Number(line.jumlah),
        harga_satuan: Number(line.harga_satuan),
      })),
    };
  }
  async function submit(event: FormEvent) {
    event.preventDefault();
    if (!lines.length) {
      setError(t("sales.itemRequired"));
      return;
    }
    if (mode === "form" && selected) {
      setMode("confirm-edit");
      return;
    }
    setError("");
    try {
      const result = await api<{ nomor_penjualan: string }>("/sales", {
        method: "POST",
        body: JSON.stringify(payload()),
      });
      setMode(null);
      notify(t("sales.created", { number: result.nomor_penjualan }));
      await load();
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : t("sales.saveError"));
    }
  }
  async function update() {
    if (!selected) return;
    setError("");
    try {
      await api(`/sales/${selected.id_penjualan}`, {
        method: "PUT",
        body: JSON.stringify(payload()),
      });
      setMode(null);
      notify(t("sales.updated"));
      await load();
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : t("sales.saveError"));
    }
  }
  async function changeStatus(action: "complete" | "cancel") {
    if (!selected) return;
    setError("");
    try {
      await api(`/sales/${selected.id_penjualan}/${action}`, {
        method: "POST",
      });
      setMode(null);
      notify(
        action === "complete" ? t("sales.completed") : t("sales.cancelled"),
      );
      await load();
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : t("sales.saveError"));
    }
  }

  const editable =
    (mode === "create" || selected?.status === "DRAFT") &&
    (mode === "create" ? can("sales.create") : can("sales.update"));

  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("sales.title")}</h2>
          <p>{t("sales.description")}</p>
        </div>
        {can("sales.create") ? (
          <button
            className="button button-primary button-sm"
            onClick={openCreate}
          >
            <Icon name="plus" /> {t("sales.add")}
          </button>
        ) : null}
      </div>
      <section className="panel">
        <div className="sales-filters">
          <FilterField label={t("common.search")} className="filter-search">
            <div className="search-box">
              <Icon name="search" />
              <input
                className="input"
                value={query}
                placeholder={t("sales.search")}
                onChange={(event) => setQuery(event.target.value)}
              />
            </div>
          </FilterField>
          <FilterField label={t("common.status")}>
            <select
              className="input"
              value={status}
              onChange={(event) => setStatus(event.target.value)}
            >
              <option value="">{t("sales.allStatuses")}</option>
              <option value="DRAFT">{t("status.draft")}</option>
              <option value="SELESAI">{t("status.completed")}</option>
              <option value="DIBATALKAN">{t("status.cancelled")}</option>
            </select>
          </FilterField>
          <FilterField label={t("sales.customer")}>
            <select
              className="input"
              value={customerFilter}
              onChange={(event) => setCustomerFilter(event.target.value)}
            >
              <option value="">{t("sales.allCustomers")}</option>
              {customers.map((item) => (
                <option key={item.id_pelanggan} value={item.id_pelanggan}>
                  {item.nama}
                </option>
              ))}
            </select>
          </FilterField>
          <FilterField label={t("inventory.warehouse")}>
            <select
              className="input"
              value={warehouseFilter}
              onChange={(event) => setWarehouseFilter(event.target.value)}
            >
              <option value="">{t("inventory.allWarehouses")}</option>
              {warehouses.map((item) => (
                <option key={item.id_gudang} value={item.id_gudang}>
                  {item.nama_gudang}
                </option>
              ))}
            </select>
          </FilterField>
          <FilterField label={t("movements.startDate")}>
            <input
              className="input"
              type="date"
              max={dateTo || undefined}
                value={dateFrom}
              onChange={(event) => setDateFrom(event.target.value)}
            />
          </FilterField>
          <FilterField label={t("movements.endDate")}>
            <input
              className="input"
              type="date"
              min={dateFrom || undefined}
                value={dateTo}
              onChange={(event) => setDateTo(event.target.value)}
            />
          </FilterField>
        </div>
        <DatePresets onChange={(from, to) => { setDateFrom(from); setDateTo(to); }} />
        <FilterTools filters={filters} displayValues={{ customerFilter: customers.find((item) => String(item.id_pelanggan) === customerFilter)?.nama, warehouseFilter: warehouses.find((item) => String(item.id_gudang) === warehouseFilter)?.nama_gudang }} sortOptions={[{ value: "date_desc", label: t("filters.newest") }, { value: "date_asc", label: t("filters.oldest") }, { value: "total_desc", label: t("filters.totalDesc") }]} />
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
                  <th>{t("sales.number")}</th>
                  <th>{t("sales.date")}</th>
                  <th>{t("sales.customer")}</th>
                  <th>{t("inventory.warehouse")}</th>
                  <th>{t("sales.items")}</th>
                  <th>{t("common.total")}</th>
                  <th>{t("common.status")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((item) => (
                  <tr key={item.id_penjualan}>
                    <td className="purchase-number">{item.nomor_penjualan}</td>
                    <td className="mono">
                      {formatDate(item.tanggal_penjualan, {
                        dateStyle: "medium",
                      })}
                    </td>
                    <td>{item.nama_pelanggan}</td>
                    <td>{item.nama_gudang}</td>
                    <td>{formatNumber(Number(item.jumlah_item))}</td>
                    <td className="mono">{money(Number(item.total))}</td>
                    <td>
                      <SaleStatus status={item.status} t={t} />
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
            <div className="empty-state">
              <Icon name="receipt" />
              <strong>{t("sales.empty")}</strong>
              <span>{t("sales.emptyHint")}</span>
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

      {(mode === "create" || mode === "form") &&
      (mode === "create" || selected) ? (
        <Modal
          wide
          title={mode === "create" ? t("sales.add") : selected!.nomor_penjualan}
          subtitle={t("sales.formSubtitle")}
          onClose={() => setMode(null)}
          actions={
            <>
              {mode === "form" &&
              selected?.status === "DRAFT" &&
              can("sales.cancel") ? (
                <button
                  className="button button-danger"
                  onClick={() => setMode("confirm-cancel")}
                >
                  <Icon name="trash" /> {t("sales.cancelSale")}
                </button>
              ) : null}
              <span className="modal-action-spacer" />
              <button
                className="button button-ghost"
                onClick={() => setMode(null)}
              >
                {t("common.cancel")}
              </button>
              {mode === "form" &&
              selected?.status === "DRAFT" &&
              can("sales.complete") ? (
                <button
                  className="button button-ghost"
                  onClick={() => setMode("confirm-complete")}
                >
                  <Icon name="check" /> {t("sales.complete")}
                </button>
              ) : null}
              {editable ? (
                <button className="button button-primary" form="sale-form">
                  <Icon name="check" /> {t("common.save")}
                </button>
              ) : null}
            </>
          }
        >
          <form id="sale-form" onSubmit={submit}>
            {error ? <div className="error-box">{error}</div> : null}
            <div className="purchase-header-grid">
              <Field label={t("sales.customer")}>
                <select
                  className="input"
                  disabled={!editable}
                  value={form.id_pelanggan}
                  onChange={(event) =>
                    setForm({ ...form, id_pelanggan: event.target.value })
                  }
                >
                  <option value="">{t("sales.generalCustomer")}</option>
                  {customers.map((item) => (
                    <option key={item.id_pelanggan} value={item.id_pelanggan}>
                      {item.nama}
                    </option>
                  ))}
                </select>
              </Field>
              <Field label={t("inventory.warehouse")}>
                <select
                  className="input"
                  required
                  disabled={!editable}
                  value={form.id_gudang}
                  onChange={async (event) => {
                    const value = event.target.value;
                    setForm({ ...form, id_gudang: value });
                    setLines([]);
                    await loadStock(value);
                  }}
                >
                  <option value="" disabled>
                    {t("sales.selectWarehouse")}
                  </option>
                  {warehouses.map((item) => (
                    <option key={item.id_gudang} value={item.id_gudang}>
                      {item.nama_gudang}
                    </option>
                  ))}
                </select>
              </Field>
              <Field label={t("sales.date")}>
                <input
                  className="input"
                  type="date"
                  required
                  disabled={!editable}
                  value={form.tanggal_penjualan}
                  onChange={(event) =>
                    setForm({ ...form, tanggal_penjualan: event.target.value })
                  }
                />
              </Field>
              <Field label={t("movements.notes")}>
                <input
                  className="input"
                  disabled={!editable}
                  value={form.catatan}
                  placeholder={t("sales.optional")}
                  onChange={(event) =>
                    setForm({ ...form, catatan: event.target.value })
                  }
                />
              </Field>
            </div>
            <div className="purchase-items-head">
              <div>
                <h4>{t("sales.saleItems")}</h4>
                <p>{t("sales.realStockNote")}</p>
              </div>
              {editable ? (
                <button
                  className="button button-ghost button-sm"
                  type="button"
                  onClick={addLine}
                >
                  <Icon name="plus" /> {t("sales.addItem")}
                </button>
              ) : null}
            </div>
            <div className="purchase-lines">
              {lines.length ? (
                lines.map((line, index) => {
                  const product = stockProducts.find(
                    (item) => String(item.id_produk) === line.id_produk,
                  );
                  return (
                    <div
                      className="sale-line"
                      key={`${line.id_produk}-${index}`}
                    >
                      <Field label={t("inventory.product")}>
                        <select
                          className="input"
                          disabled={!editable}
                          value={line.id_produk}
                          onChange={(event) =>
                            updateLine(index, { id_produk: event.target.value })
                          }
                        >
                          {stockProducts.map((item) => (
                            <option
                              key={item.id_produk}
                              value={item.id_produk}
                              disabled={lines.some(
                                (other, otherIndex) =>
                                  otherIndex !== index &&
                                  other.id_produk === String(item.id_produk),
                              )}
                            >
                              {item.kode_produk} · {item.nama_produk}
                            </option>
                          ))}
                        </select>
                      </Field>
                      <div className="stock-available">
                        <span>{t("sales.availableStock")}</span>
                        <strong>
                          {formatNumber(Number(product?.stok_saat_ini ?? 0))}{" "}
                          {product?.satuan ?? ""}
                        </strong>
                      </div>
                      <Field
                        label={`${t("sales.quantity")} (${product?.satuan ?? "-"})`}
                      >
                        <input
                          className="input"
                          type="number"
                          min="0.01"
                          step="0.01"
                          required
                          disabled={!editable}
                          value={line.jumlah}
                          onChange={(event) =>
                            updateLine(index, { jumlah: event.target.value })
                          }
                        />
                      </Field>
                      <Field label={t("sales.price")}>
                        <input
                          className="input"
                          type="number"
                          min="0"
                          step="0.01"
                          required
                          disabled={!editable}
                          value={line.harga_satuan}
                          onChange={(event) =>
                            updateLine(index, {
                              harga_satuan: event.target.value,
                            })
                          }
                        />
                      </Field>
                      <div className="line-subtotal">
                        <span>{t("sales.subtotal")}</span>
                        <strong>
                          {money(
                            Number(line.jumlah || 0) *
                              Number(line.harga_satuan || 0),
                          )}
                        </strong>
                      </div>
                      {editable ? (
                        <button
                          className="icon-button danger-icon"
                          type="button"
                          title={t("sales.removeItem")}
                          onClick={() =>
                            setLines((current) =>
                              current.filter(
                                (_, lineIndex) => lineIndex !== index,
                              ),
                            )
                          }
                        >
                          <Icon name="trash" />
                        </button>
                      ) : null}
                    </div>
                  );
                })
              ) : (
                <div className="items-empty">{t("sales.noItems")}</div>
              )}
            </div>
            <div className="purchase-total">
              <span>{t("sales.total")}</span>
              <strong>{money(grandTotal)}</strong>
            </div>
            {mode === "form" && selected ? (
              <div className="sale-form-meta">
                <SaleStatus status={selected.status} t={t} />
                <span>
                  {t("sales.createdBy", { user: selected.dibuat_oleh })}
                </span>
              </div>
            ) : null}
          </form>
        </Modal>
      ) : null}

      {(mode === "confirm-edit" ||
        mode === "confirm-complete" ||
        mode === "confirm-cancel") &&
      selected ? (
        <Modal
          title={
            mode === "confirm-edit"
              ? t("confirm.editTitle")
              : mode === "confirm-complete"
                ? t("sales.completeTitle")
                : t("sales.cancelTitle")
          }
          subtitle={selected.nomor_penjualan}
          onClose={() => setMode("form")}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode("form")}
              >
                {t("common.cancel")}
              </button>
              <button
                className={`button ${mode === "confirm-cancel" ? "button-danger" : "button-primary"}`}
                onClick={() => {
                  if (mode === "confirm-edit") void update();
                  else
                    void changeStatus(
                      mode === "confirm-complete" ? "complete" : "cancel",
                    );
                }}
              >
                {mode === "confirm-edit"
                  ? t("common.saveChanges")
                  : mode === "confirm-complete"
                    ? t("sales.complete")
                    : t("sales.cancelSale")}
              </button>
            </>
          }
        >
          <p className="confirm-copy">
            {mode === "confirm-edit"
              ? t("confirm.editBody")
              : mode === "confirm-complete"
                ? t("sales.completeBody")
                : t("sales.cancelBody")}
          </p>
          {error ? <div className="error-box">{error}</div> : null}
        </Modal>
      ) : null}
      {toast ? <div className="toast">{toast}</div> : null}
    </>
  );
}

function SaleStatus({
  status,
  t,
}: {
  status: Sale["status"];
  t: (key: string) => string;
}) {
  const tone =
    status === "SELESAI" ? "" : status === "DRAFT" ? "amber" : "inactive";
  const key =
    status === "SELESAI"
      ? "status.completed"
      : status === "DRAFT"
        ? "status.draft"
        : "status.cancelled";
  return <span className={`badge ${tone}`}>{t(key)}</span>;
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
