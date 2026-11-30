"use client";

import { useEffect, useState, type FormEvent } from "react";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";

type DemoAccount = {
  id_pengguna: number;
  nama: string;
  email: string;
  id_role: number;
  role: string;
  status_aktif: boolean;
};

type DemoSettings = {
  visible: boolean;
  accounts: DemoAccount[];
  roles: { id_role: number; nama_role: string }[];
};

const emptyForm = { nama: "", email: "", id_role: 0, password: "", status_aktif: true };

export function DemoAccountsSettings() {
  const { t } = useI18n();
  const [data, setData] = useState<DemoSettings | null>(null);
  const [form, setForm] = useState(emptyForm);
  const [editing, setEditing] = useState<number | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");

  useEffect(() => {
    const controller = new AbortController();
    api<DemoSettings>("/settings/demo-accounts", { signal: controller.signal })
      .then(setData)
      .catch((reason: Error) => {
        if (!controller.signal.aborted) setError(reason.message);
      });
    return () => controller.abort();
  }, []);

  async function setVisibility(visible: boolean) {
    setBusy(true);
    setError("");
    try {
      await api("/settings/demo-accounts/visibility", { method: "PUT", body: JSON.stringify({ visible }) });
      setData((current) => current && { ...current, visible });
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : t("common.saveFailed"));
    } finally {
      setBusy(false);
    }
  }

  function resetForm() {
    setEditing(null);
    setForm(emptyForm);
  }

  async function save(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError("");
    try {
      const url = editing === null ? "/settings/demo-accounts" : `/settings/demo-accounts/${editing}`;
      const account = await api<DemoAccount>(url, {
        method: editing === null ? "POST" : "PUT",
        body: JSON.stringify({ ...form, password: form.password || null }),
      });
      setData((current) => {
        if (!current) return current;
        const accounts = current.accounts.filter((item) => item.id_pengguna !== account.id_pengguna);
        return { ...current, accounts: [...accounts, account].sort((a, b) => a.nama.localeCompare(b.nama)) };
      });
      resetForm();
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : t("common.saveFailed"));
    } finally {
      setBusy(false);
    }
  }

  return (
    <section className="panel settings-form">
      {error && <div className="error-box" role="alert">{error}</div>}
      {!data && !error && <div className="loading-state">{t("common.loading")}</div>}
      {data && (
        <>
          <label className="setting-toggle">
            <span>
              <strong>{t("demo.visible")}</strong>
              <small>{t("demo.passwordHelp")}</small>
            </span>
            <input type="checkbox" checked={data.visible} disabled={busy} onChange={(event) => void setVisibility(event.target.checked)} />
            <i aria-hidden="true" />
          </label>

          <form onSubmit={save}>
            <fieldset className="form-grid demo-account-fields" disabled={busy}>
              <legend>{t(editing === null ? "demo.add" : "demo.edit")}</legend>
              <label className="field">
                {t("users.name")}
                <input className="input" required minLength={2} maxLength={120} value={form.nama} onChange={(event) => setForm({ ...form, nama: event.target.value })} />
              </label>
              <label className="field">
                {t("common.email")}
                <input className="input" required type="email" maxLength={160} value={form.email} onChange={(event) => setForm({ ...form, email: event.target.value })} />
              </label>
              <label className="field">
                {t("users.role")}
                <select className="input" required value={form.id_role || ""} onChange={(event) => setForm({ ...form, id_role: Number(event.target.value) })}>
                  <option value="" disabled>{t("demo.chooseRole")}</option>
                  {data.roles.map((role) => <option key={role.id_role} value={role.id_role}>{role.nama_role.replaceAll("_", " ")}</option>)}
                </select>
              </label>
              <label className="field">
                {t("login.password")}
                <input className="input" type="password" required={editing === null} minLength={8} maxLength={128} autoComplete="new-password" value={form.password} onChange={(event) => setForm({ ...form, password: event.target.value })} />
                {editing !== null && <small className="muted">{t("demo.keepPassword")}</small>}
              </label>
              <label className="demo-account-status">
                <input type="checkbox" checked={form.status_aktif} onChange={(event) => setForm({ ...form, status_aktif: event.target.checked })} />
                {t("demo.active")}
              </label>
              <div className="demo-account-actions">
                {editing !== null && <button type="button" className="button button-ghost" onClick={resetForm}>{t("common.cancel")}</button>}
                <button type="submit" className="button button-primary">{t("common.save")}</button>
              </div>
            </fieldset>
          </form>

          {data.accounts.length ? (
            <div className="table-wrap">
              <table className="data-table">
                <thead><tr><th>{t("users.name")}</th><th>{t("common.email")}</th><th>{t("users.role")}</th><th>{t("demo.active")}</th><th>{t("common.edit")}</th></tr></thead>
                <tbody>
                  {data.accounts.map((account) => (
                    <tr key={account.id_pengguna}>
                      <td>{account.nama}</td>
                      <td>{account.email}</td>
                      <td>{account.role.replaceAll("_", " ")}</td>
                      <td>{t(account.status_aktif ? "demo.active" : "demo.inactive")}</td>
                      <td>
                        <button type="button" className="button button-ghost" disabled={busy} onClick={() => {
                          setEditing(account.id_pengguna);
                          setForm({ nama: account.nama, email: account.email, id_role: account.id_role, password: "", status_aktif: account.status_aktif });
                        }}>{t("common.edit")}</button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          ) : <p className="muted">{t("demo.empty")}</p>}
        </>
      )}
    </section>
  );
}
