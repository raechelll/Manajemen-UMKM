"use client";

import { DatePresets } from "@/components/DatePresets";
import { useListFilters } from "@/lib/useListFilters";
import { FilterTools } from "@/components/FilterTools";
import { useParams } from "next/navigation";
import { useEffect, useMemo, useState } from "react";
import { FilterField } from "@/components/FilterField";
import { Icon } from "@/components/Icons";
import { Pagination } from "@/components/Pagination";
import { Modal } from "@/components/Modal";
import { useI18n } from "@/i18n/I18nProvider";
import { API_URL, api } from "@/lib/api";

type ReportKind = "purchases" | "sales" | "inventory" | "iot" | "predictions";
type ReportPage = {
  columns: string[];
  items: Record<string, unknown>[];
  total: number;
  total_pages: number;
};
type Options = {
  products: { id_produk: number; kode_produk: string; nama_produk: string }[];
  warehouses: { id_gudang: number; nama_gudang: string }[];
};
const VALID_KINDS: ReportKind[] = [
  "purchases",
  "sales",
  "inventory",
  "iot",
  "predictions",
];
const STATUS_OPTIONS: Partial<Record<ReportKind, string[]>> = {
  purchases: ["DRAFT", "DIPESAN", "DITERIMA", "DIBATALKAN"],
  sales: ["DRAFT", "SELESAI", "DIBATALKAN"],
  inventory: ["MASUK", "KELUAR", "PENYESUAIAN_MASUK", "PENYESUAIAN_KELUAR"],
  predictions: ["SELESAI", "GAGAL"],
};
const SUMMARY_COLUMNS: Record<ReportKind, string[]> = {
  purchases: ["tanggal", "nomor", "supplier", "gudang", "status", "total_nilai"],
  sales: ["tanggal", "nomor", "pelanggan", "gudang", "status", "total_nilai"],
  inventory: ["tanggal", "produk", "gudang", "jenis", "jumlah", "satuan"],
  iot: ["sensor", "gudang", "produk", "rata_rata", "jumlah_alert", "periode_sampai"],
  predictions: ["tanggal", "produk", "model", "forecast", "mape", "rekomendasi_restock"],
};

function isoDate(date: Date) {
  return new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Jakarta" }).format(date);
}

