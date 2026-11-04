"use client";

import { AppName } from "@/components/AppIdentity";
import Link from "next/link";
import { BrandMark, Icon } from "@/components/Icons";
import { useI18n } from "@/i18n/I18nProvider";

export default function ErrorPage({
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  const { t } = useI18n();
  return (
    <main className="not-found-page">
      <section className="not-found-card">
        <div className="brand brand-dark">
          <BrandMark />
          <span>
            <AppName />
            <small>{t("brand.operationsCenter")}</small>
          </span>
        </div>
        <div className="error-code">404</div>
        <p className="not-found-eyebrow">{t("error.eyebrow")}</p>
        <h1>{t("error.title")}</h1>
        <p>{t("error.description")}</p>
        <div className="not-found-actions">
          <button className="button button-primary" onClick={reset}>
            {t("error.retry")} <Icon name="history" />
          </button>
          <Link className="button button-ghost" href="/dashboard">
            {t("error.dashboard")}
          </Link>
        </div>
      </section>
    </main>
  );
}
