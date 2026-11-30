"use client";

import { useListFilters, useLatestRequest } from "@/lib/useListFilters";
import { FilterTools } from "@/components/FilterTools";
import { FormEvent, useEffect, useRef, useState } from "react";
import { Icon } from "@/components/Icons";
import { Modal } from "@/components/Modal";
import { FilterField } from "@/components/FilterField";
import { Pagination } from "@/components/Pagination";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";
import type { User } from "@/lib/types";

type PurchaseSummary = {
  id_pembelian: number;
  nomor_pembelian: string;
  tanggal_pembelian: string;
  status: string;
  id_supplier: number;
  nama_supplier: string;
  id_gudang: number;
  nama_gudang: string;
  dibuat_oleh: string;
  jumlah_item: number;
  total: number;
};
type PurchaseItem = {
  id_detail_pembelian: number;
  id_produk: number;
  kode_produk: string;
  nama_produk: string;
  satuan: string;
  jumlah: number;
  harga_satuan: number;
  subtotal: number;
  jumlah_diterima: number;
  sisa: number;
};
type ReceiptBrief = {
  id_penerimaan: number;
  nomor_penerimaan: string;
  tanggal_penerimaan: string;
  total_diterima: number;
};
type PurchaseDetail = PurchaseSummary & {
  catatan: string | null;
  items: PurchaseItem[];
  receipts: ReceiptBrief[];
};
type Supplier = { id_supplier: number; nama: string };
type Warehouse = { id_gudang: number; nama_gudang: string };
type SupplierProduct = {
  id_produk: number;
  kode_produk: string;
  nama_produk: string;
  harga_beli: number | null;
  satuan: string;
};
type Page<T> = { items: T[]; total: number; total_pages: number };
type Line = {
  id_produk: string;
  jumlah: string;
  harga_satuan: string;
  satuan: string;
  nama_produk: string;
};
type Mode =
  | "detail"
  | "create"
  | "edit"
  | "confirm-edit"
  | "submit"
  | "cancel"
  | "receive"
  | null;
const today = () =>
  new Date().toLocaleDateString("en-CA", { timeZone: "Asia/Jakarta" });
