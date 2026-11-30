"use client";

import { useListFilters, useLatestRequest } from "@/lib/useListFilters";
import { FilterTools } from "@/components/FilterTools";
import Link from "next/link";
import { useEffect, useState } from "react";
import { FilterField } from "@/components/FilterField";
import { Icon } from "@/components/Icons";
import { Modal } from "@/components/Modal";
import { Pagination } from "@/components/Pagination";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";
import type { User } from "@/lib/types";

type Comparison = {
  id_produk: number;
  kode_produk: string;
  nama_produk: string;
  satuan: string;
  id_gudang: number;
  nama_gudang: string;
  stok_sistem: number;
  stok_fisik_iot: number | null;
  selisih_jumlah: number | null;
  selisih_persen: number | null;
  id_sensor: number | null;
  kode_sensor: string | null;
  nama_sensor: string | null;
  kode_perangkat: string | null;
  pembacaan_terakhir: string | null;
  sumber_data: string | null;
  status_pembacaan: "OK" | "ERROR" | "NO_DATA" | null;
  toleransi_iot_persen: number | null;
  batas_kritis_iot_persen: number | null;
  toleransi_efektif: number;
  batas_kritis_efektif: number;
  status_perbandingan: string;
};
type Summary = {
  total_pasangan: number;
  sensor_terhubung: number;
  memiliki_pembacaan: number;
  perlu_pemeriksaan: number;
  kritis: number;
};
type Options = {
  products: { id_produk: number; kode_produk: string; nama_produk: string }[];
  warehouses: { id_gudang: number; nama_gudang: string }[];
};
type Page = { items: Comparison[]; total: number; total_pages: number };

