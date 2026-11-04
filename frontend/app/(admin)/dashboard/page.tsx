"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { Icon } from "@/components/Icons";
import { api } from "@/lib/api";
import type { Activity } from "@/lib/types";
import { useI18n } from "@/i18n/I18nProvider";

type Summary = {
  viewer_role: string;
  total_produk: number;
  total_supplier: number;
  total_stok: number;
  stok_menipis: number;
  stok_habis: number;
  pembelian_bulan_ini: number;
  penjualan_bulan_ini: number;
  sensor_aktif: number;
  sensor_bermasalah: number;
  perangkat_online: number;
  perangkat_offline: number;
  alert_aktif: number;
  produk_selisih_iot: number;
  rekomendasi_restok: number;
  pengguna_aktif: number;
  total_role: number;
  aktivitas_hari_ini: number;
};
type Trend = { tanggal: string; masuk: number; keluar: number };
type ReportPeriod = "weekly" | "monthly" | "yearly";
type ChartType = "bar" | "line" | "area";
type BusinessReport = {
  label: string;
  tanggal: string;
  pembelian: number;
  penjualan: number;
};
type Sensor = {
  id_sensor: number;
  nama_sensor: string;
  nama_jenis: string;
  satuan_ukur: string | null;
  nama_gudang: string;
  nilai: number | null;
  waktu_baca: string | null;
  sumber_data: string | null;
  status: string;
};
type LowStock = {
  id_produk: number;
  kode_produk: string;
  nama_produk: string;
  nama_gudang: string;
  stok_saat_ini: number;
  stok_minimum: number;
  satuan: string;
  status_stok: string;
};
type DemandForecast = { tanggal: string; actual: number; forecast: number };
type EnvironmentTrend = {
  waktu: string;
  suhu: number | null;
  kelembapan: number | null;
};
type IoTStock = {
  kode_produk: string;
  nama_produk: string;
  nama_gudang: string;
  stok_sistem: number;
  stok_fisik_iot: number;
  selisih_jumlah: number;
  selisih_persen: number;
  satuan: string;
  status_perbandingan: string;
  pembacaan_terakhir: string;
  sumber_data: string;
};
const initial: Summary = {
  viewer_role: "ADMIN",
  total_produk: 0,
  total_supplier: 0,
  total_stok: 0,
  stok_menipis: 0,
  stok_habis: 0,
  pembelian_bulan_ini: 0,
  penjualan_bulan_ini: 0,
  sensor_aktif: 0,
  sensor_bermasalah: 0,
  perangkat_online: 0,
  perangkat_offline: 0,
  alert_aktif: 0,
  produk_selisih_iot: 0,
  rekomendasi_restok: 0,
  pengguna_aktif: 0,
  total_role: 0,
  aktivitas_hari_ini: 0,
};
export default function Dashboard() {
  const { t, locale, formatNumber } = useI18n();
  const money = (value: number) =>
    new Intl.NumberFormat(locale === "id" ? "id-ID" : "en-GB", {
      style: "currency",
      currency: "IDR",
      maximumFractionDigits: 0,
    }).format(Number(value));
  const [summary, setSummary] = useState(initial);
  const [trend, setTrend] = useState<Trend[]>([]);
  const [sensors, setSensors] = useState<Sensor[]>([]);
  const [lowStock, setLowStock] = useState<LowStock[]>([]);
  const [logs, setLogs] = useState<Activity[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [reportPeriod, setReportPeriod] = useState<ReportPeriod>("monthly");
  const [chartType, setChartType] = useState<ChartType>("bar");
  const [report, setReport] = useState<BusinessReport[]>([]);
  const [demandForecast, setDemandForecast] = useState<DemandForecast[]>([]);
  const [environment, setEnvironment] = useState<EnvironmentTrend[]>([]);
  const [iotStock, setIotStock] = useState<IoTStock[]>([]);
  useEffect(() => {
    Promise.all([
      api<Summary>("/dashboard/summary"),
      api<Trend[]>("/dashboard/stock-trend"),
      api<Sensor[]>("/dashboard/latest-sensors"),
      api<LowStock[]>("/dashboard/low-stock"),
      api<Activity[]>("/activity-logs?limit=5").catch(() => []),
      api<DemandForecast[]>("/dashboard/demand-forecast"),
      api<EnvironmentTrend[]>("/dashboard/environment-trend"),
      api<IoTStock[]>("/dashboard/iot-stock-comparison"),
    ])
      .then(
        ([
          summaryData,
          trendData,
          sensorData,
          stockData,
          activityData,
          forecastData,
          environmentData,
          iotStockData,
        ]) => {
          setSummary(summaryData);
          setTrend(trendData);
          setSensors(sensorData);
          setLowStock(stockData);
          setLogs(activityData);
          setDemandForecast(forecastData);
          setEnvironment(environmentData);
          setIotStock(iotStockData);
        },
      )
      .catch((reason) =>
        setError(
          reason instanceof Error ? reason.message : t("common.loadFailed"),
        ),
      )
      .finally(() => setLoading(false));
  }, []);
  useEffect(() => {
    api<BusinessReport[]>(`/dashboard/business-report?period=${reportPeriod}`)
      .then(setReport)
      .catch((reason) =>
        setError(
          reason instanceof Error ? reason.message : t("common.loadFailed"),
        ),
      );
  }, [reportPeriod]);
  const statCatalog = {
    sales: {
      label: t("dashboard.monthSales"),
      value: money(summary.penjualan_bulan_ini),
      note: t("dashboard.salesNote"),
      icon: "trend",
      tone: "green",
    },
    purchases: {
      label: t("dashboard.monthPurchases"),
      value: money(summary.pembelian_bulan_ini),
      note: t("dashboard.purchaseNote"),
      icon: "cart",
      tone: "",
    },
    lowStock: {
      label: t("dashboard.lowStock"),
      value: summary.stok_menipis,
      note: t("dashboard.lowStockNote"),
      icon: "alert",
      tone: summary.stok_menipis ? "amber" : "green",
    },
    outOfStock: {
      label: t("dashboard.outOfStock"),
      value: summary.stok_habis,
      note: t("dashboard.outOfStockNote"),
      icon: "alert",
      tone: summary.stok_habis ? "amber" : "green",
    },
    restock: {
      label: t("dashboard.restock"),
      value: summary.rekomendasi_restok,
      note: t("dashboard.restockNote"),
      icon: "spark",
      tone: summary.rekomendasi_restok ? "amber" : "green",
    },
    alerts: {
      label: t("dashboard.activeAlerts"),
      value: summary.alert_aktif,
      note: t("dashboard.activeAlertsNote"),
      icon: "alert",
      tone: summary.alert_aktif ? "amber" : "green",
    },
    offlineDevices: {
      label: t("dashboard.offlineDevices"),
      value: summary.perangkat_offline,
      note: t("dashboard.offlineDevicesNote"),
      icon: "radio",
      tone: summary.perangkat_offline ? "amber" : "green",
    },
    activeUsers: {
      label: t("dashboard.activeUsers"),
      value: summary.pengguna_aktif,
      note: t("dashboard.activeUsersNote"),
      icon: "users",
      tone: "green",
    },
    roles: {
      label: t("dashboard.roles"),
      value: summary.total_role,
      note: t("dashboard.rolesNote"),
      icon: "shield",
      tone: "",
    },
    todayActivity: {
      label: t("dashboard.todayActivity"),
      value: summary.aktivitas_hari_ini,
      note: t("dashboard.todayActivityNote"),
      icon: "log",
      tone: "",
    },
  };
  const isSuperadmin = summary.viewer_role === "SUPERADMIN";
  const isOwner = summary.viewer_role === "OWNER";
  const primaryStats = isSuperadmin
    ? []
    : isOwner
      ? [statCatalog.sales, statCatalog.purchases]
      : [statCatalog.purchases, statCatalog.sales];
  const attentionStats = isSuperadmin
    ? []
    : isOwner
      ? [
          statCatalog.lowStock,
          statCatalog.outOfStock,
          statCatalog.restock,
          statCatalog.alerts,
        ]
      : [
          statCatalog.lowStock,
          statCatalog.outOfStock,
          statCatalog.offlineDevices,
          statCatalog.alerts,
        ];
  const systemStats = isSuperadmin
    ? [
        statCatalog.activeUsers,
        statCatalog.roles,
        statCatalog.todayActivity,
        statCatalog.offlineDevices,
        statCatalog.alerts,
        statCatalog.restock,
      ]
    : [];
  const discrepantStock = iotStock.filter(
    (item) => item.status_perbandingan !== "NORMAL",
  );
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("dashboard.title")}</h2>
          <p>{t("dashboard.description")}</p>
        </div>
        <Link className="button button-primary button-sm" href="/inventory">
          <Icon name="boxes" /> {t("dashboard.viewInventory")}
        </Link>
      </div>
      {error ? <div className="error-box">{error}</div> : null}
      <section className="dashboard-kpi-stack">
        {primaryStats.length ? (
          <div className="dashboard-kpi-section">
            <div className="dashboard-section-label">
              <span>{t("dashboard.businessKpi")}</span>
              <small>{t("dashboard.businessKpiNote")}</small>
            </div>
            <div className="dashboard-primary-kpis">
              {primaryStats.map((item) => (
                <article className="panel stat-card kpi-primary" key={item.label}>
                  <div className="stat-card-top">
                    <span>{item.label}</span>
                    <div className={`stat-icon ${item.tone}`}>
                      <Icon name={item.icon} />
                    </div>
                  </div>
                  <strong>{loading ? "—" : item.value}</strong>
                  <small>{item.note}</small>
                </article>
              ))}
            </div>
          </div>
        ) : null}
        {attentionStats.length ? (
          <div className="dashboard-kpi-section">
            <div className="dashboard-section-label">
              <span>{t("dashboard.attentionKpi")}</span>
              <small>{t("dashboard.attentionKpiNote")}</small>
            </div>
            <div className="dashboard-attention-kpis">
              {attentionStats.map((item) => (
                <article className="panel stat-card" key={item.label}>
                  <div className="stat-card-top">
                    <span>{item.label}</span>
                    <div className={`stat-icon ${item.tone}`}>
                      <Icon name={item.icon} />
                    </div>
                  </div>
                  <strong>{loading ? "—" : item.value}</strong>
                  <small>{item.note}</small>
                </article>
              ))}
            </div>
          </div>
        ) : null}
        {systemStats.length ? (
          <div className="dashboard-kpi-section">
            <div className="dashboard-section-label">
              <span>{t("dashboard.systemKpi")}</span>
              <small>{t("dashboard.systemKpiNote")}</small>
            </div>
            <div className="dashboard-system-kpis">
              {systemStats.map((item) => (
                <article className="panel stat-card" key={item.label}>
                  <div className="stat-card-top">
                    <span>{item.label}</span>
                    <div className={`stat-icon ${item.tone}`}>
                      <Icon name={item.icon} />
                    </div>
                  </div>
                  <strong>{loading ? "—" : item.value}</strong>
                  <small>{item.note}</small>
                </article>
              ))}
            </div>
          </div>
        ) : null}
      </section>
      <section className="dashboard-overview-grid">
        <article className="panel dashboard-attention-panel">
          <header className="panel-head">
            <div>
              <h3>{t("dashboard.needsAttention")}</h3>
              <p>{t("dashboard.needsAttentionNote")}</p>
            </div>
            <Link href="/inventory/iot-comparison" className="text-link">
              {t("dashboard.viewAll")}
            </Link>
          </header>
          <div className="attention-summary-list">
            <Link href="/iot/devices" className="attention-summary-row">
              <span className={summary.perangkat_offline ? "warning" : "ok"}>
                <Icon name="radio" />
              </span>
              <div>
                <strong>{t("dashboard.offlineDevices")}</strong>
                <small>{t("dashboard.offlineDevicesNote")}</small>
              </div>
              <b>{loading ? "—" : summary.perangkat_offline}</b>
            </Link>
            <Link href="/inventory" className="attention-summary-row">
              <span
                className={
                  summary.stok_menipis + summary.stok_habis ? "warning" : "ok"
                }
              >
                <Icon name="package" />
              </span>
              <div>
                <strong>{t("dashboard.stockAttention")}</strong>
                <small>
                  {t("dashboard.stockAttentionNote", {
                    low: summary.stok_menipis,
                    out: summary.stok_habis,
                  })}
                </small>
              </div>
              <b>
                {loading ? "—" : summary.stok_menipis + summary.stok_habis}
              </b>
            </Link>
            <Link href="/iot/alerts" className="attention-summary-row">
              <span className={summary.alert_aktif ? "warning" : "ok"}>
                <Icon name="alert" />
              </span>
              <div>
                <strong>{t("dashboard.activeAlerts")}</strong>
                <small>{t("dashboard.activeAlertsNote")}</small>
              </div>
              <b>{loading ? "—" : summary.alert_aktif}</b>
            </Link>
          </div>
          <div className="physical-stock-check">
            <div className="physical-stock-check-head">
              <strong>{t("dashboard.physicalStockCheck")}</strong>
              <span
                className={`badge ${discrepantStock.length ? "amber" : ""}`}
              >
                {loading ? "—" : summary.produk_selisih_iot}
              </span>
            </div>
            {loading ? (
              <div className="compact-loading">{t("common.loading")}</div>
            ) : discrepantStock.length ? (
              <div className="physical-stock-list">
                {discrepantStock.slice(0, 3).map((item) => (
                  <div
                    className="physical-stock-row"
                    key={`${item.kode_produk}-${item.nama_gudang}`}
                  >
                    <div>
                      <strong>{item.nama_produk}</strong>
                      <small>{item.nama_gudang}</small>
                    </div>
                    <p>
                      {formatNumber(Number(item.stok_sistem))} {item.satuan}
                      <Icon name="arrow" />
                      {formatNumber(Number(item.stok_fisik_iot))} {item.satuan}
                    </p>
                    <span>
                      {formatNumber(Number(item.selisih_persen))}%
                    </span>
                  </div>
                ))}
              </div>
            ) : (
              <div className="physical-stock-empty">
                <Icon name="check" />
                <span>{t("dashboard.noIoTDifference")}</span>
              </div>
            )}
          </div>
        </article>
        <article className="panel dashboard-system-summary">
          <header className="panel-head">
            <div>
              <h3>{t("dashboard.systemSummary")}</h3>
              <p>{t("dashboard.systemSummaryNote")}</p>
            </div>
          </header>
          <div className="system-summary-list">
            <div>
              <Icon name="package" />
              <strong>{loading ? "—" : summary.total_produk}</strong>
              <span>{t("dashboard.totalProducts")}</span>
            </div>
            <div>
              <Icon name="truck" />
              <strong>{loading ? "—" : summary.total_supplier}</strong>
              <span>{t("dashboard.suppliers")}</span>
            </div>
            <div>
              <Icon name="pulse" />
              <strong>{loading ? "—" : summary.sensor_aktif}</strong>
              <span>{t("dashboard.activeSensors")}</span>
            </div>
            <div>
              <Icon name="radio" />
              <strong>
                {loading
                  ? "—"
                  : summary.perangkat_online + summary.perangkat_offline}
              </strong>
              <span>{t("dashboard.totalDevices")}</span>
            </div>
          </div>
          <div className="system-summary-status">
            <span>
              <i className="online" />
              {t("dashboard.devicesOnline", {
                count: summary.perangkat_online,
              })}
            </span>
            <span>
              <i className={summary.sensor_bermasalah ? "warning" : "online"} />
              {t("dashboard.sensorIssueNote", {
                count: summary.sensor_bermasalah,
              })}
            </span>
          </div>
        </article>
      </section>
      <section className="panel report-panel">
        <header className="panel-head">
          <div>
            <h3>
              {locale === "id"
                ? "Laporan pembelian dan penjualan"
                : "Purchase and sales report"}
            </h3>
            <p>
              {locale === "id"
                ? "Nilai transaksi berdasarkan periode yang dipilih"
                : "Transaction value for the selected period"}
            </p>
          </div>
          <div className="report-controls">
            <div
              className="period-switch"
              role="group"
              aria-label={t("dashboard.reportPeriod")}
            >
              {(["weekly", "monthly", "yearly"] as ReportPeriod[]).map(
                (period) => (
                  <button
                    type="button"
                    className={reportPeriod === period ? "active" : ""}
                    key={period}
                    onClick={() => setReportPeriod(period)}
                  >
                    {period === "weekly"
                      ? locale === "id"
                        ? "Mingguan"
                        : "Weekly"
                      : period === "monthly"
                        ? locale === "id"
                          ? "Bulanan"
                          : "Monthly"
                        : locale === "id"
                          ? "Tahunan"
                          : "Yearly"}
                  </button>
                ),
              )}
            </div>
            <div
              className="chart-type-switch"
              role="group"
              aria-label={locale === "id" ? "Jenis diagram" : "Chart type"}
            >
              {(["bar", "line", "area"] as ChartType[]).map((type) => (
                <button
                  type="button"
                  className={chartType === type ? "active" : ""}
                  key={type}
                  onClick={() => setChartType(type)}
                >
                  {type === "bar"
                    ? locale === "id"
                      ? "Batang"
                      : "Bar"
                    : type === "line"
                      ? locale === "id"
                        ? "Garis"
                        : "Line"
                      : locale === "id"
                        ? "Area"
                        : "Area"}
                </button>
              ))}
            </div>
          </div>
        </header>
        <BusinessChart
          data={report}
          money={money}
          locale={locale}
          type={chartType}
        />
      </section>
      <section className="dashboard-chart-grid">
        <article className="panel chart-panel">
          <header className="panel-head">
            <div>
              <h3>{t("dashboard.demandForecast")}</h3>
              <p>{t("dashboard.demandForecastNote")}</p>
            </div>
            <Link href="/analytics/results" className="text-link">
              {t("dashboard.viewAll")}
            </Link>
          </header>
          <ComparisonBars
            empty={t("dashboard.noForecast")}
            firstLabel={t("dashboard.actualDemand")}
            secondLabel={t("dashboard.forecast")}
            data={demandForecast.map((item) => ({
              label: new Date(`${item.tanggal}T00:00:00`).toLocaleDateString(
                locale === "id" ? "id-ID" : "en-GB",
                { day: "2-digit", month: "short" },
              ),
              first: Number(item.actual),
              second: Number(item.forecast),
            }))}
          />
        </article>
        <article className="panel chart-panel">
          <header className="panel-head">
            <div>
              <h3>{t("dashboard.environmentTrend")}</h3>
              <p>{t("dashboard.environmentTrendNote")}</p>
            </div>
            <Link href="/iot/monitoring" className="text-link">
              {t("dashboard.openMonitoring")}
            </Link>
          </header>
          <ComparisonBars
            empty={t("dashboard.noEnvironment")}
            firstLabel={t("dashboard.temperature")}
            secondLabel={t("dashboard.humidity")}
            data={environment
              .filter((item) => item.suhu !== null || item.kelembapan !== null)
              .map((item) => ({
                label: new Date(item.waktu).toLocaleTimeString(
                  locale === "id" ? "id-ID" : "en-GB",
                  { hour: "2-digit", minute: "2-digit" },
                ),
                first: Number(item.suhu ?? 0),
                second: Number(item.kelembapan ?? 0),
              }))}
          />
        </article>
      </section>
      <section className="panel chart-panel dashboard-iot-stock">
        <header className="panel-head">
          <div>
            <h3>{t("dashboard.systemVsPhysical")}</h3>
            <p>{t("dashboard.systemVsPhysicalNote")}</p>
          </div>
          <Link href="/inventory/iot-comparison" className="text-link">
            {t("dashboard.viewAll")}
          </Link>
        </header>
        <ComparisonBars
          empty={t("dashboard.noPhysicalStock")}
          firstLabel={t("comparison.systemStock")}
          secondLabel={t("comparison.physicalStock")}
          data={iotStock.map((item) => ({
            label: item.nama_produk,
            first: Number(item.stok_sistem),
            second: Number(item.stok_fisik_iot),
          }))}
        />
      </section>
      <section className="dashboard-grid">
        <article className="panel chart-panel">
          <header className="panel-head">
            <div>
              <h3>{t("dashboard.stockMovement")}</h3>
              <p>{t("dashboard.sevenDays")}</p>
            </div>
          </header>
          <StockChart data={trend} loading={loading} />
        </article>
        <article className="panel">
          <header className="panel-head">
            <div>
              <h3>{t("dashboard.latestSensors")}</h3>
              <p>{t("dashboard.latestStored")}</p>
            </div>
            <Link href="/iot/monitoring" className="text-link">
              {t("dashboard.openMonitoring")}
            </Link>
          </header>
          <div className="sensor-board">
            {loading ? (
              <div className="loading-state form-span">
                {t("dashboard.loadingReadings")}
              </div>
            ) : sensors.length ? (
              sensors.slice(0, 4).map((sensor) => (
                <div
                  className={`sensor-tile ${sensor.status === "PERINGATAN" ? "warning" : ""}`}
                  key={sensor.id_sensor}
                >
                  <span>{sensor.nama_sensor}</span>
                  <strong>
                    {sensor.nilai === null
                      ? "—"
                      : `${formatNumber(Number(sensor.nilai))} ${sensor.satuan_ukur ?? ""}`}
                  </strong>
                  <em />
                  <small className="muted">
                    {sensor.nilai === null
                      ? t("dashboard.noReading")
                      : `${sensor.nama_gudang} · ${sensor.sumber_data}`}
                  </small>
                </div>
              ))
            ) : (
              <div className="empty-state form-span">
                {t("dashboard.noSensors")}
              </div>
            )}
          </div>
        </article>
      </section>
      <section className="dashboard-grid">
        <article className="panel">
          <header className="panel-head">
            <div>
              <h3>{t("dashboard.stockAttention")}</h3>
              <p>{t("dashboard.fromMovements")}</p>
            </div>
            <Link href="/inventory" className="text-link">
              {t("dashboard.viewAll")}
            </Link>
          </header>
          {lowStock.length ? (
            <div className="table-wrap">
              <table className="data-table">
                <thead>
                  <tr>
                    <th>{t("inventory.product")}</th>
                    <th>{t("inventory.warehouse")}</th>
                    <th>{t("inventory.currentStock")}</th>
                    <th>{t("inventory.minimumStock")}</th>
                    <th>{t("common.status")}</th>
                  </tr>
                </thead>
                <tbody>
                  {lowStock.map((item) => (
                    <tr key={`${item.id_produk}-${item.nama_gudang}`}>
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
                        {formatNumber(Number(item.stok_saat_ini))} {item.satuan}
                      </td>
                      <td>
                        {formatNumber(Number(item.stok_minimum))} {item.satuan}
                      </td>
                      <td>
                        <span
                          className={`badge ${item.status_stok === "HABIS" ? "inactive" : "amber"}`}
                        >
                          {stockStatus(item.status_stok, t)}
                        </span>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          ) : (
            <div className="empty-state">{t("dashboard.noLowStock")}</div>
          )}
        </article>
        <article className="panel">
          <header className="panel-head">
            <div>
              <h3>{t("dashboard.latestActivity")}</h3>
              <p>{t("dashboard.activityTrail")}</p>
            </div>
            <Link href="/activity-logs" className="text-link">
              {t("dashboard.viewAll")}
            </Link>
          </header>
          <div className="activity-list">
            {logs.length ? (
              logs.map((log) => (
                <div className="activity-row" key={log.id_log}>
                  <span className="activity-dot" />
                  <div>
                    <strong>
                      {log.actor} · {log.aksi.replaceAll("_", " ")}
                    </strong>
                    <p>{log.detail}</p>
                  </div>
                  <time>
                    {new Date(log.dibuat_pada).toLocaleTimeString(
                      locale === "id" ? "id-ID" : "en-GB",
                      { hour: "2-digit", minute: "2-digit" },
                    )}
                  </time>
                </div>
              ))
            ) : (
              <div className="empty-state">{t("dashboard.noActivity")}</div>
            )}
          </div>
        </article>
      </section>
    </>
  );
}

function ComparisonBars({
  data,
  firstLabel,
  secondLabel,
  empty,
}: {
  data: { label: string; first: number; second: number }[];
  firstLabel: string;
  secondLabel: string;
  empty: string;
}) {
  if (!data.length)
    return (
      <div className="chart-empty">
        <Icon name="trend" />
        <strong>{empty}</strong>
      </div>
    );
  const maximum = Math.max(
    1,
    ...data.flatMap((item) => [item.first, item.second]),
  );
  return (
    <div>
      <div className="report-legend">
        <span>
          <i className="purchase" />
          {firstLabel}
        </span>
        <span>
          <i className="sales" />
          {secondLabel}
        </span>
      </div>
      <div className="comparison-bars">
        {data.map((item, index) => (
          <div className="comparison-bar-item" key={`${item.label}-${index}`}>
            <div>
              <i
                className="purchase"
                style={{
                  height: `${Math.max(2, (item.first / maximum) * 100)}%`,
                }}
                title={`${firstLabel}: ${item.first}`}
              />
              <i
                className="sales"
                style={{
                  height: `${Math.max(2, (item.second / maximum) * 100)}%`,
                }}
                title={`${secondLabel}: ${item.second}`}
              />
            </div>
            <span title={item.label}>{item.label}</span>
          </div>
        ))}
      </div>
    </div>
  );
}

function BusinessChart({
  data,
  money,
  locale,
  type,
}: {
  data: BusinessReport[];
  money: (value: number) => string;
  locale: string;
  type: ChartType;
}) {
  const maximum = Math.max(
    1,
    ...data.flatMap((item) => [Number(item.pembelian), Number(item.penjualan)]),
  );
  const width = 900;
  const height = 210;
  const padX = 30;
  const padY = 18;
  const points = (key: "pembelian" | "penjualan") =>
    data
      .map((item, index) => {
        const x =
          data.length === 1
            ? width / 2
            : padX +
              (index / Math.max(1, data.length - 1)) * (width - padX * 2);
        const y =
          height - padY - (Number(item[key]) / maximum) * (height - padY * 2);
        return `${x},${y}`;
      })
      .join(" ");
  const purchasePoints = points("pembelian");
  const salesPoints = points("penjualan");
  return (
    <div>
      <div className="report-legend">
        <span>
          <i className="purchase" />
          {locale === "id" ? "Pembelian" : "Purchases"}
        </span>
        <span>
          <i className="sales" />
          {locale === "id" ? "Penjualan" : "Sales"}
        </span>
      </div>
      {type === "bar" ? (
        <div className="business-chart">
          {data.map((item) => (
            <div className="business-chart-item" key={item.tanggal}>
              <div className="business-bars">
                <i
                  className="purchase"
                  style={{
                    height: `${Math.max(2, (Number(item.pembelian) / maximum) * 100)}%`,
                  }}
                  title={`${item.label}: ${money(item.pembelian)}`}
                />
                <i
                  className="sales"
                  style={{
                    height: `${Math.max(2, (Number(item.penjualan) / maximum) * 100)}%`,
                  }}
                  title={`${item.label}: ${money(item.penjualan)}`}
                />
              </div>
              <span>{item.label}</span>
            </div>
          ))}
        </div>
      ) : (
        <div className="business-line-chart">
          <svg viewBox={`0 0 ${width} ${height}`} role="img">
            {[0.25, 0.5, 0.75, 1].map((ratio) => (
              <line
                key={ratio}
                x1="0"
                x2={width}
                y1={height * ratio}
                y2={height * ratio}
                className="chart-grid-line"
              />
            ))}
            {type === "area" ? (
              <>
                <polygon
                  className="chart-area purchase"
                  points={`${padX},${height - padY} ${purchasePoints} ${width - padX},${height - padY}`}
                />
                <polygon
                  className="chart-area sales"
                  points={`${padX},${height - padY} ${salesPoints} ${width - padX},${height - padY}`}
                />
              </>
            ) : null}
            <polyline className="chart-line purchase" points={purchasePoints} />
            <polyline className="chart-line sales" points={salesPoints} />
          </svg>
          <div className="business-chart-labels">
            {data.map((item) => (
              <span key={item.tanggal}>{item.label}</span>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}

function StockChart({ data, loading }: { data: Trend[]; loading: boolean }) {
  const { t, locale } = useI18n();
  if (loading)
    return (
      <div className="loading-state">{t("dashboard.loadingMovement")}</div>
    );
  const maximum = Math.max(
    1,
    ...data.flatMap((item) => [Number(item.masuk), Number(item.keluar)]),
  );
  return (
    <div className="stock-chart">
      {data.map((item) => (
        <div className="stock-chart-day" key={item.tanggal}>
          <div className="stock-bars">
            <i
              className="incoming"
              style={{
                height: `${Math.max(2, (Number(item.masuk) / maximum) * 100)}%`,
              }}
              title={`${t("dashboard.incoming")} ${item.masuk}`}
            />
            <i
              className="outgoing"
              style={{
                height: `${Math.max(2, (Number(item.keluar) / maximum) * 100)}%`,
              }}
              title={`${t("dashboard.outgoing")} ${item.keluar}`}
            />
          </div>
          <span>
            {new Date(`${item.tanggal}T00:00:00`).toLocaleDateString(
              locale === "id" ? "id-ID" : "en-GB",
              { weekday: "short" },
            )}
          </span>
        </div>
      ))}
    </div>
  );
}

function stockStatus(status: string, t: (key: string) => string) {
  return status === "HABIS"
    ? t("inventory.out")
    : status === "MENIPIS"
      ? t("inventory.low")
      : t("inventory.safe");
}