export default function PurchasesPage() {
  const { t, locale, formatDate, formatNumber } = useI18n();
  const money = (value: number) =>
    new Intl.NumberFormat(locale === "id" ? "id-ID" : "en-GB", {
      style: "currency",
      currency: "IDR",
      maximumFractionDigits: 0,
    }).format(Number(value));
  const dateText = (value: string) =>
    formatDate(value, { dateStyle: "medium" });
  const [rows, setRows] = useState<PurchaseSummary[]>([]);
  const [suppliers, setSuppliers] = useState<Supplier[]>([]);
  const [warehouses, setWarehouses] = useState<Warehouse[]>([]);
  const [supplierProducts, setSupplierProducts] = useState<SupplierProduct[]>(
    [],
  );
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [toast, setToast] = useState("");
  const [permissions, setPermissions] = useState<Set<string>>(new Set());
  const filters = useListFilters({ query: "", status: "", supplierFilter: "", warehouseFilter: "", page: 1, pageSize: 10, sort: "" });
  const [sort] = filters.field("sort");
  const [query, setQuery] = filters.field("query");
  const [status, setStatus] = filters.field("status");
  const [supplierFilter, setSupplierFilter] = filters.field("supplierFilter");
  const [warehouseFilter, setWarehouseFilter] = filters.field("warehouseFilter");
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const [pages, setPages] = useState(0);
  const [total, setTotal] = useState(0);
  const [selected, setSelected] = useState<PurchaseDetail | null>(null);
  const [mode, setMode] = useState<Mode>(null);
  const [form, setForm] = useState({
    id_supplier: "",
    id_gudang: "",
    tanggal_pembelian: today(),
    catatan: "",
  });
  const [lines, setLines] = useState<Line[]>([]);
  const [receiptDate, setReceiptDate] = useState(today());
  const [receiptNote, setReceiptNote] = useState("");
  const [receiptQty, setReceiptQty] = useState<Record<number, string>>({});
  const openedFromLink = useRef(false);
  const can = (code: string) => permissions.has("*") || permissions.has(code);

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
      if (status) params.set("status", status);
      if (supplierFilter) params.set("supplier_id", supplierFilter);
      if (warehouseFilter) params.set("warehouse_id", warehouseFilter);
      const result = await api<Page<PurchaseSummary>>(`/purchases?${params}`, { signal: request.signal });
      if (!request.current()) return;
      setRows(result.items);
      if (!request.current()) return;
      setTotal(result.total);
      if (!request.current()) return;
      setPages(result.total_pages);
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
      api<Page<Supplier>>("/suppliers?page_size=100"),
      api<Warehouse[]>("/warehouses"),
      api<User>("/auth/me"),
    ])
      .then(([supplierData, warehouseData, user]) => {
        setSuppliers(supplierData.items);
        setWarehouses(warehouseData);
        setPermissions(
          user.is_superadmin
            ? new Set(["*"])
            : new Set(
                user.role.permissions.map((permission) => permission.kode),
              ),
        );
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
  }, [page, pageSize, query, status, supplierFilter, warehouseFilter, filters.ready, sort]); // eslint-disable-line react-hooks/exhaustive-deps
  function notify(message: string) {
    setToast(message);
    window.setTimeout(() => setToast(""), 3000);
  }
  async function productsForSupplier(supplierId: number) {
    const result = await api<SupplierProduct[]>(
      `/suppliers/${supplierId}/products`,
    );
    setSupplierProducts(result);
    return result;
  }
  async function detail(itemId: number) {
    return api<PurchaseDetail>(`/purchases/${itemId}`);
  }
  async function openDetail(itemId: number) {
    setError("");
    try {
      const item = await detail(itemId);
      if (item.status === "DRAFT" && can("purchases.update")) {
        await openEdit(itemId);
        return;
      }
      setSelected(item);
      setMode("detail");
    } catch (reason) {
      notify(reason instanceof Error ? reason.message : t("common.loadFailed"));
    }
  }
  useEffect(() => {
    if (openedFromLink.current || !permissions.size) return;
    const itemId = Number(
      new URLSearchParams(window.location.search).get("open"),
    );
    if (!Number.isInteger(itemId) || itemId <= 0) return;
    openedFromLink.current = true;
    void openDetail(itemId);
  }, [permissions]); // eslint-disable-line react-hooks/exhaustive-deps
  async function openCreate() {
    const supplierId = suppliers[0]?.id_supplier ?? 0;
    setSelected(null);
    setError("");
    setForm({
      id_supplier: String(supplierId || ""),
      id_gudang: String(warehouses[0]?.id_gudang ?? ""),
      tanggal_pembelian: today(),
      catatan: "",
    });
    setLines([]);
    if (supplierId) await productsForSupplier(supplierId);
    setMode("create");
  }
  async function openEdit(itemId: number) {
    setError("");
    try {
      const item = await detail(itemId);
      setSelected(item);
      await productsForSupplier(item.id_supplier);
      setForm({
        id_supplier: String(item.id_supplier),
        id_gudang: String(item.id_gudang),
        tanggal_pembelian: item.tanggal_pembelian.slice(0, 10),
        catatan: item.catatan ?? "",
      });
      setLines(
        item.items.map((line) => ({
          id_produk: String(line.id_produk),
          jumlah: String(line.jumlah),
          harga_satuan: String(line.harga_satuan),
          satuan: line.satuan,
          nama_produk: line.nama_produk,
        })),
      );
      setMode("edit");
    } catch (reason) {
      notify(
        reason instanceof Error ? reason.message : t("common.loadFailed"),
      );
    }
  }
  async function changeSupplier(value: string) {
    setForm((current) => ({ ...current, id_supplier: value }));
    setLines([]);
    if (value) await productsForSupplier(Number(value));
  }
  function addLine() {
    const used = new Set(lines.map((line) => Number(line.id_produk)));
    const product = supplierProducts.find((item) => !used.has(item.id_produk));
    if (!product) {
      notify(
        supplierProducts.length
          ? t("purchases.allSupplierProductsAdded")
          : t("purchases.supplierHasNoProducts"),
      );
      return;
    }
    setLines((current) => [
      ...current,
      {
        id_produk: String(product.id_produk),
        jumlah: "1",
        harga_satuan: String(product.harga_beli ?? 0),
        satuan: product.satuan,
        nama_produk: product.nama_produk,
      },
    ]);
  }
  function updateLine(index: number, values: Partial<Line>) {
    setLines((current) =>
      current.map((line, lineIndex) =>
        lineIndex === index ? { ...line, ...values } : line,
      ),
    );
  }
  function selectProduct(index: number, productId: string) {
    const product = supplierProducts.find(
      (item) => item.id_produk === Number(productId),
    );
    if (!product) return;
    updateLine(index, {
      id_produk: productId,
      harga_satuan: String(product.harga_beli ?? 0),
      satuan: product.satuan,
      nama_produk: product.nama_produk,
    });
  }
  function purchasePayload() {
    return {
      ...form,
      id_supplier: Number(form.id_supplier),
      id_gudang: Number(form.id_gudang),
      items: lines.map((line) => ({
        id_produk: Number(line.id_produk),
        jumlah: Number(line.jumlah),
        harga_satuan: Number(line.harga_satuan),
      })),
    };
  }
  async function save(event: FormEvent) {
    event.preventDefault();
    setError("");
    if (!lines.length) {
      setError(t("purchases.minimumOneItem"));
      return;
    }
    if (mode === "edit") {
      setMode("confirm-edit");
      return;
    }
    try {
      const result = await api<{ nomor_pembelian?: string }>("/purchases", {
        method: "POST",
        body: JSON.stringify(purchasePayload()),
      });
      setMode(null);
      notify(t("purchases.created", { number: result.nomor_pembelian ?? "" }));
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.saveFailed"),
      );
    }
  }
  async function updatePurchase() {
    if (!selected) return;
    setError("");
    try {
      await api(`/purchases/${selected.id_pembelian}`, {
        method: "PUT",
        body: JSON.stringify(purchasePayload()),
      });
      setMode(null);
      notify(t("purchases.updated"));
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.saveFailed"),
      );
    }
  }
  async function openAction(
    itemId: number,
    nextMode: "submit" | "cancel" | "receive",
  ) {
    setError("");
    try {
      const item = await detail(itemId);
      setSelected(item);
      if (nextMode === "receive") {
        setReceiptDate(today());
        setReceiptNote("");
        setReceiptQty(
          Object.fromEntries(
            item.items
              .filter((line) => Number(line.sisa) > 0)
              .map((line) => [line.id_detail_pembelian, "0"]),
          ),
        );
      }
      setMode(nextMode);
    } catch (reason) {
      notify(
        reason instanceof Error ? reason.message : t("common.loadFailed"),
      );
    }
  }
  async function changeStatus(action: "submit" | "cancel") {
    if (!selected) return;
    setError("");
    try {
      const result = await api<{ message: string }>(
        `/purchases/${selected.id_pembelian}/${action}`,
        { method: "POST" },
      );
      setMode(null);
      notify(result.message);
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error
          ? reason.message
          : t("common.actionFailed"),
      );
    }
  }
  async function receive(event: FormEvent) {
    event.preventDefault();
    if (!selected) return;
    const items = Object.entries(receiptQty)
      .filter(([, quantity]) => Number(quantity) > 0)
      .map(([id, quantity]) => ({
        id_detail_pembelian: Number(id),
        jumlah_diterima: Number(quantity),
      }));
    if (!items.length) {
      setError(t("purchases.minimumReceipt"));
      return;
    }
    setError("");
    try {
      const result = await api<{
        nomor_penerimaan: string;
        purchase_status: string;
      }>("/receipts", {
        method: "POST",
        body: JSON.stringify({
          id_pembelian: selected.id_pembelian,
          tanggal_penerimaan: receiptDate,
          catatan: receiptNote,
          items,
        }),
      });
      setMode(null);
      notify(
        t("purchases.receiptSaved", { number: result.nomor_penerimaan, status: result.purchase_status }),
      );
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.saveFailed"),
      );
    }
  }
  const grandTotal = lines.reduce(
    (sum, line) =>
      sum + Number(line.jumlah || 0) * Number(line.harga_satuan || 0),
    0,
  );
  if (mode === "confirm-edit" && selected)
    return (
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
            <button className="button button-primary" onClick={updatePurchase}>
              {t("common.confirm")}
            </button>
          </>
        }
      >
        <p className="confirm-copy">
          <strong>{selected.nomor_pembelian}</strong>
        </p>
        {error ? <div className="error-box">{error}</div> : null}
      </Modal>
    );
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("purchases.title")}</h2>
          <p>{t("purchases.description")}</p>
        </div>
        <div className="page-head-actions">
          {can("purchases.create") ? (
            <button
              className="button button-primary button-sm"
              onClick={openCreate}
            >
              <Icon name="plus" /> {t("purchases.create")}
            </button>
          ) : null}
        </div>
      </div>
      <section className="panel">
        <div className="purchase-filters">
          <FilterField label={t("common.search")} className="filter-search">
            <div className="search-box">
              <Icon name="search" />
              <input
                className="input"
                placeholder={t("purchases.search")}
                value={query}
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
              <option value="">{t("inventory.allStatuses")}</option>
              <option value="DRAFT">{t("status.draft")}</option>
              <option value="DIPESAN">{t("status.ordered")}</option>
              <option value="DITERIMA">{t("status.received")}</option>
              <option value="DIBATALKAN">{t("status.cancelled")}</option>
            </select>
          </FilterField>
          <FilterField label={t("suppliers.singular")}>
            <select
              className="input"
              value={supplierFilter}
              onChange={(event) => setSupplierFilter(event.target.value)}
            >
              <option value="">{t("purchases.allSuppliers")}</option>
              {suppliers.map((item) => (
                <option key={item.id_supplier} value={item.id_supplier}>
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
          <span className="badge blue">{total} PO</span>
        </div>
        <FilterTools filters={filters} displayValues={{ supplierFilter: suppliers.find((item) => String(item.id_supplier) === supplierFilter)?.nama, warehouseFilter: warehouses.find((item) => String(item.id_gudang) === warehouseFilter)?.nama_gudang }} sortOptions={[{ value: "date_desc", label: t("filters.newest") }, { value: "date_asc", label: t("filters.oldest") }, { value: "total_desc", label: t("filters.totalDesc") }]} />
        {error && !mode ? (
          <div className="error-box table-error">{error}</div>
        ) : null}
        <div className="table-wrap">
          {loading ? (
            <div className="loading-state">{t("purchases.loading")}</div>
          ) : rows.length === 0 ? (
            <div className="empty-state">
              <Icon name="cart" />
              <strong>{t("purchases.empty")}</strong>
              <span>{t("purchases.emptyHint")}</span>
            </div>
          ) : (
            <table className="data-table">
              <thead>
                <tr>
                  <th>{t("receipts.poNumber")}</th>
                  <th>{t("purchases.date")}</th>
                  <th>{t("suppliers.singular")}</th>
                  <th>{t("inventory.warehouse")}</th>
                  <th>{t("receipts.items")}</th>
                  <th>{t("common.total")}</th>
                  <th>{t("common.status")}</th>
                  <th>{t("purchases.createdBy")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((item) => (
                  <tr key={item.id_pembelian}>
                    <td>
                      <strong className="purchase-number">
                        {item.nomor_pembelian}
                      </strong>
                    </td>
                    <td>{dateText(item.tanggal_pembelian)}</td>
                    <td>{item.nama_supplier}</td>
                    <td>{item.nama_gudang}</td>
                    <td>{item.jumlah_item}</td>
                    <td className="mono">{money(item.total)}</td>
                    <td>
                      <StatusBadge status={item.status} t={t} />
                    </td>
                    <td>{item.dibuat_oleh}</td>
                    <td>
                      <div className="actions">
                        <button
                          className="icon-button"
                          title={t("common.detail")}
                          onClick={() => openDetail(item.id_pembelian)}
                        >
                          <Icon name="eye" />
                        </button>
                        {item.status === "DRAFT" && can("purchases.submit") ? (
                          <button
                            className="icon-button"
                            title={t("purchases.send")}
                            onClick={() =>
                              openAction(item.id_pembelian, "submit")
                            }
                          >
                            <Icon name="send" />
                          </button>
                        ) : null}
                        {item.status === "DIPESAN" && can("receipts.create") ? (
                          <button
                            className="icon-button"
                            title={t("purchases.receive")}
                            onClick={() =>
                              openAction(item.id_pembelian, "receive")
                            }
                          >
                            <Icon name="receipt" />
                          </button>
                        ) : null}
                        {["DRAFT", "DIPESAN"].includes(item.status) &&
                        can("purchases.cancel") ? (
                          <button
                            className="icon-button danger-icon"
                            title={t("purchases.cancel")}
                            onClick={() =>
                              openAction(item.id_pembelian, "cancel")
                            }
                          >
                            <Icon name="close" />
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
          wide
          title={
            mode === "create"
              ? t("purchases.create")
              : t("purchases.editTitle", { number: selected?.nomor_pembelian ?? "" })
          }
          subtitle={t("purchases.autoNumber")}
          onClose={() => setMode(null)}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode(null)}
              >
                {t("common.cancel")}
              </button>
              <button className="button button-primary" form="purchase-form">
                Simpan draft
              </button>
            </>
          }
        >
          <form id="purchase-form" onSubmit={save}>
            {error ? <div className="error-box">{error}</div> : null}
            <div className="purchase-header-grid">
              <Field label="Supplier">
                <select
                  className="input"
                  required
                  value={form.id_supplier}
                  onChange={(event) => changeSupplier(event.target.value)}
                >
                  <option value="" disabled>
                    Pilih supplier
                  </option>
                  {suppliers.map((item) => (
                    <option key={item.id_supplier} value={item.id_supplier}>
                      {item.nama}
                    </option>
                  ))}
                </select>
              </Field>
              <Field label="Gudang tujuan">
                <select
                  className="input"
                  required
                  value={form.id_gudang}
                  onChange={(event) =>
                    setForm({ ...form, id_gudang: event.target.value })
                  }
                >
                  <option value="" disabled>
                    Pilih gudang
                  </option>
                  {warehouses.map((item) => (
                    <option key={item.id_gudang} value={item.id_gudang}>
                      {item.nama_gudang}
                    </option>
                  ))}
                </select>
              </Field>
              <Field label="Tanggal">
                <input
                  className="input"
                  type="date"
                  required
                  value={form.tanggal_pembelian}
                  onChange={(event) =>
                    setForm({ ...form, tanggal_pembelian: event.target.value })
                  }
                />
              </Field>
              <Field label="Catatan">
                <input
                  className="input"
                  value={form.catatan}
                  onChange={(event) =>
                    setForm({ ...form, catatan: event.target.value })
                  }
                  placeholder={t("purchases.optional")}
                />
              </Field>
            </div>
            <div className="purchase-items-head">
              <div>
                <h4>{t("purchases.itemsTitle")}</h4>
                <p>{t("purchases.itemsHint")}</p>
              </div>
              <button
                className="button button-ghost button-sm"
                type="button"
                onClick={addLine}
              >
                <Icon name="plus" /> Tambah item
              </button>
            </div>
            <div className="purchase-lines">
              {lines.length ? (
                lines.map((line, index) => (
                  <div
                    className="purchase-line"
                    key={`${line.id_produk}-${index}`}
                  >
                    <Field label="Produk">
                      <select
                        className="input"
                        value={line.id_produk}
                        onChange={(event) =>
                          selectProduct(index, event.target.value)
                        }
                      >
                        {supplierProducts.map((product) => (
                          <option
                            key={product.id_produk}
                            value={product.id_produk}
                            disabled={lines.some(
                              (other, otherIndex) =>
                                otherIndex !== index &&
                                other.id_produk === String(product.id_produk),
                            )}
                          >
                            {product.kode_produk} · {product.nama_produk}
                          </option>
                        ))}
                      </select>
                    </Field>
                    <Field label={`Jumlah (${line.satuan})`}>
                      <input
                        className="input"
                        type="number"
                        min="0.01"
                        step="0.01"
                        required
                        value={line.jumlah}
                        onChange={(event) =>
                          updateLine(index, { jumlah: event.target.value })
                        }
                      />
                    </Field>
                    <Field label="Harga beli">
                      <input
                        className="input"
                        type="number"
                        min="0"
                        step="0.01"
                        required
                        value={line.harga_satuan}
                        onChange={(event) =>
                          updateLine(index, {
                            harga_satuan: event.target.value,
                          })
                        }
                      />
                    </Field>
                    <div className="line-subtotal">
                      <span>{t("purchases.subtotal")}</span>
                      <strong>
                        {money(
                          Number(line.jumlah || 0) *
                            Number(line.harga_satuan || 0),
                        )}
                      </strong>
                    </div>
                    <button
                      className="icon-button danger-icon"
                      type="button"
                      title={t("purchases.deleteItem")}
                      onClick={() =>
                        setLines((current) =>
                          current.filter((_, lineIndex) => lineIndex !== index),
                        )
                      }
                    >
                      <Icon name="trash" />
                    </button>
                  </div>
                ))
              ) : (
                <div className="items-empty">
                  Pilih supplier lalu tambahkan produk yang ingin dipesan.
                </div>
              )}
            </div>
            <div className="purchase-total">
              <span>{t("purchases.total")}</span>
              <strong>{money(grandTotal)}</strong>
            </div>
          </form>
        </Modal>
      ) : null}
      {mode === "detail" && selected ? (
        <Modal
          wide
          title={selected.nomor_pembelian}
          subtitle={`${dateText(selected.tanggal_pembelian)} · ${selected.nama_supplier}`}
          onClose={() => setMode(null)}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode(null)}
              >
                {t("common.close")}
              </button>
              {selected.status === "DIPESAN" && can("receipts.create") ? (
                <button
                  className="button button-primary"
                  onClick={() => openAction(selected.id_pembelian, "receive")}
                >
                  <Icon name="receipt" /> {t("purchases.receive")}
                </button>
              ) : null}
            </>
          }
        >
          <div className="purchase-detail-top">
            <div>
              <span>{t("common.status").toUpperCase()}</span>
              <StatusBadge status={selected.status} t={t} />
            </div>
            <Detail
              label={t("purchases.targetWarehouse")}
              value={selected.nama_gudang}
            />
            <Detail
              label={t("purchases.createdBy")}
              value={selected.dibuat_oleh}
            />
            <Detail
              label={t("movements.notes")}
              value={selected.catatan || "—"}
            />
          </div>
          <div className="detail-table">
            <div className="detail-table-head">
              <span>{t("inventory.product")}</span>
              <span>{t("purchases.ordered")}</span>
              <span>{t("purchases.received")}</span>
              <span>{t("purchases.remaining")}</span>
              <span>{t("purchases.subtotal")}</span>
            </div>
            {selected.items.map((item) => (
              <div className="detail-table-row" key={item.id_detail_pembelian}>
                <span>
                  <strong>{item.nama_produk}</strong>
                  <small>{item.kode_produk}</small>
                </span>
                <span>
                  {formatNumber(Number(item.jumlah))} {item.satuan}
                </span>
                <span>
                  {formatNumber(Number(item.jumlah_diterima))} {item.satuan}
                </span>
                <span>
                  {formatNumber(Number(item.sisa))} {item.satuan}
                </span>
                <span>{money(item.subtotal)}</span>
              </div>
            ))}
          </div>
          <div className="purchase-total compact">
            <span>{t("purchases.total")}</span>
            <strong>{money(selected.total)}</strong>
          </div>
          {selected.receipts.length ? (
            <div className="receipt-history">
              <h4>{t("purchases.receiptHistory")}</h4>
              {selected.receipts.map((item) => (
                <div key={item.id_penerimaan}>
                  <span>
                    <strong>{item.nomor_penerimaan}</strong>
                    <small>{dateText(item.tanggal_penerimaan)}</small>
                  </span>
                  <b>
                    {formatNumber(Number(item.total_diterima))}{" "}
                    {t("inventory.unit").toLowerCase()}
                  </b>
                </div>
              ))}
            </div>
          ) : null}
        </Modal>
      ) : null}
      {mode === "receive" && selected ? (
        <Modal
          wide
          title={t("purchases.receiptTitle")}
          subtitle={`${selected.nomor_pembelian} · stok bertambah setelah disimpan`}
          onClose={() => setMode(null)}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode(null)}
              >
                {t("common.cancel")}
              </button>
              <button className="button button-primary" form="receipt-form">
                Simpan penerimaan
              </button>
            </>
          }
        >
          <form id="receipt-form" onSubmit={receive}>
            {error ? <div className="error-box">{error}</div> : null}
            <div className="purchase-header-grid">
              <Field label="Tanggal penerimaan">
                <input
                  className="input"
                  type="date"
                  required
                  value={receiptDate}
                  onChange={(event) => setReceiptDate(event.target.value)}
                />
              </Field>
              <Field label="Catatan">
                <input
                  className="input"
                  value={receiptNote}
                  onChange={(event) => setReceiptNote(event.target.value)}
                  placeholder={t("purchases.receiptExample")}
                />
              </Field>
            </div>
            <div className="receive-list">
              <div className="receive-head">
                <span>{t("inventory.product")}</span>
                <span>{t("purchases.ordered")}</span>
                <span>{t("purchases.alreadyReceived")}</span>
                <span>{t("purchases.remaining")}</span>
                <span>{t("purchases.receiveNow")}</span>
              </div>
              {selected.items
                .filter((item) => Number(item.sisa) > 0)
                .map((item) => (
                  <div className="receive-row" key={item.id_detail_pembelian}>
                    <span>
                      <strong>{item.nama_produk}</strong>
                      <small>{item.satuan}</small>
                    </span>
                    <span>{formatNumber(Number(item.jumlah))}</span>
                    <span>
                      {formatNumber(Number(item.jumlah_diterima))}
                    </span>
                    <span>{formatNumber(Number(item.sisa))}</span>
                    <input
                      className="input"
                      aria-label={t("purchases.receiveAria", { product: item.nama_produk })}
                      type="number"
                      min="0"
                      max={Number(item.sisa)}
                      step="0.01"
                      value={receiptQty[item.id_detail_pembelian] ?? "0"}
                      onChange={(event) =>
                        setReceiptQty((current) => ({
                          ...current,
                          [item.id_detail_pembelian]: event.target.value,
                        }))
                      }
                    />
                  </div>
                ))}
            </div>
            <p className="inventory-note">
              <Icon name="alert" /> {t("purchases.inboundNote")}
            </p>
          </form>
        </Modal>
      ) : null}
      {(mode === "submit" || mode === "cancel") && selected ? (
        <Modal
          title={mode === "submit" ? t("purchases.submitTitle") : t("purchases.cancelTitle")}
          subtitle={selected.nomor_pembelian}
          onClose={() => setMode(null)}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode(null)}
              >
                {t("purchases.back")}
              </button>
              <button
                className={`button ${mode === "cancel" ? "button-danger" : "button-primary"}`}
                onClick={() => changeStatus(mode)}
              >
                {mode === "submit" ? t("purchases.sendSupplier") : t("purchases.cancelPo")}
              </button>
            </>
          }
        >
          <p className="confirm-copy">
            {mode === "submit"
              ? t("purchases.submitBody")
              : t("purchases.cancelBody")}
          </p>
          {error ? <div className="error-box">{error}</div> : null}
        </Modal>
      ) : null}
      {toast ? <div className="toast">{toast}</div> : null}
    </>
  );
}

function StatusBadge({
  status,
  t,
}: {
  status: string;
  t: (key: string) => string;
}) {
  const tone =
    status === "DITERIMA"
      ? ""
      : status === "DIPESAN"
        ? "blue"
        : status === "DRAFT"
          ? "amber"
          : "inactive";
  const key =
    status === "DITERIMA"
      ? "status.received"
      : status === "DIPESAN"
        ? "status.ordered"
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
function Detail({ label, value }: { label: string; value: string }) {
  return (
    <div className="detail-item">
      <span>{label.toUpperCase()}</span>
      <strong>{value}</strong>
    </div>
  );
}
