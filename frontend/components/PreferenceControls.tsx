"use client";

import { useI18n } from "@/i18n/I18nProvider";
import { Icon } from "./Icons";

export function PreferenceControls({ className = "" }: { className?: string }) {
  const { locale, setLocale, theme, setTheme, t } = useI18n();

  return (
    <div className={`preference-controls ${className}`.trim()}>
      <button
        type="button"
        className="language-toggle"
        aria-label={t("language.label")}
        title={t("language.label")}
        onClick={() => setLocale(locale === "id" ? "en" : "id")}
      >
        {locale === "id" ? "EN" : "ID"}
      </button>
      <button
        type="button"
        className="icon-button theme-button"
        onClick={() => setTheme(theme === "dark" ? "light" : "dark")}
        title={theme === "dark" ? t("theme.light") : t("theme.dark")}
        aria-label={theme === "dark" ? t("theme.light") : t("theme.dark")}
      >
        <Icon name={theme === "dark" ? "sun" : "moon"} />
      </button>
    </div>
  );
}
