"use client";

import { useI18n } from "@/i18n/I18nProvider";

export function Pagination({
  page,
  pages,
  pageSize,
  onPage,
  onPageSize,
}: {
  page: number;
  pages: number;
  pageSize: number;
  onPage: (page: number) => void;
  onPageSize: (size: number) => void;
}) {
  const { t } = useI18n();
  return (
    <div className="pagination">
      <label className="page-size">
        <span>{t("common.show")}</span>
        <select
          className="input"
          value={pageSize}
          onChange={(event) => onPageSize(Number(event.target.value))}
        >
          {[10, 25, 50, 100].map((size) => (
            <option key={size}>{size}</option>
          ))}
        </select>
      </label>
      <span>
        {t("common.page")} {Math.max(1, page)} / {Math.max(1, pages)}
      </span>
      <div>
        <button
          className="button button-ghost button-sm"
          disabled={page <= 1}
          onClick={() => onPage(page - 1)}
        >
          {t("common.previous")}
        </button>
        <button
          className="button button-ghost button-sm"
          disabled={page >= pages}
          onClick={() => onPage(page + 1)}
        >
          {t("common.next")}
        </button>
      </div>
    </div>
  );
}
