"use client";

import { useListFilters, useLatestRequest } from "@/lib/useListFilters";
import { FilterTools } from "@/components/FilterTools";
import { useEffect, useState } from "react";
import { Icon } from "@/components/Icons";
import { Modal } from "@/components/Modal";
import { FilterField } from "@/components/FilterField";
import { Pagination } from "@/components/Pagination";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";

type Receipt = {
  id_penerimaan: number;
  nomor_penerimaan: string;
  tanggal_penerimaan: string;
  id_pembelian: number;
  nomor_pembelian: string;
  nama_supplier: string;
  nama_gudang: string;
  diterima_oleh: string;
  jumlah_item: number;
  total_diterima: number;
};
type ReceiptDetail = Receipt & {
  catatan: string | null;
  items: {
    kode_produk: string;
    nama_produk: string;
    satuan: string;
    jumlah_diterima: number;
  }[];
};
type Page = { items: Receipt[]; total: number; total_pages: number };

export default function ReceiptsPage() {
  const { t, formatDate, formatNumber } = useI18n();
  const [rows, setRows] = useState<Receipt[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const filters = useListFilters({ query: "", page: 1, pageSize: 10 });
  const [query, setQuery] = filters.field("query");
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const [pages, setPages] = useState(0);
  const [total, setTotal] = useState(0);
  const [selected, setSelected] = useState<ReceiptDetail | null>(null);
  const latestRequest = useLatestRequest(JSON.stringify(filters.values));

  async function load() {
    if (!filters.ready) return;
    const request = latestRequest.start();
    setLoading(true);
    setError("");
    try {
      const result = await api<Page>(
        `/receipts?page=${page}&page_size=${pageSize}&search=${encodeURIComponent(query)}`, { signal: request.signal });
      if (!request.current()) return;
      setRows(result.items);
      if (!request.current()) return;
      setTotal(result.total);
      if (!request.current()) return;
      setPages(result.total_pages);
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
    const timer = window.setTimeout(load, 300);
    return () => window.clearTimeout(timer);
  }, [page, pageSize, query, filters.ready]); // eslint-disable-line react-hooks/exhaustive-deps
  async function openDetail(id: number) {
    setError("");
    try {
      setSelected(await api<ReceiptDetail>(`/receipts/${id}`));
    } catch (reason) {
      setError(
        reason instanceof Error
          ? reason.message
          : t("common.loadFailed"),
      );
    }
  }
  const dateTime = (value: string) =>
    formatDate(value, { dateStyle: "medium", timeStyle: "short" });
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("receipts.title")}</h2>
          <p>{t("receipts.description")}</p>
        </div>
      </div>
      <section className="panel">
        <div className="table-tools">
          <FilterField label={t("common.search")} className="filter-search">
            <div className="search-box">
              <Icon name="search" />
              <input
                className="input"
                placeholder={t("receipts.search")}
                value={query}
                onChange={(event) => setQuery(event.target.value)}
              />
            </div>
          </FilterField>
          <span className="badge blue">
            {t("receipts.count", { count: total })}
          </span>
        </div>
        <FilterTools filters={filters} />
        {error && !selected ? (
          <div className="error-box table-error">{error}</div>
        ) : null}
        <div className="table-wrap">
          {loading ? (
            <div className="loading-state">{t("receipts.loading")}</div>
          ) : rows.length === 0 ? (
            <div className="empty-state">
              <Icon name="receipt" />
              <strong>{t("receipts.empty")}</strong>
              <span>{t("receipts.emptyHint")}</span>
            </div>
          ) : (
            <table className="data-table">
              <thead>
                <tr>
                  <th>{t("receipts.number")}</th>
                  <th>{t("receipts.poNumber")}</th>
                  <th>{t("movements.time")}</th>
                  <th>{t("suppliers.singular")}</th>
                  <th>{t("inventory.warehouse")}</th>
                  <th>{t("receipts.items")}</th>
                  <th>{t("receipts.totalReceived")}</th>
                  <th>{t("receipts.receivedBy")}</th>
                  <th>{t("common.actions")}</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((item) => (
                  <tr key={item.id_penerimaan}>
                    <td>
                      <strong className="purchase-number">
                        {item.nomor_penerimaan}
                      </strong>
                    </td>
                    <td>{item.nomor_pembelian}</td>
                    <td>{dateTime(item.tanggal_penerimaan)}</td>
                    <td>{item.nama_supplier}</td>
                    <td>{item.nama_gudang}</td>
                    <td>{item.jumlah_item}</td>
                    <td className="mono">
                      {formatNumber(Number(item.total_diterima))}
                    </td>
                    <td>{item.diterima_oleh}</td>
                    <td>
                      <button
                        className="icon-button"
                        title={t("common.detail")}
                        onClick={() => openDetail(item.id_penerimaan)}
                      >
                        <Icon name="eye" />
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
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
          title={selected.nomor_penerimaan}
          subtitle={t("receipts.from", {
            po: selected.nomor_pembelian,
            date: dateTime(selected.tanggal_penerimaan),
          })}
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
              label={t("suppliers.singular")}
              value={selected.nama_supplier}
            />
            <Detail
              label={t("inventory.warehouse")}
              value={selected.nama_gudang}
            />
            <Detail
              label={t("receipts.receivedBy")}
              value={selected.diterima_oleh}
            />
            <Detail
              label={t("movements.notes")}
              value={selected.catatan || "—"}
            />
          </div>
          <div className="supplier-product-list">
            <h4>{t("receipts.goods")}</h4>
            {selected.items.map((item) => (
              <div key={item.kode_produk}>
                <div>
                  <strong>{item.nama_produk}</strong>
                  <span>{item.kode_produk}</span>
                </div>
                <b>
                  {formatNumber(Number(item.jumlah_diterima))} {item.satuan}
                </b>
              </div>
            ))}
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