export default function IoTStockComparisonPage() {
  const { t, formatNumber, formatDate } = useI18n();
  const [summary, setSummary] = useState<Summary>({
    total_pasangan: 0,
    sensor_terhubung: 0,
    memiliki_pembacaan: 0,
    perlu_pemeriksaan: 0,
    kritis: 0,
  });
  const [options, setOptions] = useState<Options>({
    products: [],
    warehouses: [],
  });
  const [rows, setRows] = useState<Comparison[]>([]);
  const filters = useListFilters({ query: "", product: "", warehouse: "", status: "", source: "", page: 1, pageSize: 10 });
  const [query, setQuery] = filters.field("query");
  const [product, setProduct] = filters.field("product");
  const [warehouse, setWarehouse] = filters.field("warehouse");
  const [status, setStatus] = filters.field("status");
  const [source, setSource] = filters.field("source");
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const [pages, setPages] = useState(0);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [selected, setSelected] = useState<Comparison | null>(null);
  const [mode, setMode] = useState<"detail" | "confirm" | null>(null);
  const [canUpdate, setCanUpdate] = useState(false);
  const [tolerance, setTolerance] = useState("");
  const [critical, setCritical] = useState("");
  useEffect(() => {
    Promise.all([
      api<Summary>("/inventory/iot-comparison/summary"),
      api<Options>("/inventory/filter-options"),
      api<User>("/auth/me"),
    ])
      .then(([stats, filterOptions, user]) => {
        setSummary(stats);
        setOptions(filterOptions);
        setCanUpdate(
          user.is_superadmin ||
            user.role.permissions.some(
              (permission) => permission.kode === "inventory.update",
            ),
        );
      })
      .catch((reason) =>
        setError(
          reason instanceof Error ? reason.message : t("common.loadFailed"),
        ),
      );
  }, [t]);
  const latestRequest = useLatestRequest(JSON.stringify(filters.values));

  async function load() {
    if (!filters.ready) return;
    const request = latestRequest.start();
    setLoading(true);
    try {
      const params = new URLSearchParams({
        page: String(page),
        page_size: String(pageSize),
        search: query,
      });
      if (product) params.set("product_id", product);
      if (warehouse) params.set("warehouse_id", warehouse);
      if (status) params.set("status", status);
      if (source) params.set("source", source);
      const result = await api<Page>(`/inventory/iot-comparison?${params}`, { signal: request.signal });
      if (!request.current()) return;
      setRows(result.items);
      if (!request.current()) return;
      setPages(result.total_pages);
      setTotal(result.total);
      if (!request.current()) return;
      setError("");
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
    const timer = window.setTimeout(() => void load(), 250);
    return () => window.clearTimeout(timer);
  }, [page, pageSize, query, product, warehouse, status, source, filters.ready]); // eslint-disable-line react-hooks/exhaustive-deps
  function openDetail(row: Comparison) {
    setSelected(row);
    setTolerance(
      row.toleransi_iot_persen == null ? "" : String(row.toleransi_iot_persen),
    );
    setCritical(
      row.batas_kritis_iot_persen == null
        ? ""
        : String(row.batas_kritis_iot_persen),
    );
    setMode("detail");
    setError("");
  }
  async function saveTolerance() {
    if (!selected) return;
    try {
      await api(
        `/inventory/iot-comparison/products/${selected.id_produk}/tolerance`,
        {
          method: "PUT",
          body: JSON.stringify({
            toleransi_iot_persen: tolerance ? Number(tolerance) : null,
            batas_kritis_iot_persen: critical ? Number(critical) : null,
          }),
        },
      );
      setMode(null);
      setSelected(null);
      await Promise.all([
        load(),
        api<Summary>("/inventory/iot-comparison/summary").then(setSummary),
      ]);
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.saveFailed"),
      );
      setMode("detail");
    }
  }
  const cards = [
    {
      label: t("comparison.connectedSensors"),
      value: summary.sensor_terhubung,
      icon: "radio",
    },
    {
      label: t("comparison.withReadings"),
      value: summary.memiliki_pembacaan,
      icon: "pulse",
    },
    {
      label: t("comparison.needsReview"),
      value: summary.perlu_pemeriksaan,
      icon: "alert",
    },
    { label: t("comparison.critical"), value: summary.kritis, icon: "alert" },
  ];
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("comparison.title")}</h2>
          <p>{t("comparison.description")}</p>
        </div>
      </div>
      <section className="comparison-summary">
        {cards.map((card) => (
          <article className="panel stat-card" key={card.label}>
            <div className="stat-card-top">
              <span>{card.label}</span>
              <div className="stat-icon">
                <Icon name={card.icon} />
              </div>
            </div>
            <strong>{card.value}</strong>
            <small>{t("comparison.realDatabase")}</small>
          </article>
        ))}
      </section>
      <section className="panel">
        <div className="comparison-filters">
          <FilterField label={t("common.search")} className="filter-search">
            <div className="search-box">
              <Icon name="search" />
              <input
                className="input"
                value={query}
                onChange={(event) => setQuery(event.target.value)}
                placeholder={t("comparison.search")}
              />
            </div>
          </FilterField>
          <FilterField label={t("analytics.product")}>
            <select
              className="input"
              value={product}
              onChange={(event) => setProduct(event.target.value)}
            >
              <option value="">{t("analytics.allProducts")}</option>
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
          <FilterField label={t("common.status")}>
            <select
              className="input"
              value={status}
              onChange={(event) => setStatus(event.target.value)}
            >
              <option value="">{t("common.allStatuses")}</option>
              {["NORMAL", "PERLU_PEMERIKSAAN", "KRITIS", "SENSOR_ERROR", "BELUM_ADA_DATA"].map(
                (value) => (
                  <option key={value} value={value}>
                    {t(`comparison.status.${value}`)}
                  </option>
                ),
              )}
            </select>
          </FilterField>
          <FilterField label={t("comparison.source")}>
            <select
              className="input"
              value={source}
              onChange={(event) => setSource(event.target.value)}
            >
              <option value="">{t("common.all")}</option>
              <option value="IOT">IOT</option>
              <option value="SIMULASI">SIMULASI</option>
            </select>
          </FilterField>
        </div>
        <FilterTools filters={filters} displayValues={{ product: options.products.find((item) => String(item.id_produk) === product)?.nama_produk, warehouse: options.warehouses.find((item) => String(item.id_gudang) === warehouse)?.nama_gudang }} />
        {error && !mode ? (
          <div className="error-box table-error">{error}</div>
        ) : null}
        <div className="table-wrap">
          {loading ? (
            <div className="loading-state">{t("common.loading")}</div>
          ) : rows.length ? (
            <table className="data-table comparison-table">
              <thead>
                <tr>
                  <th>{t("analytics.product")}</th>
                  <th>{t("inventory.warehouse")}</th>
                  <th>{t("comparison.systemStock")}</th>
                  <th>{t("comparison.physicalStock")}</th>
                  <th>{t("comparison.difference")}</th>
                  <th>{t("comparison.differencePercent")}</th>
                  <th>{t("comparison.weightSensor")}</th>
                  <th>{t("comparison.lastReading")}</th>
                  <th>{t("comparison.source")}</th>
                  <th>{t("common.status")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((row) => (
                  <tr key={`${row.id_produk}-${row.id_gudang}`}>
                    <td>
                      <strong>{row.nama_produk}</strong>
                      <small className="product-code">{row.kode_produk}</small>
                    </td>
                    <td>{row.nama_gudang}</td>
                    <td className="mono">
                      {formatNumber(Number(row.stok_sistem))} {row.satuan}
                    </td>
                    <td className="mono">
                      {row.stok_fisik_iot == null
                        ? "—"
                        : `${formatNumber(Number(row.stok_fisik_iot))} ${row.satuan}`}
                    </td>
                    <td
                      className={`mono ${Number(row.selisih_jumlah) < 0 ? "negative" : Number(row.selisih_jumlah) > 0 ? "positive" : ""}`}
                    >
                      {row.selisih_jumlah == null
                        ? "—"
                        : `${Number(row.selisih_jumlah) > 0 ? "+" : ""}${formatNumber(Number(row.selisih_jumlah))} ${row.satuan}`}
                    </td>
                    <td>
                      {row.selisih_persen == null
                        ? "—"
                        : `${formatNumber(Number(row.selisih_persen))}%`}
                    </td>
                    <td>
                      {row.nama_sensor ?? t("comparison.notLinked")}{" "}
                      {row.kode_sensor ? (
                        <small>{row.kode_sensor}</small>
                      ) : null}
                    </td>
                    <td className="mono">
                      {row.pembacaan_terakhir
                        ? formatDate(row.pembacaan_terakhir, {
                            dateStyle: "medium",
                            timeStyle: "short",
                          })
                        : t("comparison.noReading")}
                    </td>
                    <td>
                      {row.sumber_data ? (
                        <span className="badge blue">{row.sumber_data}</span>
                      ) : (
                        "—"
                      )}
                    </td>
                    <td>
                      <ComparisonBadge status={row.status_perbandingan} t={t} />
                    </td>
                    <td>
                      <button
                        className="icon-button"
                        onClick={() => openDetail(row)}
                        title={t("common.detail")}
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
              <strong>{t("comparison.empty")}</strong>
              <span>{t("comparison.emptyHint")}</span>
            </div>
          )}
        </div>
        <Pagination
          total={total}
          page={page}
          pages={pages}
          pageSize={pageSize}
          onPage={setPage}
          onPageSize={setPageSize}
        />
      </section>
      {selected && mode === "detail" ? (
        <Modal
          wide
          title={selected.nama_produk}
          subtitle={`${selected.nama_gudang} · ${selected.kode_produk}`}
          onClose={() => setMode(null)}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode(null)}
              >
                {t("common.cancel")}
              </button>
              {selected.stok_fisik_iot != null ? (
                <Link
                  className="button button-ghost"
                  href={`/inventory/adjustments?product=${selected.id_produk}&warehouse=${selected.id_gudang}&difference=${selected.selisih_jumlah ?? ""}`}
                >
                  {t("comparison.stockOpname")}
                </Link>
              ) : null}
              {canUpdate ? (
                <button
                  className="button button-primary"
                  onClick={() => setMode("confirm")}
                >
                  {t("common.save")}
                </button>
              ) : null}
            </>
          }
        >
          <div className="comparison-detail">
            <div>
              <span>{t("comparison.systemStock")}</span>
              <strong>
                {formatNumber(Number(selected.stok_sistem))} {selected.satuan}
              </strong>
            </div>
            <div>
              <span>{t("comparison.physicalStock")}</span>
              <strong>
                {selected.stok_fisik_iot == null
                  ? "—"
                  : `${formatNumber(Number(selected.stok_fisik_iot))} ${selected.satuan}`}
              </strong>
            </div>
            <div>
              <span>{t("comparison.difference")}</span>
              <strong>
                {selected.selisih_jumlah == null
                  ? "—"
                  : `${formatNumber(Number(selected.selisih_jumlah))} ${selected.satuan}`}
              </strong>
            </div>
          </div>
          <div className="comparison-delta">
            <i
              style={{
                width: `${Math.min(Number(selected.selisih_persen ?? 0), 100)}%`,
              }}
            />
            <span>
              {selected.selisih_persen == null
                ? t("comparison.noReading")
                : `${formatNumber(Number(selected.selisih_persen))}%`}
            </span>
          </div>
          <div className="form-grid">
            <div className="field">
              <label>{t("comparison.normalTolerance")}</label>
              <input
                className="input"
                type="number"
                min="0.01"
                max="100"
                step="0.01"
                disabled={!canUpdate}
                placeholder={`${selected.toleransi_efektif}% (${t("comparison.default")})`}
                value={tolerance}
                onChange={(event) => setTolerance(event.target.value)}
              />
            </div>
            <div className="field">
              <label>{t("comparison.criticalLimit")}</label>
              <input
                className="input"
                type="number"
                min="0.01"
                max="100"
                step="0.01"
                disabled={!canUpdate}
                placeholder={`${selected.batas_kritis_efektif}% (${t("comparison.default")})`}
                value={critical}
                onChange={(event) => setCritical(event.target.value)}
              />
            </div>
          </div>
          <div className="security-note">
            <Icon name="shield" />
            <div>
              <strong>{t("comparison.auditSafe")}</strong>
              <span>{t("comparison.auditSafeHint")}</span>
            </div>
          </div>
          {error ? <div className="error-box">{error}</div> : null}
        </Modal>
      ) : null}
      {selected && mode === "confirm" ? (
        <Modal
          title={t("comparison.confirmTolerance")}
          subtitle={selected.nama_produk}
          onClose={() => setMode("detail")}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setMode("detail")}
              >
                {t("common.cancel")}
              </button>
              <button
                className="button button-primary"
                onClick={() => void saveTolerance()}
              >
                {t("common.confirm")}
              </button>
            </>
          }
        >
          <p className="confirm-copy">{t("comparison.confirmToleranceBody")}</p>
          {error ? <div className="error-box">{error}</div> : null}
        </Modal>
      ) : null}
    </>
  );
}
function ComparisonBadge({
  status,
  t,
}: {
  status: string;
  t: (key: string) => string;
}) {
  return (
    <span
      className={`badge ${["KRITIS", "SENSOR_ERROR"].includes(status) ? "inactive" : status === "PERLU_PEMERIKSAAN" ? "amber" : status === "BELUM_ADA_DATA" ? "blue" : ""}`}
    >
      {t(`comparison.status.${status}`)}
    </span>
  );
}
