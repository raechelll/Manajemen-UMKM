"use client";

import { useListFilters } from "@/lib/useListFilters";
import { FilterTools } from "@/components/FilterTools";
import { useEffect, useState } from "react";
import { Icon } from "@/components/Icons";
import { Modal } from "@/components/Modal";
import { FilterField } from "@/components/FilterField";
import { Pagination } from "@/components/Pagination";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";

type Stock = {
  id_produk: number;
  kode_produk: string;
  nama_produk: string;
  id_kategori: number;
  nama_kategori: string;
  satuan: string;
  stok_minimum: number;
  id_gudang: number;
  nama_gudang: string;
  stok_saat_ini: number;
  status_stok: string;
};
type Detail = {
  id_produk: number;
  kode_produk: string;
  nama_produk: string;
  nama_kategori: string;
  satuan: string;
  stok_minimum: number;
  stocks: {
    id_gudang: number;
    nama_gudang: string;
    stok_saat_ini: number;
    status_stok: string;
    total_masuk: number;
    total_keluar: number;
  }[];
  movements: {
    waktu_pergerakan: string;
    jenis_pergerakan: string;
    jumlah: number;
    nama_gudang: string;
    keterangan: string | null;
  }[];
  supplier_utama: {
    nama_supplier: string;
    harga_beli: number | null;
    lead_time_hari: number;
  } | null;
};
type Category = { id_kategori: number; nama_kategori: string };
type Warehouse = { id_gudang: number; nama_gudang: string };
type Page = { items: Stock[]; total: number; total_pages: number };

