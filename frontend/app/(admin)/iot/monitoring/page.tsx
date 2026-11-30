"use client";

import { useListFilters } from "@/lib/useListFilters";
import { FilterTools } from "@/components/FilterTools";
import { useEffect, useState } from "react";
import { Icon } from "@/components/Icons";
import { Modal } from "@/components/Modal";
import { FilterField } from "@/components/FilterField";
import { Pagination } from "@/components/Pagination";
import { api } from "@/lib/api";
import { useI18n } from "@/i18n/I18nProvider";

type Warehouse = { id_gudang: number; nama_gudang: string };
type Sensor = {
  id_sensor: number;
  kode_sensor: string;
  nama_sensor: string;
  nama_jenis: string;
  satuan_ukur: string | null;
  kode_perangkat: string;
  nama_perangkat: string;
  status_perangkat: string;
  id_gudang: number;
  nama_gudang: string;
  nilai: number | null;
  waktu_baca: string | null;
  waktu_diterima: string | null;
  sumber_data: string | null;
  status_pembacaan: "OK" | "ERROR" | "NO_DATA" | null;
  message_id: string | null;
  nilai_minimum: number | null;
  nilai_maksimum: number | null;
  status: string;
};
type Trend = {
  waktu: string;
  rata_rata: number;
  minimum: number;
  maksimum: number;
  jumlah_pembacaan: number;
};
type Reading = {
  id_pembacaan: number;
  waktu_baca: string;
  nilai: number | null;
  nilai_raw: number | null;
  sumber_data: string;
  status_pembacaan: "OK" | "ERROR" | "NO_DATA";
  message_id: string | null;
  id_sensor: number;
  kode_sensor: string;
  nama_sensor: string;
  nama_jenis: string;
  satuan_ukur: string | null;
  kode_perangkat: string;
  id_gudang: number;
  nama_gudang: string;
};
type ReadingPage = { items: Reading[]; total: number; total_pages: number };

