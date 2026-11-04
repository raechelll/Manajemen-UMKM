"use client";

import { FormEvent, useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { Icon } from "@/components/Icons";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";

type Option = {
  id_model: number;
  nama_model: string;
  algoritma: string;
  versi: string;
};
type Product = { id_produk: number; kode_produk: string; nama_produk: string };
type Options = { models: Option[]; products: Product[] };

function isoDate(date: Date) {
  return date.toISOString().slice(0, 10);
}

export default function RunPredictionPage() {
  const { t } = useI18n();
  const router = useRouter();
  const [options, setOptions] = useState<Options>({ models: [], products: [] });
  const [form, setForm] = useState({
    id_model: "",
    id_produk: "",
    data_mulai: isoDate(new Date(Date.now() - 90 * 86400000)),
    data_sampai: isoDate(new Date()),
    horizon_hari: "30",
  });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  useEffect(() => {
    api<Options>("/analytics/options")
      .then((data) => {
        setOptions(data);
        setForm((value) => ({
          ...value,
          id_model: value.id_model || String(data.models[0]?.id_model ?? ""),
        }));
      })
      .catch((reason) =>
        setError(
          reason instanceof Error ? reason.message : t("common.loadFailed"),
        ),
      );
  }, [t]);
  async function submit(event: FormEvent) {
    event.preventDefault();
    setLoading(true);
    setError("");
    try {
      await api("/analytics/run", {
        method: "POST",
        body: JSON.stringify({
          id_model: Number(form.id_model),
          id_produk: form.id_produk ? Number(form.id_produk) : null,
          data_mulai: form.data_mulai,
          data_sampai: form.data_sampai,
          horizon_hari: Number(form.horizon_hari),
        }),
      });
      router.push("/analytics/results");
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.saveFailed"),
      );
    } finally {
      setLoading(false);
    }
  }
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("analytics.runTitle")}</h2>
          <p>{t("analytics.runDescription")}</p>
        </div>
      </div>
      <section className="panel analytics-run-panel">
        <div className="analytics-flow">
          <span>{t("analytics.flowSales")}</span>
          <Icon name="send" />
          <span>{t("analytics.flowProcess")}</span>
          <Icon name="send" />
          <span>{t("analytics.flowForecast")}</span>
        </div>
        <form onSubmit={submit} className="form-grid">
          {error ? <div className="error-box form-span">{error}</div> : null}
          <div className="field">
            <label>{t("analytics.model")}</label>
            <select
              className="input"
              required
              value={form.id_model}
              onChange={(event) =>
                setForm({ ...form, id_model: event.target.value })
              }
            >
              {options.models.map((item) => (
                <option key={item.id_model} value={item.id_model}>
                  {item.nama_model} · {item.versi}
                </option>
              ))}
            </select>
          </div>
          <div className="field">
            <label>{t("analytics.product")}</label>
            <select
              className="input"
              value={form.id_produk}
              onChange={(event) =>
                setForm({ ...form, id_produk: event.target.value })
              }
            >
              <option value="">{t("analytics.allProducts")}</option>
              {options.products.map((item) => (
                <option key={item.id_produk} value={item.id_produk}>
                  {item.kode_produk} · {item.nama_produk}
                </option>
              ))}
            </select>
          </div>
          <div className="field">
            <label>{t("common.dateFrom")}</label>
            <input
              className="input"
              type="date"
              required
              value={form.data_mulai}
              onChange={(event) =>
                setForm({ ...form, data_mulai: event.target.value })
              }
            />
          </div>
          <div className="field">
            <label>{t("common.dateTo")}</label>
            <input
              className="input"
              type="date"
              required
              value={form.data_sampai}
              onChange={(event) =>
                setForm({ ...form, data_sampai: event.target.value })
              }
            />
          </div>
          <div className="field">
            <label>{t("analytics.horizon")}</label>
            <input
              className="input"
              type="number"
              min="1"
              max="365"
              required
              value={form.horizon_hari}
              onChange={(event) =>
                setForm({ ...form, horizon_hari: event.target.value })
              }
            />
          </div>
          <div className="form-span analytics-run-actions">
            <p>{t("analytics.realDataNotice")}</p>
            <button
              className="button button-primary"
              disabled={loading || !options.models.length}
            >
              {loading ? t("analytics.processing") : t("analytics.run")}
            </button>
          </div>
        </form>
      </section>
    </>
  );
}
