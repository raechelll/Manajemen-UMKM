"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { Icon } from "@/components/Icons";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";

type Row = {
  id_produk: number;
  kode_produk: string;
  nama_produk: string;
  satuan: string;
  stok_saat_ini: number;
  forecast_total: number;
  horizon_hari: number;
  kekurangan: number;
};
export default function AnalyticsDashboard() {
  const { t, formatNumber } = useI18n();
  const [rows, setRows] = useState<Row[]>([]);
  const [error, setError] = useState("");
  useEffect(() => {
    api<{ items: Row[] }>("/analytics/dashboard")
      .then((data) => setRows(data.items))
      .catch((reason) =>
        setError(
          reason instanceof Error ? reason.message : t("common.loadFailed"),
        ),
      );
  }, [t]);
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("analytics.dashboardTitle")}</h2>
          <p>{t("analytics.dashboardDescription")}</p>
        </div>
        <Link className="button button-primary button-sm" href="/analytics/run">
          <Icon name="trend" />
          {t("analytics.run")}
        </Link>
      </div>
      {error ? <div className="error-box">{error}</div> : null}
      <section className="analytics-product-grid">
        {rows.map((row) => (
          <article className="panel analytics-product-card" key={row.id_produk}>
            <div>
              <h3>{row.nama_produk}</h3>
              <small>{row.kode_produk}</small>
            </div>
            <dl>
              <div>
                <dt>{t("inventory.currentStock")}</dt>
                <dd>
                  {formatNumber(Number(row.stok_saat_ini))} {row.satuan}
                </dd>
              </div>
              <div>
                <dt>
                  {t("analytics.forecastDays", { days: row.horizon_hari })}
                </dt>
                <dd>
                  {formatNumber(Number(row.forecast_total))} {row.satuan}
                </dd>
              </div>
              <div>
                <dt>{t("analytics.shortage")}</dt>
                <dd
                  className={
                    Number(row.kekurangan) > 0 ? "danger-text" : "safe-text"
                  }
                >
                  {formatNumber(Number(row.kekurangan))} {row.satuan}
                </dd>
              </div>
            </dl>
            <span
              className={`badge ${Number(row.kekurangan) > 0 ? "amber" : ""}`}
            >
              {Number(row.kekurangan) > 0
                ? t("analytics.restock")
                : t("analytics.sufficient")}
            </span>
          </article>
        ))}
      </section>
      {!rows.length ? (
        <section className="panel empty-state">
          <Icon name="trend" />
          <strong>{t("analytics.noDashboard")}</strong>
          <span>{t("analytics.noResultsHint")}</span>
        </section>
      ) : null}
    </>
  );
}