export default function ReportPageView() {
  const params = useParams<{ kind: string }>();
  const kind = VALID_KINDS.includes(params.kind as ReportKind)
    ? (params.kind as ReportKind)
    : "purchases";
  const { t, locale, formatDate, formatNumber } = useI18n();
  const initialDates = useMemo(() => {
    const today = isoDate(new Date());
    return { start: today.slice(0, 8) + "01", end: today };
  }, []);
  const [options, setOptions] = useState<Options>({
    products: [],
    warehouses: [],
  });
  const [data, setData] = useState<ReportPage>({
    columns: [],
    items: [],
    total: 0,
    total_pages: 0,
  });
  const filters = useListFilters({ search: "", dateFrom: initialDates.start, dateTo: initialDates.end, product: "", warehouse: "", status: "", source: "", page: 1, pageSize: 10, sort: "" });
  const [sort] = filters.field("sort");
  const [search, setSearch] = filters.field("search");
  const [dateFrom, setDateFrom] = filters.field("dateFrom");
  const [dateTo, setDateTo] = filters.field("dateTo");
  const [product, setProduct] = filters.field("product");
  const [warehouse, setWarehouse] = filters.field("warehouse");
  const [status, setStatus] = filters.field("status");
  const [source, setSource] = filters.field("source");
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const [loading, setLoading] = useState(true);
  const [exporting, setExporting] = useState("");
  const [error, setError] = useState("");
  const [selectedRow, setSelectedRow] = useState<Record<string, unknown> | null>(null);

  useEffect(() => {
    api<Options>("/reports/options")
      .then(setOptions)
      .catch((reason) =>
        setError(
          reason instanceof Error ? reason.message : t("common.loadFailed"),
        ),
      );
  }, [t]);

  function queryString(includePage = true) {
    const query = new URLSearchParams({
      search,
    });
    if (dateFrom) query.set("date_from", dateFrom);
    if (dateTo) query.set("date_to", dateTo);
    if (sort) query.set("sort", sort);
    if (includePage) {
      query.set("page", String(page));
      query.set("page_size", String(pageSize));
    }
    if (product) query.set("product_id", product);
    if (warehouse) query.set("warehouse_id", warehouse);
    if (status) query.set("status", status);
    if (source) query.set("source", source);
    return query;
  }

  useEffect(() => {
    if (!filters.ready || (dateFrom && dateTo && dateFrom > dateTo)) { setLoading(false); return; }
    let active = true;
    const controller = new AbortController();
    const timer = window.setTimeout(async () => {
      setLoading(true);
      try {
        const result = await api<ReportPage>(
          `/reports/${kind}?${queryString()}`, { signal: controller.signal },
        );
        if (!active) return;
        setData(result);
        setError("");
      } catch (reason) {
        if (!active) return;
        setError(
          reason instanceof Error ? reason.message : t("common.loadFailed"),
        );
      } finally {
        if (active) setLoading(false);
      }
    }, 250);
    return () => { active = false; controller.abort(); window.clearTimeout(timer); };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [
    filters.ready,
    sort,
    kind,
    search,
    dateFrom,
    dateTo,
    product,
    warehouse,
    status,
    source,
    page,
    pageSize,
    t,
  ]);

  function exportQuery(format: "csv" | "pdf", disposition = "attachment") {
    const query = queryString(false);
    query.set("format", format);
    query.set("locale", locale);
    query.set("disposition", disposition);
    return query;
  }

  async function exportFile(format: "csv" | "pdf") {
    if (dateFrom && dateTo && dateFrom > dateTo) { setError(t("filters.invalidDates")); return; }
    setExporting(format);
    setError("");
    try {
      const response = await fetch(
        `${API_URL}/reports/${kind}/export?${exportQuery(format)}`,
        { credentials: "include" },
      );
      if (!response.ok) {
        const body = await response
          .json()
          .catch(() => ({ detail: t("common.loadFailed") }));
        throw new Error(body.detail);
      }
      const blob = await response.blob();
      const url = URL.createObjectURL(blob);
      const anchor = document.createElement("a");
      anchor.href = url;
      anchor.download = `simpas-${kind}-${isoDate(new Date())}.${format}`;
      anchor.click();
      URL.revokeObjectURL(url);
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.loadFailed"),
      );
    } finally {
      setExporting("");
    }
  }

  function printReport() {
    if (dateFrom && dateTo && dateFrom > dateTo) { setError(t("filters.invalidDates")); return; }
    setError("");
    const url = `${API_URL}/reports/${kind}/export?${exportQuery("pdf", "inline")}`;
    const printWindow = window.open(url, "_blank");
    if (!printWindow) {
      setError(t("report.popupBlocked"));
      return;
    }
    printWindow.opener = null;
  }

  function renderValue(column: string, value: unknown) {
    if (value === null || value === undefined || value === "") return "—";
    if (["tanggal", "periode_mulai", "periode_sampai"].includes(column))
      return formatDate(String(value), {
        dateStyle: "medium",
        timeStyle: column === "tanggal" ? "short" : undefined,
      });
    if (typeof value === "number") {
      const number = formatNumber(value);
      return column === "total_nilai" ? `Rp ${number}` : number;
    }
    const translated = t(`report.value.${String(value)}`);
    if (["status", "jenis", "algoritma"].includes(column))
      return (
        <span
          className={`badge ${String(value).includes("BATAL") || value === "GAGAL" ? "inactive" : "blue"}`}
        >
          {translated.startsWith("report.value.")
            ? String(value).replaceAll("_", " ")
            : translated}
        </span>
      );
    return String(value);
  }

  const statuses = STATUS_OPTIONS[kind] ?? [];
  const showWarehouse = kind !== "predictions";
  const visibleColumns = SUMMARY_COLUMNS[kind].filter((column) => data.columns.includes(column));
  return (
    <>
      <div className="page-head report-page-head">
        <div>
          <h2>{t(`report.${kind}.title`)}</h2>
          <p>{t(`report.${kind}.description`)}</p>
        </div>
        <div className="report-export-actions">
          <button
            className="button button-ghost"
            disabled={Boolean(exporting)}
            onClick={() => void exportFile("csv")}
          >
            <Icon name="download" />
            {exporting === "csv" ? t("report.exporting") : "CSV"}
          </button>
          <button
            className="button button-primary"
            disabled={Boolean(exporting)}
            onClick={() => void exportFile("pdf")}
          >
            <Icon name="download" />
            {exporting === "pdf" ? t("report.exporting") : "PDF"}
          </button>
          <button
            className="button button-ghost"
            disabled={Boolean(exporting)}
            onClick={printReport}
          >
            <Icon name="print" />
            {t("report.print")}
          </button>
        </div>
      </div>
      <section className="panel report-panel">
        <div className="report-filters">
          <FilterField label={t("common.search")} className="filter-search">
            <div className="search-box">
              <Icon name="search" />
              <input
                className="input"
                value={search}
                onChange={(event) => setSearch(event.target.value)}
                placeholder={t("report.search")}
              />
            </div>
          </FilterField>
          <div className="report-date-filters">
            <FilterField label={t("report.dateFrom")}>
              <input
                className="input"
                type="date"
                max={dateTo || undefined}
                value={dateFrom}
                onChange={(event) => setDateFrom(event.target.value)}
              />
            </FilterField>
            <FilterField label={t("report.dateTo")}>
              <input
                className="input"
                type="date"
                min={dateFrom || undefined}
                value={dateTo}
                onChange={(event) => setDateTo(event.target.value)}
              />
            </FilterField>
          </div>
          <div className="report-dimension-filters">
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
            {showWarehouse ? (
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
            ) : null}
            {statuses.length ? (
              <FilterField label={t("common.status")}>
                <select
                  className="input"
                  value={status}
                  onChange={(event) => setStatus(event.target.value)}
                >
                  <option value="">{t("common.allStatuses")}</option>
                  {statuses.map((item) => (
                    <option value={item} key={item}>
                      {t(`report.value.${item}`)}
                    </option>
                  ))}
                </select>
              </FilterField>
            ) : null}
            {kind === "iot" ? (
              <FilterField label={t("comparison.source")}>
                <select
                  className="input"
                  value={source}
                  onChange={(event) => setSource(event.target.value)}
                >
                  <option value="">{t("common.all")}</option>
                  <option value="IOT">IOT</option>
                  <option value="SIMULASI">SIMULASI</option>
                  <option value="MANUAL">MANUAL</option>
                </select>
              </FilterField>
            ) : null}
          </div>
        </div>
        <DatePresets onChange={(from, to) => { setDateFrom(from); setDateTo(to); }} />
        <FilterTools filters={filters} displayValues={{ product: options.products.find((item) => String(item.id_produk) === product)?.nama_produk, warehouse: options.warehouses.find((item) => String(item.id_gudang) === warehouse)?.nama_gudang }} sortOptions={[{ value: "asc", label: t("filters.ascending") }, { value: "desc", label: t("filters.descending") }]} />
        {error ? <div className="error-box table-error">{error}</div> : null}
        <div className="report-count">
          <span>{t("report.preview")}</span>
          <strong>
            {formatNumber(data.total)} {t("report.rows")}
          </strong>
        </div>
        <div className="table-wrap">
          {loading ? (
            <div className="loading-state">{t("common.loading")}</div>
          ) : data.items.length ? (
            <table className="data-table report-table">
              <thead>
                <tr>
                  <th>No.</th>
                  {visibleColumns.map((column) => (
                    <th key={column}>{t(`report.column.${column}`)}</th>
                  ))}
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {data.items.map((row, index) => (
                  <tr key={`${page}-${index}`}>
                    <td>{(page - 1) * pageSize + index + 1}</td>
                    {visibleColumns.map((column) => (
                      <td key={column}>{renderValue(column, row[column])}</td>
                    ))}
                    <td><button className="button button-ghost report-detail-button" onClick={() => setSelectedRow(row)}><Icon name="eye" /> {t("common.detail")}</button></td>
                  </tr>
                ))}
              </tbody>
            </table>
          ) : (
            <div className="empty-state">
              <Icon name="log" />
              <strong>{t("report.empty")}</strong>
              <span>{t("report.emptyHint")}</span>
            </div>
          )}
        </div>
        <Pagination
          total={data.total}
          page={page}
          pages={data.total_pages}
          pageSize={pageSize}
          onPage={setPage}
          onPageSize={setPageSize}
        />
      </section>
      {selectedRow ? <Modal title={t("report.detailTitle")} subtitle={t(`report.${kind}.description`)} onClose={() => setSelectedRow(null)} wide actions={<button className="button button-primary" onClick={() => setSelectedRow(null)}>{t("common.close")}</button>}>
        <div className="report-detail-grid">{data.columns.map((column) => <div key={column}><span>{t(`report.column.${column}`)}</span><div>{renderValue(column, selectedRow[column])}</div></div>)}</div>
      </Modal> : null}
    </>
  );
}
