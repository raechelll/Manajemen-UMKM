"use client";

import { useEffect, useState } from "react";
import { Icon } from "@/components/Icons";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";

type Result = {
  id_proses_prediksi: number;
  id_produk: number;
  kode_produk: string;
  nama_produk: string;
  satuan: string;
  nama_model: string;
  algoritma: string;
  tanggal_proses: string;
  horizon_hari: number;
  forecast_total: number;
  periode_mulai: string;
  periode_sampai: string;
  data_mulai: string;
  data_sampai: string;
  evaluation_method: string;
  data_quality: string;
  jumlah_training: number;
  jumlah_testing: number;
  is_best_model: boolean;
  metrics: {
    baseline?: { mae: number; model_beats_baseline: boolean; mae_improvement_percent: number | null };
    mae: number;
    rmse: number;
    mape: number | null;
    wape: number | null;
    r2: number | null;
    data_quality: string;
    jumlah_training: number;
    jumlah_testing: number;
    historical_points: number;
    active_sales_days: number;
    possible_outlier_count: number;
    explanation_id: string;
    explanation_en: string;
  } | null;
};
type Point = { tanggal: string; nilai: number };
type Chart = { actual: Point[]; forecast: Point[] };

export default function PredictionResultsPage() {
  const { t, locale, formatDate, formatNumber } = useI18n();
  const [rows, setRows] = useState<Result[]>([]);
  const [chart, setChart] = useState<Chart | null>(null);
  const [selected, setSelected] = useState<Result | null>(null);
  const [error, setError] = useState("");
  useEffect(() => {
    api<Result[]>("/analytics/results")
      .then(setRows)
      .catch((reason) =>
        setError(
          reason instanceof Error ? reason.message : t("common.loadFailed"),
        ),
      );
  }, [t]);
  async function show(row: Result) {
    setSelected(row);
    setChart(
      await api<Chart>(
        `/analytics/chart/${row.id_proses_prediksi}/${row.id_produk}`,
      ),
    );
  }
  const points = chart
    ? [
        ...chart.actual.map((p) => ({ ...p, kind: "actual" })),
        ...chart.forecast.map((p) => ({ ...p, kind: "forecast" })),
      ]
    : [];
  const max = Math.max(...points.map((p) => Number(p.nilai)), 1);
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("analytics.resultsTitle")}</h2>
          <p>{t("analytics.resultsDescription")}</p>
        </div>
      </div>
      <section className="panel">
        {error ? <div className="error-box table-error">{error}</div> : null}
        <div className="table-wrap">
          <table className="data-table">
            <thead>
              <tr>
                <th>{t("analytics.product")}</th>
                <th>{t("analytics.model")}</th>
                <th>{t("analytics.period")}</th>
                <th>{t("analytics.forecast")}</th>
                <th>MAE</th>
                <th>RMSE</th>
                <th>MAPE</th>
                <th>WAPE</th>
                <th>R²</th>
                <th>{t("analytics.baseline")}</th>
                <th>{t("analytics.dataQuality")}</th>
                <th>{t("analytics.trainTest")}</th>
                <th>{t("common.actions")}</th>
              </tr>
            </thead>
            <tbody>
              {rows.map((row) => (
                <tr key={`${row.id_proses_prediksi}-${row.id_produk}`}>
                  <td>
                    <strong>{row.nama_produk}</strong>
                    <small className="product-code">{row.kode_produk}</small>
                  </td>
                  <td>
                    <strong>{row.nama_model}</strong>
                    {row.is_best_model ? (
                      <span className="badge blue analytics-best-badge">
                        {t("analytics.bestModel")}
                      </span>
                    ) : null}
                    {row.metrics ? (
                      <small className="analytics-explanation">
                        {locale === "id"
                          ? row.metrics.explanation_id
                          : row.metrics.explanation_en}
                      </small>
                    ) : null}
                  </td>
                  <td className="mono">
                    {formatDate(row.periode_mulai, { dateStyle: "medium" })} –{" "}
                    {formatDate(row.periode_sampai, { dateStyle: "medium" })}
                  </td>
                  <td>
                    <strong>
                      {formatNumber(Number(row.forecast_total))} {row.satuan}
                    </strong>
                  </td>
                  <td>{row.metrics ? formatNumber(row.metrics.mae) : "—"}</td>
                  <td>{row.metrics ? formatNumber(row.metrics.rmse) : "—"}</td>
                  <td>
                    {row.metrics?.mape == null
                      ? "—"
                      : `${formatNumber(row.metrics.mape)}%`}
                  </td>
                  <td>
                    {row.metrics?.wape == null
                      ? "—"
                      : `${formatNumber(row.metrics.wape)}%`}
                  </td>
                  <td>
                    {row.metrics?.r2 == null
                      ? "—"
                      : formatNumber(row.metrics.r2)}
                  </td>
                  <td>
                    {row.metrics?.baseline ? (
                      <>
                        <span>{t(row.metrics.baseline.model_beats_baseline ? "analytics.baselineBetter" : "analytics.baselineWorse")}</span>
                        <small className="analytics-quality-detail">
                          {t("analytics.baselineMae", { value: formatNumber(row.metrics.baseline.mae) })}
                        </small>
                      </>
                    ) : t("analytics.baselineUnavailable")}
                  </td>
                  <td>
                    <span className={`badge quality-${(row.metrics?.data_quality ?? row.data_quality ?? "minimal").toLowerCase()}`}>
                      {t(`analytics.quality.${row.metrics?.data_quality ?? row.data_quality ?? "MINIMAL"}`)}
                    </span>
                    {row.metrics ? (
                      <small className="analytics-quality-detail">
                        {t("analytics.pointsActive", {
                          points: row.metrics.historical_points,
                          active: row.metrics.active_sales_days,
                        })}
                      </small>
                    ) : null}
                  </td>
                  <td className="mono">
                    {formatNumber(row.metrics?.jumlah_training ?? row.jumlah_training)} / {formatNumber(row.metrics?.jumlah_testing ?? row.jumlah_testing)}
                    {row.metrics?.possible_outlier_count ? (
                      <small className="analytics-quality-detail">
                        {t("analytics.possibleOutliers", {
                          count: row.metrics.possible_outlier_count,
                        })}
                      </small>
                    ) : null}
                  </td>
                  <td>
                    <button
                      className="icon-button"
                      onClick={() => void show(row)}
                      title={t("analytics.showChart")}
                    >
                      <Icon name="trend" />
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
          {!rows.length ? (
            <div className="empty-state">
              <Icon name="trend" />
              <strong>{t("analytics.noResults")}</strong>
              <span>{t("analytics.noResultsHint")}</span>
            </div>
          ) : null}
        </div>
      </section>
      {selected && chart ? (
        <section className="panel analytics-chart-panel">
          <div className="panel-head">
            <div>
              <h3>{selected.nama_produk}</h3>
              <p>{t("analytics.actualVsForecast")}</p>
            </div>
            <div className="analytics-chart-legend">
              <span>
                <i className="actual" />
                {t("analytics.actual")}
              </span>
              <span>
                <i className="forecast" />
                {t("analytics.forecast")}
              </span>
            </div>
          </div>
          <div className="analytics-bars">
            {points.map((point, index) => (
              <div
                className={`analytics-bar ${point.kind}`}
                key={`${point.kind}-${point.tanggal}-${index}`}
                title={`${point.tanggal}: ${point.nilai}`}
              >
                <i
                  style={{
                    height: `${Math.max((Number(point.nilai) / max) * 100, 2)}%`,
                  }}
                />
                <span>
                  {formatDate(point.tanggal, {
                    day: "2-digit",
                    month: "short",
                  })}
                </span>
              </div>
            ))}
          </div>
        </section>
      ) : null}
    </>
  );
}
