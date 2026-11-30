"use client";

import { useI18n } from "@/i18n/I18nProvider";

function localDate(date: Date) {
  return new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Jakarta" }).format(date);
}

export function DatePresets({ onChange }: { onChange: (from: string, to: string) => void }) {
  const { t } = useI18n();
  function choose(period: "today" | "week" | "month") {
    const today = localDate(new Date());
    const start = new Date(today + "T12:00:00+07:00");
    if (period === "week") start.setUTCDate(start.getUTCDate() - 6);
    if (period === "month") start.setUTCDate(1);
    onChange(localDate(start), today);
  }
  return (
    <div className="date-presets" aria-label={t("filters.quickDates")}>
      {(["today", "week", "month"] as const).map((period) =>
        <button type="button" className="button button-ghost button-sm" key={period} onClick={() => choose(period)}>{t(`filters.${period}`)}</button>,
      )}
    </div>
  );
}