export default function InventoryPage() {
  const { t, locale, formatDate, formatNumber } = useI18n();
  const [rows, setRows] = useState<Stock[]>([]);
  const [categories, setCategories] = useState<Category[]>([]);
  const [warehouses, setWarehouses] = useState<Warehouse[]>([]);
  const [selected, setSelected] = useState<Detail | null>(null);
  const filters = useListFilters({ query: "", category: "", warehouse: "", status: "", page: 1, pageSize: 10, sort: "" });
  const [sort] = filters.field("sort");
  const [query, setQuery] = filters.field("query");
  const [category, setCategory] = filters.field("category");
  const [warehouse, setWarehouse] = filters.field("warehouse");
  const [status, setStatus] = filters.field("status");
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const [pages, setPages] = useState(0);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  useEffect(() => {
    Promise.all([
      api<Category[]>("/categories"),
      api<Warehouse[]>("/warehouses"),
    ])
      .then(([categoryData, warehouseData]) => {
        setCategories(categoryData);
        setWarehouses(warehouseData);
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
    if (!filters.ready) return;
    let active = true;
    setLoading(true);
    const timer = window.setTimeout(() => {
      const params = new URLSearchParams({
        page: String(page),
        page_size: String(pageSize),
        search: query,
      });
      if (sort) params.set("sort", sort);
      if (category) params.set("category_id", category);
      if (warehouse) params.set("warehouse_id", warehouse);
      if (status) params.set("stock_status", status);
      api<Page>(`/inventory?${params}`)
        .then((result) => {
          if (active) {
            setRows(result.items);
            setTotal(result.total);
            setPages(result.total_pages);
            setError("");
          }
        })
        .catch((reason) => {
          if (active)
            setError(
              reason instanceof Error ? reason.message : t("common.loadFailed"),
            );
        })
        .finally(() => {
          if (active) setLoading(false);
        });
    }, 300);
    return () => {
      active = false;
      window.clearTimeout(timer);
    };
  }, [filters.ready, sort, page, pageSize, query, category, warehouse, status]);
  async function openDetail(productId: number) {
    try {
      setSelected(await api<Detail>(`/inventory/products/${productId}`));
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.loadFailed"),
      );
    }
  }
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("inventory.currentTitle")}</h2>
          <p>{t("inventory.currentDescription")}</p>
        </div>
      </div>
      <section className="panel inventory-table">
        <div className="inventory-filters">
          <FilterField label={t("common.search")} className="filter-search">
            <div className="search-box">
              <Icon name="search" />
              <input
                className="input"
                placeholder={t("inventory.search")}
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
              <option value="">{t("inventory.allCategories")}</option>
              {categories.map((item) => (
                <option key={item.id_kategori} value={item.id_kategori}>
                  {item.nama_kategori}
                </option>
              ))}
            </select>
          </FilterField>
          <FilterField label={t("inventory.warehouse")}>
            <select
              className="input"
              value={warehouse}
              onChange={(event) => setWarehouse(event.target.value)}
            >
              <option value="">{t("inventory.allWarehouses")}</option>
              {warehouses.map((item) => (
                <option key={item.id_gudang} value={item.id_gudang}>
                  {item.nama_gudang}
                </option>
              ))}
            </select>
          </FilterField>
          <FilterField label={t("common.status")}>
            <select
              className="input"
              value={status}
              onChange={(event) => setStatus(event.target.value)}
            >
              <option value="">{t("inventory.allStatuses")}</option>
              <option value="AMAN">{t("inventory.safe")}</option>
              <option value="MENIPIS">{t("inventory.low")}</option>
              <option value="HABIS">{t("inventory.out")}</option>
            </select>
          </FilterField>
          <span className="badge blue">
            {t("inventory.rows", { count: total })}
          </span>
        </div>
        <FilterTools filters={filters} displayValues={{ category: categories.find((item) => String(item.id_kategori) === category)?.nama_kategori, warehouse: warehouses.find((item) => String(item.id_gudang) === warehouse)?.nama_gudang }} sortOptions={[{ value: "stock_asc", label: t("filters.stockAsc") }, { value: "stock_desc", label: t("filters.stockDesc") }, { value: "name_asc", label: t("filters.nameAsc") }]} />
        {error ? <div className="error-box table-error">{error}</div> : null}
        <div className="table-wrap">
          {loading ? (
            <div className="loading-state">{t("inventory.calculating")}</div>
          ) : rows.length ? (
            <table className="data-table">
              <thead>
                <tr>
                  <th>{t("inventory.product")}</th>
                  <th>{t("inventory.category")}</th>
                  <th>{t("inventory.warehouse")}</th>
                  <th>{t("inventory.currentStock")}</th>
                  <th>{t("inventory.unit")}</th>
                  <th>{t("inventory.minimumStock")}</th>
                  <th>{t("common.status")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((item) => (
                  <tr key={`${item.id_produk}-${item.id_gudang}`}>
                    <td>
                      <strong className="table-primary">
                        {item.nama_produk}
                      </strong>
                      <small className="product-code">{item.kode_produk}</small>
                    </td>
                    <td>{item.nama_kategori}</td>
                    <td>{item.nama_gudang}</td>
                    <td className="mono">
                      {formatNumber(Number(item.stok_saat_ini))}
                    </td>
                    <td>{item.satuan}</td>
                    <td className="mono">
                      {formatNumber(Number(item.stok_minimum))}
                    </td>
                    <td>
                      <StockBadge status={item.status_stok} t={t} />
                    </td>
                    <td>
                      <button
                        className="icon-button"
                        title={t("inventory.stockDetail")}
                        onClick={() => openDetail(item.id_produk)}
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
              <Icon name="boxes" />
              <strong>{t("inventory.notFound")}</strong>
              <span>{t("inventory.notFoundHint")}</span>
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
      {selected ? (
        <Modal
          wide
          title={selected.nama_produk}
          subtitle={`${selected.kode_produk} · ${selected.nama_kategori}`}
          onClose={() => setSelected(null)}
          actions={
            <button
              className="button button-primary"
              onClick={() => setSelected(null)}
            >
              {t("common.close")}
            </button>
          }
        >
          <div className="inventory-detail-meta">
            <DetailItem
              label={t("inventory.minimumStock")}
              value={`${formatNumber(Number(selected.stok_minimum))} ${selected.satuan}`}
            />
            <DetailItem
              label={t("inventory.primarySupplier")}
              value={
                selected.supplier_utama?.nama_supplier ??
                t("inventory.notAssigned")
              }
            />
            <DetailItem
              label={t("inventory.purchasePrice")}
              value={
                selected.supplier_utama?.harga_beli == null
                  ? "—"
                  : new Intl.NumberFormat(locale === "id" ? "id-ID" : "en-GB", {
                      style: "currency",
                      currency: "IDR",
                      maximumFractionDigits: 0,
                    }).format(selected.supplier_utama.harga_beli)
              }
            />
          </div>
          <div className="detail-table">
            <div className="inventory-stock-head">
              <span>{t("inventory.warehouse")}</span>
              <span>{t("inventory.currentStock")}</span>
              <span>{t("inventory.totalIncoming")}</span>
              <span>{t("inventory.totalOutgoing")}</span>
              <span>{t("common.status")}</span>
            </div>
            {selected.stocks.map((item) => (
              <div className="inventory-stock-row" key={item.id_gudang}>
                <span>
                  <strong>{item.nama_gudang}</strong>
                </span>
                <span>
                  {formatNumber(Number(item.stok_saat_ini))} {selected.satuan}
                </span>
                <span>+{formatNumber(Number(item.total_masuk))}</span>
                <span>-{formatNumber(Number(item.total_keluar))}</span>
                <span>
                  <StockBadge status={item.status_stok} t={t} />
                </span>
              </div>
            ))}
          </div>
          <div className="recent-movements">
            <h4>{t("inventory.latestMovements")}</h4>
            {selected.movements.length ? (
              selected.movements.map((item, index) => (
                <div key={`${item.waktu_pergerakan}-${index}`}>
                  <span>
                    <strong>{movementType(item.jenis_pergerakan, t)}</strong>
                    <small>
                      {formatDate(item.waktu_pergerakan, {
                        dateStyle: "medium",
                        timeStyle: "short",
                      })}{" "}
                      · {item.nama_gudang}
                    </small>
                  </span>
                  <b
                    className={
                      item.jenis_pergerakan.includes("MASUK")
                        ? "positive"
                        : "negative"
                    }
                  >
                    {item.jenis_pergerakan.includes("MASUK") ? "+" : "-"}
                    {formatNumber(Number(item.jumlah))} {selected.satuan}
                  </b>
                </div>
              ))
            ) : (
              <p>{t("inventory.noMovements")}</p>
            )}
          </div>
        </Modal>
      ) : null}
    </>
  );
}

function StockBadge({
  status,
  t,
}: {
  status: string;
  t: (key: string) => string;
}) {
  return (
    <span
      className={`badge ${status === "HABIS" ? "inactive" : status === "MENIPIS" ? "amber" : ""}`}
    >
      {status === "HABIS"
        ? t("inventory.out")
        : status === "MENIPIS"
          ? t("inventory.low")
          : t("inventory.safe")}
    </span>
  );
}
function DetailItem({ label, value }: { label: string; value: string }) {
  return (
    <div className="detail-item">
      <span>{label.toUpperCase()}</span>
      <strong>{value}</strong>
    </div>
  );
}
function movementType(value: string, t: (key: string) => string) {
  if (value === "MASUK") return t("dashboard.incoming");
  if (value === "KELUAR") return t("dashboard.outgoing");
  if (value === "PENYESUAIAN_MASUK") return t("adjustments.inbound");
  if (value === "PENYESUAIAN_KELUAR") return t("adjustments.outbound");
  return value.replaceAll("_", " ");
}
