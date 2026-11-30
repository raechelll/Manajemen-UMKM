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

type Adjustment = {
  id_penyesuaian: number;
  nomor_penyesuaian: string;
  id_produk: number;
  id_gudang: number;
  dibuat_pada: string;
  jenis_penyesuaian: string;
  jumlah: number;
  alasan: string;
  catatan: string | null;
  kode_produk: string;
  nama_produk: string;
  satuan: string;
  nama_gudang: string;
  dibuat_oleh: string;
};
type Options = {
  products: { id_produk: number; kode_produk: string; nama_produk: string }[];
  warehouses: { id_gudang: number; nama_gudang: string }[];
  users: { id_pengguna: number; nama: string }[];
};
type CurrentStock = {
  stok_saat_ini: number;
  satuan: string;
  nama_produk: string;
  nama_gudang: string;
};
type Page = { items: Adjustment[]; total: number; total_pages: number };

export default function AdjustmentsPage() {
  const { t, formatDate, formatNumber } = useI18n();
  const [rows, setRows] = useState<Adjustment[]>([]);
  const [options, setOptions] = useState<Options>({
    products: [],
    warehouses: [],
    users: [],
  });
  const [canAdjust, setCanAdjust] = useState(false);
  const [selected, setSelected] = useState<Adjustment | null>(null);
  const [mode, setMode] = useState<
    "create" | "edit" | "confirm-save" | "confirm-delete" | null
  >(null);
  const filters = useListFilters({ query: "", page: 1, pageSize: 10 });
  const [query, setQuery] = filters.field("query");
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const [pages, setPages] = useState(0);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [toast, setToast] = useState("");
  const [current, setCurrent] = useState<CurrentStock | null>(null);
  const [form, setForm] = useState({
    id_produk: "",
    id_gudang: "",
    jenis_penyesuaian: "PENYESUAIAN_MASUK",
    jumlah: "",
    alasan: "STOK_AWAL",
    catatan: "",
  });
  const comparisonPrefillOpened = useRef(false);
  const latestRequest = useLatestRequest(JSON.stringify(filters.values));

  async function load() {
    if (!filters.ready) return;
    const request = latestRequest.start();
    setLoading(true);
    setError("");
    try {
      const result = await api<Page>(
        `/inventory/adjustments?page=${page}&page_size=${pageSize}&search=${encodeURIComponent(query)}`, { signal: request.signal });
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
      api<Options>("/inventory/filter-options"),
      api<User>("/auth/me"),
    ])
      .then(([optionData, user]) => {
        setOptions(optionData);
        setCanAdjust(
          user.is_superadmin ||
            user.role.permissions.some(
              (permission) => permission.kode === "inventory.adjust",
            ),
        );
      })
      .catch(() => null);
  }, []);
  useEffect(() => {
    const timer = window.setTimeout(load, 300);
    return () => window.clearTimeout(timer);
  }, [page, pageSize, query, filters.ready]); // eslint-disable-line react-hooks/exhaustive-deps
  async function refreshCurrent(productId: string, warehouseId: string) {
    if (!productId || !warehouseId) {
      setCurrent(null);
      return;
    }
    try {
      setCurrent(
        await api<CurrentStock>(
          `/inventory/current?product_id=${productId}&warehouse_id=${warehouseId}`,
        ),
      );
    } catch {
      setCurrent(null);
    }
  }
  useEffect(() => {
    if (
      comparisonPrefillOpened.current ||
      !canAdjust ||
      !options.products.length
    )
      return;
    const params = new URLSearchParams(window.location.search);
    const productId = params.get("product") ?? "";
    const warehouseId = params.get("warehouse") ?? "";
    const difference = Number(params.get("difference"));
    if (
      !productId ||
      !warehouseId ||
      !Number.isFinite(difference) ||
      difference === 0
    )
      return;
    comparisonPrefillOpened.current = true;
    setForm({
      id_produk: productId,
      id_gudang: warehouseId,
      jenis_penyesuaian:
        difference < 0 ? "PENYESUAIAN_KELUAR" : "PENYESUAIAN_MASUK",
      jumlah: String(Math.abs(difference)),
      alasan: "KOREKSI_FISIK",
      catatan: t("comparison.adjustmentNote"),
    });
    void refreshCurrent(productId, warehouseId);
    setMode("create");
  }, [canAdjust, options.products.length, t]); // eslint-disable-line react-hooks/exhaustive-deps
  async function openCreate() {
    const productId = String(options.products[0]?.id_produk ?? "");
    const warehouseId = String(options.warehouses[0]?.id_gudang ?? "");
    setForm({
      id_produk: productId,
      id_gudang: warehouseId,
      jenis_penyesuaian: "PENYESUAIAN_MASUK",
      jumlah: "",
      alasan: "STOK_AWAL",
      catatan: "",
    });
    setError("");
    await refreshCurrent(productId, warehouseId);
    setMode("create");
  }
  async function openEdit(item: Adjustment) {
    setSelected(item);
    setForm({
      id_produk: String(item.id_produk),
      id_gudang: String(item.id_gudang),
      jenis_penyesuaian: item.jenis_penyesuaian,
      jumlah: String(item.jumlah),
      alasan: item.alasan,
      catatan: item.catatan ?? "",
    });
    setError("");
    await refreshCurrent(String(item.id_produk), String(item.id_gudang));
    setMode("edit");
  }
  async function selectProduct(value: string) {
    setForm((currentForm) => ({ ...currentForm, id_produk: value }));
    await refreshCurrent(value, form.id_gudang);
  }
  async function selectWarehouse(value: string) {
    setForm((currentForm) => ({ ...currentForm, id_gudang: value }));
    await refreshCurrent(form.id_produk, value);
  }
  function notify(message: string) {
    setToast(message);
    window.setTimeout(() => setToast(""), 3000);
  }
  async function save(event: FormEvent) {
    event.preventDefault();
    setError("");
    if (mode === "edit") {
      setMode("confirm-save");
      return;
    }
    try {
      const result = await api<{
        nomor_penyesuaian?: string;
        stok_saat_ini: number;
      }>("/inventory/adjustments", {
        method: "POST",
        body: JSON.stringify({
          ...form,
          id_produk: Number(form.id_produk),
          id_gudang: Number(form.id_gudang),
          jumlah: Number(form.jumlah),
        }),
      });
      setMode(null);
      notify(
        t("adjustments.saved", {
          number: result.nomor_penyesuaian ?? "",
          stock: formatNumber(Number(result.stok_saat_ini)),
          unit: current?.satuan ?? "",
        }),
      );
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
      const result = await api<{ stok_saat_ini: number }>(
        `/inventory/adjustments/${selected.id_penyesuaian}`,
        {
          method: "PUT",
          body: JSON.stringify({
            ...form,
            id_produk: Number(form.id_produk),
            id_gudang: Number(form.id_gudang),
            jumlah: Number(form.jumlah),
          }),
        },
      );
      setMode(null);
      notify(
        t("adjustments.updated", {
          stock: formatNumber(Number(result.stok_saat_ini)),
          unit: current?.satuan ?? "",
        }),
      );
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.saveFailed"),
      );
    }
  }
  async function remove() {
    if (!selected) return;
    if (mode === "edit") {
      setMode("confirm-delete");
      return;
    }
    setError("");
    try {
      const result = await api<{ message: string; stok_saat_ini: number }>(
        `/inventory/adjustments/${selected.id_penyesuaian}`,
        { method: "DELETE" },
      );
      setMode(null);
      notify(
        `${result.message} · stok sekarang ${Number(result.stok_saat_ini).toLocaleString("id-ID")} ${selected.satuan}`,
      );
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.deleteFailed"),
      );
    }
  }
  if (mode === "confirm-save" && selected)
    return (
      <Modal
        title={t("confirm.editTitle")}
        subtitle={t("adjustments.confirmEditBody")}
        onClose={() => setMode("edit")}
        actions={
          <>
            <button
              className="button button-ghost"
              onClick={() => setMode("edit")}
            >
              {t("common.cancel")}
            </button>
            <button className="button button-primary" onClick={update}>
              {t("common.confirm")}
            </button>
          </>
        }
      >
        <p className="confirm-copy">
          <strong>{selected.nomor_penyesuaian}</strong>
        </p>
        {error ? <div className="error-box">{error}</div> : null}
      </Modal>
    );
  if (mode === "confirm-delete" && selected)
    return (
      <Modal
        title={t("adjustments.confirmDeleteTitle")}
        subtitle={t("adjustments.confirmDeleteBody")}
        onClose={() => setMode("edit")}
        actions={
          <>
            <button
              className="button button-ghost"
              onClick={() => setMode("edit")}
            >
              {t("common.cancel")}
            </button>
            <button className="button button-danger" onClick={remove}>
              {t("common.delete")}
            </button>
          </>
        }
      >
        <p className="confirm-copy">
          <strong>{selected.nomor_penyesuaian}</strong>
        </p>
        {error ? <div className="error-box">{error}</div> : null}
      </Modal>
    );
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("adjustments.title")}</h2>
          <p>{t("adjustments.description")}</p>
        </div>
        <div className="page-head-actions">
          {canAdjust ? (
            <button
              className="button button-primary button-sm"
              onClick={openCreate}
            >
              <Icon name="plus" /> {t("adjustments.create")}
            </button>
          ) : null}
        </div>
      </div>
      <section className="panel">
        <div className="table-tools">
          <FilterField label={t("common.search")} className="filter-search">
            <div className="search-box">
              <Icon name="search" />
              <input
                className="input"
                placeholder={t("adjustments.search")}
                value={query}
                onChange={(event) => setQuery(event.target.value)}
              />
            </div>
          </FilterField>
          <span className="badge blue">
            {t("adjustments.count", { count: total })}
          </span>
        </div>
        <FilterTools filters={filters} />
        {error && !mode ? (
          <div className="error-box table-error">{error}</div>
        ) : null}
        <div className="table-wrap">
          {loading ? (
            <div className="loading-state">{t("adjustments.loading")}</div>
          ) : rows.length ? (
            <table className="data-table">
              <thead>
                <tr>
                  <th>{t("adjustments.number")}</th>
                  <th>{t("movements.time")}</th>
                  <th>{t("inventory.product")}</th>
                  <th>{t("inventory.warehouse")}</th>
                  <th>{t("movements.type")}</th>
                  <th>{t("movements.quantity")}</th>
                  <th>{t("adjustments.reason")}</th>
                  <th>{t("adjustments.createdBy")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((item) => {
                  const incoming = item.jenis_penyesuaian.includes("MASUK");
                  return (
                    <tr key={item.id_penyesuaian}>
                      <td>
                        <strong className="purchase-number">
                          {item.nomor_penyesuaian}
                        </strong>
                      </td>
                      <td>
                        {formatDate(item.dibuat_pada, {
                          dateStyle: "medium",
                          timeStyle: "short",
                        })}
                      </td>
                      <td>
                        <strong className="table-primary">
                          {item.nama_produk}
                        </strong>
                        <small className="product-code">
                          {item.kode_produk}
                        </small>
                      </td>
                      <td>{item.nama_gudang}</td>
                      <td>
                        <span className={`badge ${incoming ? "" : "amber"}`}>
                          {incoming
                            ? t("adjustments.inbound")
                            : t("adjustments.outbound")}
                        </span>
                      </td>
                      <td
                        className={`movement-amount ${incoming ? "positive" : "negative"}`}
                      >
                        {incoming ? "+" : "-"}
                        {formatNumber(Number(item.jumlah))} {item.satuan}
                      </td>
                      <td>{reasonLabel(item.alasan, t)}</td>
                      <td>{item.dibuat_oleh}</td>
                      <td>
                        <button
                          className="icon-button"
                          title={t("adjustments.open")}
                          onClick={() => openEdit(item)}
                        >
                          <Icon name="eye" />
                        </button>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          ) : (
            <div className="empty-state">
              <Icon name="sliders" />
              <strong>{t("adjustments.empty")}</strong>
              <span>{t("adjustments.emptyHint")}</span>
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
      {mode ? (
        <Modal
          title={
            mode === "create"
              ? t("adjustments.createTitle")
              : (selected?.nomor_penyesuaian ?? t("adjustments.title"))
          }
          subtitle={
            mode === "create"
              ? t("adjustments.createSubtitle")
              : t("adjustments.createdMeta", {
                  date: selected
                    ? formatDate(selected.dibuat_pada, {
                        dateStyle: "medium",
                        timeStyle: "short",
                      })
                    : "",
                  user: selected?.dibuat_oleh ?? "—",
                })
          }
          onClose={() => setMode(null)}
          actions={
            <>
              {mode === "edit" && canAdjust ? (
                <button
                  className="button button-danger"
                  type="button"
                  onClick={remove}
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
              {canAdjust ? (
                <button
                  className="button button-primary"
                  form="adjustment-form"
                >
                  {mode === "create"
                    ? t("common.save")
                    : t("common.saveChanges")}
                </button>
              ) : null}
            </>
          }
        >
          <form id="adjustment-form" onSubmit={save}>
            {error ? <div className="error-box">{error}</div> : null}
            <div className="current-stock-box">
              <span>{t("adjustments.currentStock")}</span>
              <strong>
                {current
                  ? `${formatNumber(Number(current.stok_saat_ini))} ${current.satuan}`
                  : "—"}
              </strong>
              <small>
                {current
                  ? `${current.nama_produk} · ${current.nama_gudang}`
                  : t("adjustments.selectProductWarehouse")}
              </small>
            </div>
            <div className="form-grid">
              <Field label={t("inventory.product")}>
                <select
                  className="input"
                  disabled={!canAdjust}
                  required
                  value={form.id_produk}
                  onChange={(event) => selectProduct(event.target.value)}
                >
                  {options.products.map((item) => (
                    <option key={item.id_produk} value={item.id_produk}>
                      {item.kode_produk} · {item.nama_produk}
                    </option>
                  ))}
                </select>
              </Field>
              <Field label={t("inventory.warehouse")}>
                <select
                  className="input"
                  disabled={!canAdjust}
                  required
                  value={form.id_gudang}
                  onChange={(event) => selectWarehouse(event.target.value)}
                >
                  {options.warehouses.map((item) => (
                    <option key={item.id_gudang} value={item.id_gudang}>
                      {item.nama_gudang}
                    </option>
                  ))}
                </select>
              </Field>
              <Field label={t("adjustments.type")}>
                <select
                  className="input"
                  disabled={!canAdjust}
                  value={form.jenis_penyesuaian}
                  onChange={(event) =>
                    setForm({ ...form, jenis_penyesuaian: event.target.value })
                  }
                >
                  <option value="PENYESUAIAN_MASUK">
                    {t("adjustments.inbound")}
                  </option>
                  <option value="PENYESUAIAN_KELUAR">
                    {t("adjustments.outbound")}
                  </option>
                </select>
              </Field>
              <Field
                label={t("adjustments.quantity", {
                  unit:
                    current?.satuan ??
                    selected?.satuan ??
                    t("inventory.unit").toLowerCase(),
                })}
              >
                <div className="input-with-unit">
                  <input
                    className="input"
                    disabled={!canAdjust}
                    type="number"
                    min="0.01"
                    max={
                      mode === "create" &&
                      form.jenis_penyesuaian === "PENYESUAIAN_KELUAR"
                        ? Number(current?.stok_saat_ini ?? 0)
                        : undefined
                    }
                    step="0.01"
                    required
                    value={form.jumlah}
                    onChange={(event) =>
                      setForm({ ...form, jumlah: event.target.value })
                    }
                  />
                  <span>{current?.satuan ?? selected?.satuan ?? "—"}</span>
                </div>
              </Field>
              <Field label={t("adjustments.reason")}>
                <select
                  className="input"
                  disabled={!canAdjust}
                  value={form.alasan}
                  onChange={(event) =>
                    setForm({ ...form, alasan: event.target.value })
                  }
                >
                  <option value="STOK_AWAL">{t("reason.initial")}</option>
                  <option value="STOCK_OPNAME">{t("reason.stocktake")}</option>
                  <option value="BARANG_RUSAK">{t("reason.damaged")}</option>
                  <option value="BARANG_HILANG">{t("reason.lost")}</option>
                  <option value="KESALAHAN_PENCATATAN">
                    {t("reason.error")}
                  </option>
                  <option value="KOREKSI_FISIK">{t("reason.physical")}</option>
                  <option value="LAINNYA">{t("reason.other")}</option>
                </select>
              </Field>
              <div className="field form-span">
                <label>{t("adjustments.notes")}</label>
                <textarea
                  className="input textarea"
                  disabled={!canAdjust}
                  value={form.catatan}
                  onChange={(event) =>
                    setForm({ ...form, catatan: event.target.value })
                  }
                  placeholder={t("adjustments.notesPlaceholder")}
                />
              </div>
            </div>
            <p className="inventory-note">
              <Icon name="alert" /> {t("adjustments.warning")}
            </p>
          </form>
        </Modal>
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
function reasonLabel(value: string, t: (key: string) => string) {
  const keys: Record<string, string> = {
    STOK_AWAL: "reason.initial",
    STOCK_OPNAME: "reason.stocktake",
    BARANG_RUSAK: "reason.damaged",
    BARANG_HILANG: "reason.lost",
    KESALAHAN_PENCATATAN: "reason.error",
    KOREKSI_FISIK: "reason.physical",
    LAINNYA: "reason.other",
  };
  return keys[value] ? t(keys[value]) : value.replaceAll("_", " ");
}
