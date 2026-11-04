"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { Icon } from "@/components/Icons";
import { Modal } from "@/components/Modal";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";

type Row = {
  id_rekomendasi: number;
  jumlah_disarankan: number;
  status: string;
  alasan: string;
  nama_produk: string;
  kode_produk: string;
  satuan: string;
  forecast_total: number;
  stok_saat_ini: number;
  stok_minimum: number;
  nama_supplier: string;
  harga_beli: number | null;
  lead_time_hari: number | null;
};
type Warehouse = { id_gudang: number; nama_gudang: string };
export default function RestockPage() {
  const { t, formatNumber } = useI18n();
  const router = useRouter();
  const [rows, setRows] = useState<Row[]>([]);
  const [warehouses, setWarehouses] = useState<Warehouse[]>([]);
  const [status, setStatus] = useState("");
  const [selected, setSelected] = useState<Row | null>(null);
  const [warehouse, setWarehouse] = useState("");
  const [confirm, setConfirm] = useState<
    "approve" | "reject" | "purchase" | null
  >(null);
  const [error, setError] = useState("");
  async function load() {
    try {
      const [data, options] = await Promise.all([
        api<Row[]>(`/analytics/restock${status ? `?status=${status}` : ""}`),
        api<{ warehouses: Warehouse[] }>("/analytics/options"),
      ]);
      setRows(data);
      setWarehouses(options.warehouses);
      setWarehouse(
        (value) => value || String(options.warehouses[0]?.id_gudang ?? ""),
      );
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.loadFailed"),
      );
    }
  }
  useEffect(() => {
    void load();
  }, [status]);
  function open(row: Row, action: "approve" | "reject" | "purchase") {
    setSelected(row);
    setConfirm(action);
    setError("");
  }
  async function execute() {
    if (!selected || !confirm) return;
    try {
      if (confirm === "purchase") {
        const result = await api<{ id_pembelian: number }>(
          `/analytics/restock/${selected.id_rekomendasi}/purchase`,
          {
            method: "POST",
            body: JSON.stringify({ id_gudang: Number(warehouse) }),
          },
        );
        router.push(`/purchases?open=${result.id_pembelian}`);
        return;
      }
      await api(`/analytics/restock/${selected.id_rekomendasi}/status`, {
        method: "POST",
        body: JSON.stringify({
          status: confirm === "approve" ? "DISETUJUI" : "DITOLAK",
        }),
      });
      setConfirm(null);
      setSelected(null);
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("common.saveFailed"),
      );
    }
  }
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("analytics.restockTitle")}</h2>
          <p>{t("analytics.restockDescription")}</p>
        </div>
      </div>
      <section className="panel">
        <div className="table-tools">
          <div className="filter-field">
            <span>{t("common.status")}</span>
            <select
              className="input"
              value={status}
              onChange={(event) => setStatus(event.target.value)}
            >
              <option value="">{t("common.allStatuses")}</option>
              {["BARU", "DISETUJUI", "DITOLAK", "DIPROSES"].map((value) => (
                <option key={value} value={value}>
                  {t(`analytics.restockStatus.${value}`)}
                </option>
              ))}
            </select>
          </div>
        </div>
        {error && !confirm ? (
          <div className="error-box table-error">{error}</div>
        ) : null}
        <div className="table-wrap">
          <table className="data-table">
            <thead>
              <tr>
                <th>{t("analytics.product")}</th>
                <th>{t("inventory.currentStock")}</th>
                <th>{t("analytics.forecast")}</th>
                <th>{t("inventory.minimumStock")}</th>
                <th>{t("analytics.recommended")}</th>
                <th>{t("analytics.supplier")}</th>
                <th>{t("common.status")}</th>
                <th>{t("common.actions")}</th>
              </tr>
            </thead>
            <tbody>
              {rows.map((row) => (
                <tr key={row.id_rekomendasi}>
                  <td>
                    <strong>{row.nama_produk}</strong>
                    <small className="product-code">{row.kode_produk}</small>
                  </td>
                  <td>
                    {formatNumber(Number(row.stok_saat_ini))} {row.satuan}
                  </td>
                  <td>
                    {formatNumber(Number(row.forecast_total))} {row.satuan}
                  </td>
                  <td>
                    {formatNumber(Number(row.stok_minimum))} {row.satuan}
                  </td>
                  <td>
                    <strong>
                      {formatNumber(Number(row.jumlah_disarankan))} {row.satuan}
                    </strong>
                  </td>
                  <td>
                    {row.nama_supplier}
                    <small>
                      {row.harga_beli == null
                        ? "—"
                        : `Rp ${formatNumber(Number(row.harga_beli))}`}{" "}
                      · {row.lead_time_hari ?? "—"} {t("analytics.days")}
                    </small>
                  </td>
                  <td>
                    <span
                      className={`badge ${row.status === "DITOLAK" ? "inactive" : row.status === "BARU" ? "amber" : ""}`}
                    >
                      {t(`analytics.restockStatus.${row.status}`)}
                    </span>
                  </td>
                  <td>
                    <div className="actions">
                      {row.status === "BARU" ? (
                        <>
                          <button
                            className="icon-button"
                            title={t("analytics.approve")}
                            onClick={() => open(row, "approve")}
                          >
                            <Icon name="check" />
                          </button>
                          <button
                            className="icon-button danger-icon"
                            title={t("analytics.reject")}
                            onClick={() => open(row, "reject")}
                          >
                            <Icon name="close" />
                          </button>
                        </>
                      ) : null}
                      {["BARU", "DISETUJUI"].includes(row.status) ? (
                        <button
                          className="button button-primary button-xs"
                          onClick={() => open(row, "purchase")}
                        >
                          {t("analytics.createPurchase")}
                        </button>
                      ) : null}
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
          {!rows.length ? (
            <div className="empty-state">
              <Icon name="inbox" />
              <strong>{t("analytics.noRestock")}</strong>
            </div>
          ) : null}
        </div>
      </section>
      {confirm && selected ? (
        <Modal
          title={
            confirm === "purchase"
              ? t("analytics.createPurchase")
              : confirm === "approve"
                ? t("analytics.approveTitle")
                : t("analytics.rejectTitle")
          }
          subtitle={selected.nama_produk}
          onClose={() => setConfirm(null)}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setConfirm(null)}
              >
                {t("common.cancel")}
              </button>
              <button
                className={`button ${confirm === "reject" ? "button-danger" : "button-primary"}`}
                onClick={() => void execute()}
              >
                {t("common.confirm")}
              </button>
            </>
          }
        >
          {confirm === "purchase" ? (
            <div className="field">
              <label>{t("inventory.warehouse")}</label>
              <select
                className="input"
                value={warehouse}
                onChange={(event) => setWarehouse(event.target.value)}
              >
                {warehouses.map((item) => (
                  <option key={item.id_gudang} value={item.id_gudang}>
                    {item.nama_gudang}
                  </option>
                ))}
              </select>
            </div>
          ) : (
            <p className="confirm-copy">
              {confirm === "approve"
                ? t("analytics.approveBody")
                : t("analytics.rejectBody")}
            </p>
          )}
          {error ? <div className="error-box">{error}</div> : null}
        </Modal>
      ) : null}
    </>
  );
}
