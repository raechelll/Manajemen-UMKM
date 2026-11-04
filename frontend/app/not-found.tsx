"use client";

import { AppName } from "@/components/AppIdentity";
import Link from "next/link";
import { BrandMark, Icon } from "@/components/Icons";
import { useI18n } from "@/i18n/I18nProvider";

export default function NotFound() {
  const { locale } = useI18n();
  const copy =
    locale === "id"
      ? {
          eyebrow: "Halaman tidak ditemukan",
          title: "Alamat ini tidak terhubung ke modul mana pun.",
          text: "Periksa kembali alamat halaman atau kembali ke pusat kendali.",
          home: "Kembali ke dashboard",
          landing: "Buka halaman utama",
        }
      : {
          eyebrow: "Page not found",
          title: "This address is not connected to any module.",
          text: "Check the page address or return to the control center.",
          home: "Back to dashboard",
          landing: "Open home page",
        };
  return (
    <main className="not-found-page">
      <section className="not-found-card">
        <div className="brand brand-dark">
          <BrandMark />
          <span>
            <AppName />
            <small>{locale === "id" ? "Pusat operasional" : "Operations center"}</small>
          </span>
        </div>
        <div className="error-code">404</div>
        <p className="not-found-eyebrow">{copy.eyebrow}</p>
        <h1>{copy.title}</h1>
        <p>{copy.text}</p>
        <div className="not-found-actions">
          <Link className="button button-primary" href="/dashboard">
            {copy.home} <Icon name="arrow" />
          </Link>
          <Link className="button button-ghost" href="/">
            {copy.landing}
          </Link>
        </div>
      </section>
    </main>
  );
}
