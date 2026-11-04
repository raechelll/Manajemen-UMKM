"use client";

import { createContext, useContext, useEffect, useMemo, useState } from "react";
import { id } from "./id";
import { en } from "./en";

type Locale = "id" | "en";
type Theme = "light" | "dark";
type ContextValue = {
  locale: Locale;
  setLocale: (value: Locale) => void;
  theme: Theme;
  setTheme: (value: Theme) => void;
  t: (key: string, values?: Record<string, string | number>) => string;
  formatDate: (
    value: string | Date,
    options?: Intl.DateTimeFormatOptions,
  ) => string;
  formatNumber: (value: number) => string;
};

const I18nContext = createContext<ContextValue | null>(null);

export function I18nProvider({
  children,
  initialLocale = "id",
  initialTheme = "light",
}: {
  children: React.ReactNode;
  initialLocale?: Locale;
  initialTheme?: Theme;
}) {
  const [locale, setLocaleState] = useState<Locale>(initialLocale);
  const [theme, setThemeState] = useState<Theme>(initialTheme);
  useEffect(() => {
    const savedLocale = localStorage.getItem("simpas-locale");
    const savedTheme = localStorage.getItem("simpas-theme");
    if (savedLocale === "id" || savedLocale === "en") {
      setLocaleState(savedLocale);
      document.cookie = `simpas-locale=${savedLocale}; Path=/; Max-Age=31536000; SameSite=Lax`;
    }
    if (savedTheme === "dark" || savedTheme === "light") {
      setThemeState(savedTheme);
      document.cookie = `simpas-theme=${savedTheme}; Path=/; Max-Age=31536000; SameSite=Lax`;
    }
  }, []);
  useEffect(() => {
    document.documentElement.lang = locale;
    document.documentElement.dataset.theme = theme;
  }, [locale, theme]);
  const value = useMemo<ContextValue>(
    () => ({
      locale,
      setLocale(value) {
        setLocaleState(value);
        localStorage.setItem("simpas-locale", value);
        document.cookie = `simpas-locale=${value}; Path=/; Max-Age=31536000; SameSite=Lax`;
      },
      theme,
      setTheme(value) {
        setThemeState(value);
        localStorage.setItem("simpas-theme", value);
        document.cookie = `simpas-theme=${value}; Path=/; Max-Age=31536000; SameSite=Lax`;
      },
      t(key, values) {
        let result = String(
          (locale === "en" ? en[key] : id[key as keyof typeof id]) ??
            id[key as keyof typeof id] ??
            key,
        );
        for (const [name, value] of Object.entries(values ?? {}))
          result = result.replaceAll(`{${name}}`, String(value));
        return result;
      },
      formatDate(value, options) {
        return new Intl.DateTimeFormat(
          locale === "id" ? "id-ID" : "en-GB",
          options,
        ).format(new Date(value));
      },
      formatNumber(value) {
        return new Intl.NumberFormat(
          locale === "id" ? "id-ID" : "en-GB",
        ).format(value);
      },
    }),
    [locale, theme],
  );
  return <I18nContext.Provider value={value}>{children}</I18nContext.Provider>;
}

export function useI18n() {
  const value = useContext(I18nContext);
  if (!value) throw new Error("I18nProvider is required");
  return value;
}
