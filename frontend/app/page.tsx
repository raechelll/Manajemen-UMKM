"use client";

import { AppName } from "@/components/AppIdentity";
import Link from "next/link";
import { useEffect, type CSSProperties } from "react";
import { BrandMark, Icon } from "@/components/Icons";
import { PreferenceControls } from "@/components/PreferenceControls";
import { useI18n } from "@/i18n/I18nProvider";

export default function Home() {
  const { t } = useI18n();
  const features = [
    {
      icon: "boxes",
      title: t("landing.featureStock"),
      text: t("landing.featureStockText"),
    },
    {
      icon: "radio",
      title: t("landing.featureWarehouse"),
      text: t("landing.featureWarehouseText"),
    },
    {
      icon: "trend",
      title: t("landing.featureDecision"),
      text: t("landing.featureDecisionText"),
    },
  ];
  useEffect(() => {
    const elements = document.querySelectorAll<HTMLElement>("[data-reveal]");
    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) {
            entry.target.classList.add("is-visible");
            observer.unobserve(entry.target);
          }
        }
      },
      { threshold: 0.16 },
    );
    elements.forEach((element) => observer.observe(element));
    return () => observer.disconnect();
  }, []);
  return (
    <main className="landing">
      <nav className="landing-nav wrap">
        <div className="brand brand-dark">
          <BrandMark />
          <span>
            <AppName />
          </span>
        </div>
        <div className="landing-links">
          <a href="#kapabilitas">{t("landing.capabilities")}</a>
          <a href="#alur">{t("landing.workflow")}</a>
          <PreferenceControls />
          <Link className="button button-ghost" href="/login">
            {t("landing.signIn")}
          </Link>
        </div>
      </nav>
      <section className="hero wrap">
        <div className="hero-copy landing-enter-copy">
          <h1>{t("landing.title")}</h1>
          <p>{t("landing.description")}</p>
          <div className="hero-actions">
            <Link className="button button-primary" href="/login">
              {t("landing.open")} <Icon name="arrow" />
            </Link>
            <a className="text-link" href="#kapabilitas">
              {t("landing.view")}
            </a>
          </div>
          <div className="trust-row">
            <span>
              <Icon name="shield" /> {t("landing.roleAccess")}
            </span>
            <span>
              <Icon name="pulse" /> {t("landing.realtime")}
            </span>
            <span>
              <Icon name="spark" /> {t("landing.predictive")}
            </span>
          </div>
        </div>
      </section>
      <section
        id="kapabilitas"
        className="capabilities wrap reveal-section"
        data-reveal
      >
        <div className="section-heading">
          <span>{t("landing.upstream")}</span>
          <h2>{t("landing.truth")}</h2>
          <p>{t("landing.truthText")}</p>
        </div>
        <div className="feature-grid">
          {features.map((item, index) => (
            <article
              key={item.title}
              style={{ "--reveal-index": index } as CSSProperties}
            >
              <div className="feature-icon">
                <Icon name={item.icon} />
              </div>
              <h3>{item.title}</h3>
              <p>{item.text}</p>
            </article>
          ))}
        </div>
      </section>
      <section id="alur" className="flow-section reveal-section" data-reveal>
        <div className="wrap flow-grid">
          <div>
            <span className="section-kicker">{t("landing.field")}</span>
            <h2>{t("landing.actionTitle")}</h2>
            <p>{t("landing.actionText")}</p>
            <Link href="/login" className="button button-light">
              {t("landing.start")} <Icon name="arrow" />
            </Link>
          </div>
          <ol>
            <li>
              <span>1</span>
              <div>
                <strong>{t("landing.capture")}</strong>
                <p>{t("landing.captureText")}</p>
              </div>
            </li>
            <li>
              <span>2</span>
              <div>
                <strong>{t("landing.understand")}</strong>
                <p>{t("landing.understandText")}</p>
              </div>
            </li>
            <li>
              <span>3</span>
              <div>
                <strong>{t("landing.followUp")}</strong>
                <p>{t("landing.followUpText")}</p>
              </div>
            </li>
          </ol>
        </div>
      </section>
      <footer className="landing-footer wrap">
        <div className="brand brand-dark">
          <BrandMark />
          <span>
            <AppName />
          </span>
        </div>
        <p>{t("landing.copyright")}</p>
      </footer>
    </main>
  );
}
