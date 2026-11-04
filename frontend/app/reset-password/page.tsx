"use client";

import { AppName } from "@/components/AppIdentity";
import Link from "next/link";
import { FormEvent, useState } from "react";
import { useSearchParams } from "next/navigation";
import { PreferenceControls } from "@/components/PreferenceControls";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";

export default function ResetPasswordPage() {
  const { t } = useI18n(); const token = useSearchParams().get("token") ?? ""; const [password, setPassword] = useState(""); const [confirm, setConfirm] = useState(""); const [error, setError] = useState(""); const [done, setDone] = useState(false); const [loading, setLoading] = useState(false);
  async function submit(event: FormEvent) { event.preventDefault(); setError(""); if (password !== confirm) { setError(t("profile.passwordMismatch")); return; } setLoading(true); try { await api("/auth/reset-password", { method: "POST", body: JSON.stringify({ token, new_password: password }) }); setDone(true); } catch (reason) { setError(reason instanceof Error ? reason.message : t("common.saveFailed")); } finally { setLoading(false); } }
  return <main className="login-page auth-simple-page"><section className="login-visual"><div className="login-message"><div className="signal"><span /> <AppName /></div><h1>{t("reset.title")}</h1><p>{t("reset.help")}</p></div></section><section className="login-panel"><div className="login-panel-tools"><Link href="/login" className="login-back-link">← {t("reset.backLogin")}</Link><PreferenceControls /></div><form className="login-box" onSubmit={submit}><h2>{t("reset.title")}</h2><p className="muted">{t("reset.help")}</p>{error ? <div className="error-box">{error}</div> : null}{done ? <><div className="auth-message">{t("reset.success")}</div><Link className="button button-primary" href="/login">{t("reset.backLogin")}</Link></> : <><div className="field"><label htmlFor="reset-password">{t("profile.newPassword")}</label><input id="reset-password" className="input" type="password" required minLength={8} autoComplete="new-password" value={password} onChange={(e) => setPassword(e.target.value)} /></div><div className="field"><label htmlFor="reset-confirm">{t("profile.confirmPassword")}</label><input id="reset-confirm" className="input" type="password" required minLength={8} autoComplete="new-password" value={confirm} onChange={(e) => setConfirm(e.target.value)} /></div><button className="button button-primary" disabled={loading || !token}>{t("reset.submit")}</button></>}</form></section></main>;
}
