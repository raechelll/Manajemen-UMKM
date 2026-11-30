"use client";

import { DatePresets } from "@/components/DatePresets";
import { useListFilters } from "@/lib/useListFilters";
import { FilterTools } from "@/components/FilterTools";
import { useEffect, useState } from "react";
import { Icon } from "@/components/Icons";
import { Modal } from "@/components/Modal";
import { FilterField } from "@/components/FilterField";
import { Pagination } from "@/components/Pagination";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";

type Movement = {
  id_pergerakan: number;
  waktu_pergerakan: string;
  id_produk: number;
  kode_produk: string;
  nama_produk: string;
  id_gudang: number;
  nama_gudang: string;
  jenis_pergerakan: string;
  jumlah: number;
  satuan: string;
  id_pengguna: number | null;
  pengguna: string | null;
  keterangan: string | null;
  referensi: string;
};
type Options = {
  products: { id_produk: number; kode_produk: string; nama_produk: string }[];
  warehouses: { id_gudang: number; nama_gudang: string }[];
  users: { id_pengguna: number; nama: string }[];
};
type Page = { items: Movement[]; total: number; total_pages: number };

export default function MovementsPage() {
  const { t, formatDate, formatNumber } = useI18n();
  const [rows, setRows] = useState<Movement[]>([]);
  const [options, setOptions] = useState<Options>({
    products: [],
    warehouses: [],
    users: [],
  });
  const [selected, setSelected] = useState<Movement | null>(null);
  const filters = useListFilters({ query: "", product: "", warehouse: "", kind: "", user: "", dateFrom: "", dateTo: "", page: 1, pageSize: 10 });
  const [query, setQuery] = filters.field("query");
  const [product, setProduct] = filters.field("product");
  const [warehouse, setWarehouse] = filters.field("warehouse");
  const [kind, setKind] = filters.field("kind");
  const [user, setUser] = filters.field("user");
  const [dateFrom, setDateFrom] = filters.field("dateFrom");
  const [dateTo, setDateTo] = filters.field("dateTo");
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const [pages, setPages] = useState(0);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  useEffect(() => {
    api<Options>("/inventory/filter-options")
      .then(setOptions)
      .catch(() => null);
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
      if (product) params.set("product_id", product);
      if (warehouse) params.set("warehouse_id", warehouse);
      if (kind) params.set("movement_type", kind);
      if (user) params.set("user_id", user);
      if (dateFrom) params.set("date_from", dateFrom);
      if (dateTo) params.set("date_to", dateTo);
      api<Page>(`/inventory/movements?${params}`)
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
  }, [filters.ready, page, pageSize, query, product, warehouse, kind, user, dateFrom, dateTo]);
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("movements.title")}</h2>
          <p>{t("movements.description")}</p>
        </div>
      </div>
      <section className="panel">
        <div className="movement-filters">
          <FilterField label={t("common.search")} className="filter-search">
            <div className="search-box">
              <Icon name="search" />
              <input
                className="input"
                placeholder={t("movements.search")}
                value={query}
                onChange={(event) => setQuery(event.target.value)}
              />
            </div>
          </FilterField>
          <FilterField label={t("inventory.product")}>
            <select
              className="input"
              value={product}
              onChange={(event) => setProduct(event.target.value)}
            >
              <option value="">{t("movements.allProducts")}</option>
              {options.products.map((item) => (
                <option key={item.id_produk} value={item.id_produk}>
                  {item.kode_produk} · {item.nama_produk}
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
              {options.warehouses.map((item) => (
                <option key={item.id_gudang} value={item.id_gudang}>
                  {item.nama_gudang}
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
              <option value="">{t("movements.allTypes")}</option>
              <option value="MASUK">{t("dashboard.incoming")}</option>
              <option value="KELUAR">{t("dashboard.outgoing")}</option>
              <option value="PENYESUAIAN_MASUK">
                {t("adjustments.inbound")}
              </option>
              <option value="PENYESUAIAN_KELUAR">
                {t("adjustments.outbound")}
              </option>
            </select>
          </FilterField>
          <FilterField label={t("movements.user")}>
            <select
              className="input"
              value={user}
              onChange={(event) => setUser(event.target.value)}
            >
              <option value="">{t("movements.allUsers")}</option>
              {options.users.map((item) => (
                <option key={item.id_pengguna} value={item.id_pengguna}>
                  {item.nama}
                </option>
              ))}
            </select>
          </FilterField>
          <FilterField
            label={t("movements.startDate")}
            className="filter-date"
          >
            <input
              className="input"
              type="date"
              max={dateTo || undefined}
                value={dateFrom}
              onChange={(event) => setDateFrom(event.target.value)}
            />
          </FilterField>
          <FilterField
            label={t("movements.endDate")}
            className="filter-date"
          >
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
        <FilterTools filters={filters} displayValues={{ product: options.products.find((item) => String(item.id_produk) === product)?.nama_produk, warehouse: options.warehouses.find((item) => String(item.id_gudang) === warehouse)?.nama_gudang, user: options.users.find((item) => String(item.id_pengguna) === user)?.nama }} />
        {error ? <div className="error-box table-error">{error}</div> : null}
        <div className="table-wrap">
          {loading ? (
            <div className="loading-state">{t("movements.loading")}</div>
          ) : rows.length ? (
            <table className="data-table">
              <thead>
                <tr>
                  <th>{t("movements.time")}</th>
                  <th>{t("inventory.product")}</th>
                  <th>{t("inventory.warehouse")}</th>
                  <th>{t("movements.type")}</th>
                  <th>{t("movements.quantity")}</th>
                  <th>{t("movements.reference")}</th>
                  <th>{t("movements.user")}</th>
                  <th>{t("movements.notes")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((item) => {
                  const incoming = item.jenis_pergerakan.includes("MASUK");
                  return (
                    <tr key={item.id_pergerakan}>
                      <td className="mono">
                        {formatDate(item.waktu_pergerakan, {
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
                          {movementType(item.jenis_pergerakan, t)}
                        </span>
                      </td>
                      <td
                        className={`movement-amount ${incoming ? "positive" : "negative"}`}
                      >
                        {incoming ? "+" : "-"}
                        {formatNumber(Number(item.jumlah))} {item.satuan}
                      </td>
                      <td className="mono">{item.referensi}</td>
                      <td>{item.pengguna || t("common.system")}</td>
                      <td>{item.keterangan || "—"}</td>
                      <td>
                        <button
                          className="icon-button"
                          title={t("common.detail")}
                          onClick={() => setSelected(item)}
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
              <Icon name="history" />
              <strong>{t("movements.empty")}</strong>
              <span>{t("movements.emptyHint")}</span>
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
          title={t("movements.detail")}
          subtitle={`${t("movements.reference")} ${selected.referensi}`}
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
          <div className="detail-grid">
            <Detail
              label={t("movements.time")}
              value={formatDate(selected.waktu_pergerakan, {
                dateStyle: "medium",
                timeStyle: "short",
              })}
            />
            <Detail
              label={t("inventory.product")}
              value={`${selected.kode_produk} · ${selected.nama_produk}`}
            />
            <Detail
              label={t("inventory.warehouse")}
              value={selected.nama_gudang}
            />
            <Detail
              label={t("movements.type")}
              value={movementType(selected.jenis_pergerakan, t)}
            />
            <Detail
              label={t("movements.quantity")}
              value={`${selected.jenis_pergerakan.includes("MASUK") ? "+" : "-"}${formatNumber(Number(selected.jumlah))} ${selected.satuan}`}
            />
            <Detail
              label={t("movements.user")}
              value={selected.pengguna || t("common.system")}
            />
            <div className="detail-item form-span">
              <span>{t("movements.notes").toUpperCase()}</span>
              <strong>{selected.keterangan || "—"}</strong>
            </div>
          </div>
        </Modal>
      ) : null}
    </>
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
function movementType(value: string, t: (key: string) => string) {
  if (value === "MASUK") return t("dashboard.incoming");
  if (value === "KELUAR") return t("dashboard.outgoing");
  if (value === "PENYESUAIAN_MASUK") return t("adjustments.inbound");
  if (value === "PENYESUAIAN_KELUAR") return t("adjustments.outbound");
  return value.replaceAll("_", " ");
}
