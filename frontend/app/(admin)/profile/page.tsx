"use client";

import { FormEvent, useEffect, useState } from "react";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";
import type { User } from "@/lib/types";

export default function ProfilePage() {
  const { t } = useI18n();
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [phone, setPhone] = useState("");
  const [currentPassword, setCurrentPassword] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [error, setError] = useState("");
  const [message, setMessage] = useState("");
  const [saving, setSaving] = useState(false);

  useEffect(() => { void api<User>("/auth/me").then((value) => { setName(value.nama); setEmail(value.email); setPhone(value.telepon ?? ""); }).catch((reason) => setError(reason instanceof Error ? reason.message : t("common.loadFailed"))); }, [t]);

  async function saveProfile(event: FormEvent) {
    event.preventDefault(); setSaving(true); setError(""); setMessage("");
    try { await api<User>("/auth/profile", { method: "PUT", body: JSON.stringify({ nama: name, email, telepon: phone || null }) }); setMessage(t("profile.saved")); }
    catch (reason) { setError(reason instanceof Error ? reason.message : t("common.saveFailed")); }
    finally { setSaving(false); }
  }
  async function changePassword(event: FormEvent) {
    event.preventDefault(); setError(""); setMessage("");
    if (newPassword !== confirmPassword) { setError(t("profile.passwordMismatch")); return; }
    setSaving(true);
    try { await api("/auth/change-password", { method: "POST", body: JSON.stringify({ current_password: currentPassword, new_password: newPassword }) }); setCurrentPassword(""); setNewPassword(""); setConfirmPassword(""); setMessage(t("profile.passwordChanged")); }
    catch (reason) { setError(reason instanceof Error ? reason.message : t("common.saveFailed")); }
    finally { setSaving(false); }
  }
  return <>
    <div className="page-head"><div><h2>{t("profile.title")}</h2><p>{t("profile.subtitle")}</p></div></div>
    {error ? <div className="error-box">{error}</div> : null}{message ? <div className="auth-message">{message}</div> : null}
    <div className="profile-grid">
      <form className="panel profile-panel" onSubmit={saveProfile}><h3>{t("profile.identity")}</h3><p>{t("profile.subtitle")}</p>
        <div className="field"><label htmlFor="profile-name">{t("profile.name")}</label><input id="profile-name" className="input" required minLength={2} value={name} onChange={(e) => setName(e.target.value)} /></div>
        <div className="field"><label htmlFor="profile-email">{t("common.email")}</label><input id="profile-email" className="input" type="email" required value={email} onChange={(e) => setEmail(e.target.value)} /></div>
        <div className="field"><label htmlFor="profile-phone">{t("profile.phone")}</label><input id="profile-phone" className="input" type="tel" maxLength={30} autoComplete="tel" placeholder="+62 812 3456 7890" value={phone} onChange={(e) => setPhone(e.target.value)} /></div>
        <div className="profile-actions"><button className="button button-primary" disabled={saving}>{t("profile.save")}</button></div>
      </form>
      <form className="panel profile-panel" onSubmit={changePassword}><h3>{t("profile.security")}</h3><p>{t("reset.help")}</p>
        <div className="field"><label htmlFor="current-password">{t("profile.currentPassword")}</label><input id="current-password" className="input" type="password" required autoComplete="current-password" value={currentPassword} onChange={(e) => setCurrentPassword(e.target.value)} /></div>
        <div className="field"><label htmlFor="new-password">{t("profile.newPassword")}</label><input id="new-password" className="input" type="password" required minLength={8} autoComplete="new-password" value={newPassword} onChange={(e) => setNewPassword(e.target.value)} /></div>
        <div className="field"><label htmlFor="confirm-password">{t("profile.confirmPassword")}</label><input id="confirm-password" className="input" type="password" required minLength={8} autoComplete="new-password" value={confirmPassword} onChange={(e) => setConfirmPassword(e.target.value)} /></div>
        <div className="profile-actions"><button className="button button-primary" disabled={saving}>{t("common.saveChanges")}</button></div>
      </form>
    </div>
  </>;
}
