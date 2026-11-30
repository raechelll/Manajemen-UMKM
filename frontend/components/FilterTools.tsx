"use client";

import { useI18n } from "@/i18n/I18nProvider";

type Filters = {
  values: Record<string, string | number>;
  clear: (key: string) => void;
  setSort: (value: string) => void;
  reset: () => void;
};

export function FilterTools({
  filters,
  displayValues = {},
  sortOptions = [],
}: {
  filters: Filters;
  displayValues?: Record<string, string | undefined>;
  sortOptions?: { value: string; label: string }[];
}) {
  const { t } = useI18n();
  const entries = Object.entries(filters.values).filter(([key, value]) =>
    !["page", "pageSize", "tab", "sort"].includes(key) && value !== "",
  );
  const invalidDates = Boolean(filters.values.dateFrom && filters.values.dateTo && filters.values.dateFrom > filters.values.dateTo);
  function display(key: string, value: string | number) {
    if (displayValues[key]) return displayValues[key];
    if (["true", "false"].includes(String(value))) return t(String(value) === "true" ? "filters.enabled" : "filters.disabled");
    for (const prefix of ["report.value", "iot.alertStatus", "comparison.status", "inventory.status", "movements.type", "products.type"]) {
      const translated = t(`${prefix}.${value}`);
      if (translated !== `${prefix}.${value}`) return translated;
    }
    return String(value);
  }
  return (
    <div className="filter-tools">
      {sortOptions.length > 0 && (
        <label className="filter-sort">
          <span>{t("filters.sort")}</span>
          <select className="input" value={String(filters.values.sort ?? "")} onChange={(event) => filters.setSort(event.target.value)}>
            <option value="">{t("filters.defaultSort")}</option>
            {sortOptions.map((option) => <option key={option.value} value={option.value}>{option.label}</option>)}
          </select>
        </label>
      )}
      <div className="active-filters" aria-label={t("filters.active")}>
        {entries.map(([key, value]) => (
          <button type="button" className="filter-chip" key={key}
            title={`${t("filters.remove")} · ${t(`filters.label.${key}`)}: ${display(key, value)}`}
            onClick={() => filters.clear(key)}>
            {t(`filters.label.${key}`)} · {display(key, value)} <span aria-hidden="true">×</span>
          </button>
        ))}
      </div>
      {(entries.length > 0 || Boolean(filters.values.sort)) && <button type="button" className="button button-ghost button-sm filter-reset" onClick={filters.reset}>{t("filters.reset")}</button>}
      {invalidDates && <p className="filter-date-error" role="alert">{t("filters.invalidDates")}</p>}
    </div>
  );
}
