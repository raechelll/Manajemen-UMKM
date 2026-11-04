"use client";

import { AppName } from "@/components/AppIdentity";
import Link from "next/link";
import { FormEvent, useState } from "react";
import { PreferenceControls } from "@/components/PreferenceControls";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";

export default function ForgotPasswordPage() {
  const { t } = useI18n(); const [email, setEmail] = useState(""); const [error, setError] = useState(""); const [sent, setSent] = useState(false); const [loading, setLoading] = useState(false);
  async function submit(event: FormEvent) { event.preventDefault(); setLoading(true); setError(""); try { await api("/auth/forgot-password", { method: "POST", body: JSON.stringify({ email }) }); setSent(true); } catch (reason) { setError(reason instanceof Error ? reason.message : t("common.saveFailed")); } finally { setLoading(false); } }
  return <main className="login-page auth-simple-page"><section className="login-visual"><div className="login-message"><div className="signal"><span /> <AppName /></div><h1>{t("reset.forgotTitle")}</h1><p>{t("reset.forgotHelp")}</p></div></section><section className="login-panel"><div className="login-panel-tools"><Link href="/login" className="login-back-link">← {t("reset.backLogin")}</Link><PreferenceControls /></div><form className="login-box" onSubmit={submit}><h2>{t("reset.forgotTitle")}</h2><p className="muted">{t("reset.forgotHelp")}</p>{error ? <div className="error-box">{error}</div> : null}{sent ? <div className="auth-message">{t("reset.sent")}</div> : <><div className="field"><label htmlFor="reset-email">{t("common.email")}</label><input id="reset-email" className="input" type="email" required autoComplete="email" value={email} onChange={(e) => setEmail(e.target.value)} /></div><button className="button button-primary" disabled={loading}>{t("reset.send")}</button></>}</form></section></main>;
}
