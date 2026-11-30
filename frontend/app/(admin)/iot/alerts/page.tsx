"use client";

import { DatePresets } from "@/components/DatePresets";
import { useListFilters, useLatestRequest } from "@/lib/useListFilters";
import { FilterTools } from "@/components/FilterTools";
import { FormEvent, useEffect, useState } from "react";
import { FilterField } from "@/components/FilterField";
import { Icon } from "@/components/Icons";
import { Modal } from "@/components/Modal";
import { Pagination } from "@/components/Pagination";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";
import type { User } from "@/lib/types";

type Alert = {
  id_peringatan: number;
  waktu_peringatan: string;
  nilai: number;
  nilai_minimum: number | null;
  nilai_maksimum: number | null;
  jenis_peringatan: string;
  pesan: string;
  status: "BARU" | "DITANGANI" | "SELESAI";
  catatan: string | null;
  kode_sensor: string;
  nama_sensor: string;
  satuan_ukur: string | null;
  kode_perangkat: string;
  nama_perangkat: string;
  id_gudang: number;
  nama_gudang: string;
  ditangani_oleh: string | null;
  ditangani_pada: string | null;
};
type Warehouse = { id_gudang: number; nama_gudang: string };
type Page<T> = { items: T[]; total_pages: number; total: number };

