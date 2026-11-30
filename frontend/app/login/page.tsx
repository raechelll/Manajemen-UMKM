"use client";

import { AppName } from "@/components/AppIdentity";
import { FormEvent, useEffect, useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { BrandMark, Icon } from "@/components/Icons";
import { PreferenceControls } from "@/components/PreferenceControls";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";

type DemoAccount = { label: string; email: string; password?: string };

export default function LoginPage() {
  const { t } = useI18n();
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  const [demoAccounts, setDemoAccounts] = useState<DemoAccount[]>([]);

  useEffect(() => {
    const controller = new AbortController();
    api<DemoAccount[]>("/auth/demo-accounts", { signal: controller.signal })
      .then(setDemoAccounts)
      .catch(() => {
        // Manual login is available if demo accounts cannot be loaded.
      });
    return () => controller.abort();
  }, []);

  async function submit(event: FormEvent) {
    event.preventDefault();
    setLoading(true);
    setError("");
    try {
      await api("/auth/login", {
        method: "POST",
        body: JSON.stringify({ email, password }),
      });
      router.push("/dashboard");
      router.refresh();
    } catch (requestError) {
      setError(
        requestError instanceof Error ? requestError.message : t("common.loginFailed"),
      );
    } finally {
      setLoading(false);
    }
  }

  return (
    <main className="login-page">
      <section className="login-visual">
        <Link href="/" className="brand login-brand">
          <BrandMark />
          <span>
            <AppName />
          </span>
        </Link>
        <div className="login-message">
          <h1>{t("login.title")}</h1>
          <p>{t("login.description")}</p>
        </div>
      </section>
      <section className="login-panel">
        <div className="login-panel-tools">
          <Link href="/" className="login-back-link">
            <Icon name="arrow" /> {t("login.backHome")}
          </Link>
          <PreferenceControls />
        </div>
        <form className="login-box" onSubmit={submit}>
          {error ? <div className="error-box">{error}</div> : null}
          <div className="field">
            <label htmlFor="email">{t("common.email")}</label>
            <input
              id="email"
              className="input"
              type="email"
              required
              value={email}
              onChange={(event) => setEmail(event.target.value)}
              autoComplete="email"
            />
          </div>
          <div className="field">
            <label htmlFor="password">{t("login.password")}</label>
            <input
              id="password"
              className="input"
              type="password"
              required
              minLength={6}
              value={password}
              onChange={(event) => setPassword(event.target.value)}
              autoComplete="current-password"
            />
          </div>
          <Link className="login-forgot-link" href="/forgot-password">
            {t("login.forgotPassword")}
          </Link>
          {demoAccounts.length > 0 && (
            <div className="demo-account-list" aria-label={t("login.demoAccounts")}>
              <span>{t(demoAccounts.every((account) => account.password) ? "login.demoAccounts" : "login.chooseDemoAccount")}</span>
              <div>
                {demoAccounts.map((account) => (
                  <button
                    type="button"
                    className="button button-ghost demo-account-button"
                    key={account.email}
                    onClick={() => {
                      setEmail(account.email);
                      setPassword(account.password ?? "");
                      if (!account.password) document.getElementById("password")?.focus();
                      setError("");
                    }}
                  >
                    {account.label}
                  </button>
                ))}
              </div>
            </div>
          )}
          <button className="button button-primary" disabled={loading}>
            {loading ? (
              t("login.checking")
            ) : (
              <>
                {t("login.submit")} <Icon name="arrow" />
              </>
            )}
          </button>
        </form>
      </section>
    </main>
  );
}