export default function Monitoring() {
  const { t, locale, formatDate, formatNumber } = useI18n();
  const [warehouses, setWarehouses] = useState<Warehouse[]>([]);
  const filters = useListFilters({ warehouse: "", sensorFilter: "", source: "", page: 1, pageSize: 10 });
  const [warehouse, setWarehouse] = filters.field("warehouse");
  const [sensors, setSensors] = useState<Sensor[]>([]);
  const [trend, setTrend] = useState<Trend[]>([]);
  const [readings, setReadings] = useState<Reading[]>([]);
  const [selected, setSelected] = useState<Sensor | null>(null);
  const [sensorFilter, setSensorFilter] = filters.field("sensorFilter");
  const [source, setSource] = filters.field("source");
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const [pages, setPages] = useState(0);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [readingsLoading, setReadingsLoading] = useState(true);
  const [error, setError] = useState("");
  const [updatedAt, setUpdatedAt] = useState<Date | null>(null);
  useEffect(() => {
    api<Warehouse[]>("/warehouses")
      .then(setWarehouses)
      .catch(() => null);
  }, []);
  useEffect(() => {
    let active = true;
    async function loadTelemetry() {
      if (!filters.ready) return;
      setLoading(true);
      try {
        const suffix = warehouse ? `?warehouse_id=${warehouse}` : "";
        const [sensorData, trendData] = await Promise.all([
          api<Sensor[]>(`/iot/overview${suffix}`),
          api<Trend[]>(`/iot/temperature-trend${suffix}`),
        ]);
        if (active) {
          setSensors(sensorData);
          setTrend(trendData);
          setUpdatedAt(new Date());
          setError("");
        }
      } catch (reason) {
        if (active)
          setError(
            reason instanceof Error ? reason.message : t("iot.telemetryLoadFailed"),
          );
      } finally {
        if (active) setLoading(false);
      }
    }
    loadTelemetry();
    const timer = window.setInterval(loadTelemetry, 15000);
    return () => {
      active = false;
      window.clearInterval(timer);
    };
  }, [filters.ready, warehouse, t]);
  useEffect(() => {
    let active = true;
    if (!filters.ready) return;
    setReadingsLoading(true);
    const params = new URLSearchParams({
      page: String(page),
      page_size: String(pageSize),
    });
    if (warehouse) params.set("warehouse_id", warehouse);
    if (sensorFilter) params.set("sensor_id", sensorFilter);
    if (source) params.set("source", source);
    api<ReadingPage>(`/iot/readings?${params}`)
      .then((result) => {
        if (active) {
          setReadings(result.items);
          setTotal(result.total);
          setPages(result.total_pages);
        }
      })
      .catch((reason) => {
        if (active)
          setError(
            reason instanceof Error ? reason.message : t("iot.readingsLoadFailed"),
          );
      })
      .finally(() => {
        if (active) setReadingsLoading(false);
      });
    return () => {
      active = false;
    };
  }, [filters.ready, warehouse, sensorFilter, source, page, pageSize, t]);
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("iot.telemetryTitle")}</h2>
          <p>{t("iot.telemetryDescription")}</p>
        </div>
        <div className="telemetry-head-actions">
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
        </div>
      </div>
      {error ? <div className="error-box">{error}</div> : null}
      <section className="stats-grid">
        {loading ? (
          <div className="panel loading-state form-span">
            {t("iot.loadingLatest")}
          </div>
        ) : sensors.length ? (
          sensors.map((sensor) => (
            <button
              key={sensor.id_sensor}
              onClick={() => setSelected(sensor)}
              className={`panel sensor-tile telemetry-card ${["PERINGATAN", "SENSOR_ERROR"].includes(sensor.status) ? "warning" : ""}`}
            >
              <span>{sensor.nama_sensor}</span>
              <strong>
                {sensor.nilai === null
                  ? "—"
                  : `${formatNumber(Number(sensor.nilai))} ${sensor.satuan_ukur ?? ""}`}
              </strong>
              <em />
              <small className="muted">
                {sensor.nama_gudang} ·{" "}
                {sensor.status === "SENSOR_ERROR"
                  ? t("iot.sensorError")
                  : sensor.nilai === null
                    ? t("comparison.noReading")
                    : sensor.status.replaceAll("_", " ")}
              </small>
            </button>
          ))
        ) : (
          <div className="panel empty-state form-span">
            <Icon name="radio" />
            <strong>{t("iot.noSensors")}</strong>
            <span>{t("iot.noSensorsHint")}</span>
          </div>
        )}
      </section>
      <section className="panel chart-panel telemetry-chart-panel">
        <header className="panel-head">
          <div>
            <h3>{t("iot.temperatureTrend")}</h3>
            <p>{t("iot.temperatureTrendHint")}</p>
          </div>
          <span className="mono muted chart-updated">
            {updatedAt
              ? t("iot.updated", { time: updatedAt.toLocaleTimeString(locale === "id" ? "id-ID" : "en-GB", { hour: "2-digit", minute: "2-digit", second: "2-digit" }) })
              : "—"}
          </span>
        </header>
        <TemperatureChart data={trend} loading={loading} />
      </section>
      <section className="panel telemetry-readings">
        <header className="panel-head">
          <div>
            <h3>{t("iot.readingHistory")}</h3>
            <p>{t("iot.readingHistoryHint")}</p>
          </div>
          <span className="badge blue">{total} {t("report.rows")}</span>
        </header>
        <div className="reading-filters">
          <FilterField label={t("iot.sensor")}>
            <select
              className="input"
              value={sensorFilter}
              onChange={(event) => setSensorFilter(event.target.value)}
            >
              <option value="">{t("iot.allSensors")}</option>
              {sensors.map((item) => (
                <option key={item.id_sensor} value={item.id_sensor}>
                  {item.kode_sensor} · {item.nama_sensor}
                </option>
              ))}
            </select>
          </FilterField>
          <FilterField label={t("comparison.source")}>
            <select
              className="input"
              value={source}
              onChange={(event) => setSource(event.target.value)}
            >
              <option value="">{t("iot.allSources")}</option>
              <option value="IOT">IoT</option>
              <option value="SIMULASI">{t("iot.simulation")}</option>
              <option value="MANUAL">{t("iot.manual")}</option>
            </select>
          </FilterField>
        </div>
        <FilterTools filters={filters} displayValues={{ warehouse: warehouses.find((item) => String(item.id_gudang) === warehouse)?.nama_gudang, sensorFilter: sensors.find((item) => String(item.id_sensor) === sensorFilter)?.kode_sensor }} />
        <div className="table-wrap">
          {readingsLoading ? (
            <div className="loading-state">{t("iot.loadingReadings")}</div>
          ) : readings.length ? (
            <table className="data-table">
              <thead>
                <tr>
                  <th>{t("iot.time")}</th>
                  <th>{t("iot.sensor")}</th>
                  <th>{t("iot.type")}</th>
                  <th>{t("inventory.warehouse")}</th>
                  <th>{t("iot.value")}</th>
                  <th>{t("iot.rawValue")}</th>
                  <th>{t("common.status")}</th>
                  <th>{t("comparison.source")}</th>
                </tr>
              </thead>
              <tbody>
                {readings.map((item) => (
                  <tr key={item.id_pembacaan}>
                    <td className="mono">
                      {new Date(item.waktu_baca).toLocaleString(locale === "id" ? "id-ID" : "en-GB", {
                        dateStyle: "medium",
                        timeStyle: "medium",
                      })}
                    </td>
                    <td>
                      <strong className="table-primary">
                        {item.nama_sensor}
                      </strong>
                      <small className="product-code">{item.kode_sensor}</small>
                    </td>
                    <td>{item.nama_jenis}</td>
                    <td>{item.nama_gudang}</td>
                    <td className="mono">
                      {item.nilai === null
                        ? "—"
                        : `${formatNumber(Number(item.nilai))} ${item.satuan_ukur ?? ""}`}
                    </td>
                    <td>
                      <span className={`badge ${item.status_pembacaan === "OK" ? "green" : "inactive"}`}>
                        {item.status_pembacaan === "OK"
                          ? t("iot.readingOk")
                          : item.status_pembacaan === "ERROR"
                            ? t("iot.readingError")
                            : t("iot.noData")}
                      </span>
                    </td>
                    <td className="mono">
                      {item.nilai_raw === null
                        ? "—"
                        : formatNumber(Number(item.nilai_raw))}
                    </td>
                    <td>
                      <span className="badge blue">{item.sumber_data}</span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          ) : (
            <div className="empty-state">
              <Icon name="database" />
              <strong>{t("iot.noStoredReadings")}</strong>
              <span>{t("iot.noStoredReadingsHint")}</span>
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
          title={selected.nama_sensor}
          subtitle={`${selected.kode_sensor} · ${selected.nama_gudang}`}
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
              label={t("iot.latestReading")}
              value={
                selected.nilai === null
                  ? t("comparison.noReading")
                  : `${formatNumber(Number(selected.nilai))} ${selected.satuan_ukur ?? ""}`
              }
            />
            <Detail
              label={t("common.status")}
              value={selected.status === "SENSOR_ERROR" ? t("iot.sensorError") : selected.status.replaceAll("_", " ")}
            />
            <Detail
              label={t("iot.device")}
              value={`${selected.kode_perangkat} · ${selected.status_perangkat}`}
            />
            <Detail label={t("comparison.source")} value={selected.sumber_data ?? "—"} />
            <Detail
              label={t("iot.readingTime")}
              value={
                selected.waktu_baca
                  ? formatDate(selected.waktu_baca, { dateStyle: "medium", timeStyle: "medium" })
                  : "—"
              }
            />
            <Detail
              label={t("iot.threshold")}
              value={`${selected.nilai_minimum ?? "—"} ${t("iot.to")} ${selected.nilai_maksimum ?? "—"} ${selected.satuan_ukur ?? ""}`}
            />
          </div>
        </Modal>
      ) : null}
    </>
  );
}

function TemperatureChart({
  data,
  loading,
}: {
  data: Trend[];
  loading: boolean;
}) {
  const { t, locale, formatNumber } = useI18n();
  if (loading) return <div className="loading-state">{t("iot.loadingTemperature")}</div>;
  if (!data.length)
    return (
      <div className="chart-empty">
        <Icon name="trend" />
        <strong>{t("iot.noTemperature")}</strong>
        <span>{t("iot.noTemperatureHint")}</span>
      </div>
    );
  const values = data.map((item) => Number(item.rata_rata));
  const low = Math.min(...values);
  const high = Math.max(...values);
  const range = Math.max(1, high - low);
  const points = data
    .map(
      (item, index) =>
        `${data.length === 1 ? 450 : (index / (data.length - 1)) * 880 + 10},${200 - ((Number(item.rata_rata) - low) / range) * 170}`,
    )
    .join(" ");
  return (
    <div className="temperature-chart">
      <svg
        viewBox="0 0 900 230"
        preserveAspectRatio="none"
        role="img"
        aria-label={t("iot.temperatureChartLabel")}
      >
        <path
          className="grid-line"
          d="M10 30H890M10 85H890M10 140H890M10 200H890"
        />
        <polyline className="line-cyan" points={points} />
      </svg>
      <div className="chart-range">
        <span>
          {new Date(data[0].waktu).toLocaleString(locale === "id" ? "id-ID" : "en-GB", {
            hour: "2-digit",
            minute: "2-digit",
          })}
        </span>
        <strong>
          {formatNumber(low)}–{formatNumber(high)} °C
        </strong>
        <span>
          {new Date(data[data.length - 1].waktu).toLocaleString(locale === "id" ? "id-ID" : "en-GB", {
            hour: "2-digit",
            minute: "2-digit",
          })}
        </span>
      </div>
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