export default function AlertsPage() {
  const { t, formatDate, formatNumber } = useI18n();
  const [rows, setRows] = useState<Alert[]>([]);
  const [warehouses, setWarehouses] = useState<Warehouse[]>([]);
  const [canWrite, setCanWrite] = useState(false);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [toast, setToast] = useState("");
  const filters = useListFilters({ query: "", status: "", warehouse: "", dateFrom: "", dateTo: "", page: 1, pageSize: 10 });
  const [query, setQuery] = filters.field("query");
  const [status, setStatus] = filters.field("status");
  const [warehouse, setWarehouse] = filters.field("warehouse");
  const [dateFrom, setDateFrom] = filters.field("dateFrom");
  const [dateTo, setDateTo] = filters.field("dateTo");
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const [pages, setPages] = useState(0);
  const [total, setTotal] = useState(0);
  const [selected, setSelected] = useState<Alert | null>(null);
  const [confirm, setConfirm] = useState(false);
  const [form, setForm] = useState({ status: "BARU", catatan: "" });

  const latestRequest = useLatestRequest(JSON.stringify(filters.values));
  async function load() {
    if (!filters.ready || (dateFrom && dateTo && dateFrom > dateTo)) { setLoading(false); return; }
    const request = latestRequest.start();
    setLoading(true);
    setError("");
    try {
      const params = new URLSearchParams({
        page: String(page),
        page_size: String(pageSize),
        search: query,
      });
      if (status) params.set("status", status);
      if (warehouse) params.set("warehouse_id", warehouse);
      if (dateFrom) params.set("date_from", `${dateFrom}T00:00:00+07:00`);
      if (dateTo) params.set("date_to", `${dateTo}T23:59:59+07:00`);
      const data = await api<Page<Alert>>(`/iot/alerts?${params}`, { signal: request.signal });
      if (!request.current()) return;
      setRows(data.items);
      setPages(data.total_pages);
      setTotal(data.total);
    } catch (reason) {
      if (!request.current()) return;
      setError(
        reason instanceof Error ? reason.message : t("iot.alertsLoadError"),
      );
    } finally {
      if (request.current()) setLoading(false);
    }
  }
  useEffect(() => {
    Promise.all([api<Warehouse[]>("/warehouses"), api<User>("/auth/me")])
      .then(([warehouseData, user]) => {
        setWarehouses(warehouseData);
        setCanWrite(
          user.is_superadmin ||
            user.role.permissions.some((item) => item.kode === "iot.update"),
        );
      })
      .catch(() => null);
  }, []);
  useEffect(() => {
    const timer = window.setTimeout(load, 250);
    return () => window.clearTimeout(timer);
  }, [filters.ready, page, pageSize, query, status, warehouse, dateFrom, dateTo]); // eslint-disable-line react-hooks/exhaustive-deps
  function open(item: Alert) {
    setSelected(item);
    setForm({ status: item.status, catatan: item.catatan ?? "" });
    setError("");
  }
  async function save(event?: FormEvent) {
    event?.preventDefault();
    if (!selected) return;
    if (!confirm) {
      setConfirm(true);
      return;
    }
    setError("");
    try {
      await api(`/iot/alerts/${selected.id_peringatan}/status`, {
        method: "PUT",
        body: JSON.stringify(form),
      });
      setSelected(null);
      setConfirm(false);
      setToast(t("iot.alertUpdated"));
      window.setTimeout(() => setToast(""), 3000);
      await load();
    } catch (reason) {
      setError(
        reason instanceof Error ? reason.message : t("iot.alertsLoadError"),
      );
    }
  }
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("iot.alertsTitle")}</h2>
          <p>{t("iot.alertsDescription")}</p>
        </div>
      </div>
      <section className="panel">
        <div className="iot-alert-filters">
          <FilterField label={t("common.search")} className="filter-search">
            <div className="search-box">
              <Icon name="search" />
              <input
                className="input"
                value={query}
                onChange={(event) => setQuery(event.target.value)}
                placeholder={t("iot.alertSearch")}
              />
            </div>
          </FilterField>
          <FilterField label={t("common.status")}>
            <select
              className="input"
              value={status}
              onChange={(event) => setStatus(event.target.value)}
            >
              <option value="">{t("iot.allAlertStatuses")}</option>
              {["BARU", "DITANGANI", "SELESAI"].map((value) => (
                <option key={value} value={value}>
                  {t(`iot.alertStatus.${value}`)}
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
          <FilterField label={t("movements.startDate")}>
            <input
              className="input"
              type="date"
              max={dateTo || undefined}
                value={dateFrom}
              onChange={(event) => setDateFrom(event.target.value)}
            />
          </FilterField>
          <FilterField label={t("movements.endDate")}>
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
        <FilterTools filters={filters} displayValues={{ warehouse: warehouses.find((item) => String(item.id_gudang) === warehouse)?.nama_gudang }} />
        {error && !selected ? (
          <div className="error-box table-error">{error}</div>
        ) : null}
        <div className="table-wrap">
          {loading ? (
            <div className="loading-state">{t("common.loading")}</div>
          ) : rows.length ? (
            <table className="data-table">
              <thead>
                <tr>
                  <th>{t("movements.time")}</th>
                  <th>{t("iot.sensor")}</th>
                  <th>{t("iot.device")}</th>
                  <th>{t("inventory.warehouse")}</th>
                  <th>{t("iot.value")}</th>
                  <th>{t("iot.limit")}</th>
                  <th>{t("iot.warning")}</th>
                  <th>{t("common.status")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((item) => (
                  <tr key={item.id_peringatan}>
                    <td className="mono">
                      {formatDate(item.waktu_peringatan, {
                        dateStyle: "medium",
                        timeStyle: "short",
                      })}
                    </td>
                    <td>
                      <strong>{item.nama_sensor}</strong>
                      <small className="product-code">{item.kode_sensor}</small>
                    </td>
                    <td>{item.kode_perangkat}</td>
                    <td>{item.nama_gudang}</td>
                    <td className="mono">
                      {formatNumber(Number(item.nilai))}{" "}
                      {item.satuan_ukur ?? ""}
                    </td>
                    <td>
                      {item.jenis_peringatan === "DI_BAWAH_MINIMUM"
                        ? `≥ ${formatNumber(Number(item.nilai_minimum))}`
                        : `≤ ${formatNumber(Number(item.nilai_maksimum))}`}{" "}
                      {item.satuan_ukur ?? ""}
                    </td>
                    <td>{item.pesan}</td>
                    <td>
                      <span
                        className={`badge ${item.status === "BARU" ? "amber" : item.status === "SELESAI" ? "" : "blue"}`}
                      >
                        {t(`iot.alertStatus.${item.status}`)}
                      </span>
                    </td>
                    <td>
                      <button
                        className="icon-button"
                        onClick={() => open(item)}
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
              <Icon name="alert" />
              <strong>{t("iot.noAlerts")}</strong>
              <span>{t("iot.noAlertsHint")}</span>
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
      {selected && !confirm ? (
        <Modal
          title={selected.nama_sensor}
          subtitle={`${selected.kode_perangkat} · ${selected.nama_gudang}`}
          onClose={() => setSelected(null)}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setSelected(null)}
              >
                {t("common.cancel")}
              </button>
              {canWrite ? (
                <button className="button button-primary" form="alert-form">
                  {t("common.saveChanges")}
                </button>
              ) : null}
            </>
          }
        >
          <form id="alert-form" onSubmit={save}>
            <div className="current-stock-box">
              <span>{t("iot.reading")}</span>
              <strong>
                {formatNumber(Number(selected.nilai))}{" "}
                {selected.satuan_ukur ?? ""}
              </strong>
              <small>{selected.pesan}</small>
            </div>
            <div className="form-grid">
              <div className="field">
                <label>{t("common.status")}</label>
                <select
                  className="input"
                  disabled={!canWrite}
                  value={form.status}
                  onChange={(event) =>
                    setForm({ ...form, status: event.target.value })
                  }
                >
                  {["BARU", "DITANGANI", "SELESAI"].map((value) => (
                    <option key={value} value={value}>
                      {t(`iot.alertStatus.${value}`)}
                    </option>
                  ))}
                </select>
              </div>
              <div className="field form-span">
                <label>{t("movements.notes")}</label>
                <textarea
                  className="input textarea"
                  disabled={!canWrite}
                  value={form.catatan}
                  onChange={(event) =>
                    setForm({ ...form, catatan: event.target.value })
                  }
                />
              </div>
            </div>
            {error ? <div className="error-box">{error}</div> : null}
          </form>
        </Modal>
      ) : null}
      {selected && confirm ? (
        <Modal
          title={t("confirm.editTitle")}
          subtitle={selected.nama_sensor}
          onClose={() => setConfirm(false)}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setConfirm(false)}
              >
                {t("common.cancel")}
              </button>
              <button
                className="button button-primary"
                onClick={() => void save()}
              >
                {t("common.saveChanges")}
              </button>
            </>
          }
        >
          <p className="confirm-copy">{t("confirm.editBody")}</p>
          {error ? <div className="error-box">{error}</div> : null}
        </Modal>
      ) : null}
      {toast ? <div className="toast">{toast}</div> : null}
    </>
  );
}
