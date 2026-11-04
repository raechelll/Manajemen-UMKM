"use client";
import { FormEvent, useEffect, useState } from "react";
import { Icon } from "@/components/Icons";
import { Modal } from "@/components/Modal";
import { api } from "@/lib/api";
import type { Permission, Role, User } from "@/lib/types";
import { useI18n } from "@/i18n/I18nProvider";

const menuAccess = [
  { key: "nav.dashboard", codes: ["dashboard.read"] },
  { key: "nav.master", codes: ["master.read", "master.update"] },
  { key: "nav.purchases", codes: ["purchases.read", "purchases.create", "purchases.update", "purchases.submit", "purchases.cancel"] },
  { key: "nav.receipts", codes: ["receipts.read", "receipts.create"] },
  { key: "nav.sales", codes: ["sales.read", "sales.create", "sales.update", "sales.complete", "sales.cancel"] },
  { key: "nav.inventory", codes: ["inventory.read", "inventory.update", "inventory.adjust"] },
  { key: "nav.iot", codes: ["iot.read", "iot.update"] },
  { key: "nav.analytics", codes: ["analytics.read", "analytics.update"] },
  { key: "nav.reports", codes: ["reports.read"] },
  { key: "nav.users", codes: ["users.read", "users.update", "users.reset_password"] },
  { key: "nav.roles", codes: ["roles.read", "roles.update"] },
  { key: "nav.logs", codes: ["logs.read"] },
  { key: "nav.database", codes: ["database.manage"] },
  { key: "nav.settings", codes: ["settings.update"] },
];

const deletedAccess = [
  { key: "nav.products", codes: ["products.deleted.read", "products.deleted.restore", "products.deleted.delete"] },
  { key: "nav.categories", codes: ["categories.deleted.read", "categories.deleted.restore", "categories.deleted.delete"] },
  { key: "nav.units", codes: ["units.deleted.read", "units.deleted.restore", "units.deleted.delete"] },
  { key: "nav.suppliers", codes: ["suppliers.deleted.read", "suppliers.deleted.restore", "suppliers.deleted.delete"] },
  { key: "nav.warehouses", codes: ["warehouses.deleted.read", "warehouses.deleted.restore", "warehouses.deleted.delete"] },
  { key: "nav.customers", codes: ["customers.deleted.read", "customers.deleted.restore", "customers.deleted.delete"] },
  { key: "nav.users", codes: ["users.deleted.read", "users.deleted.restore", "users.deleted.delete"] },
  { key: "nav.iotDevices", codes: ["iot.devices.deleted.read", "iot.devices.deleted.restore", "iot.devices.deleted.delete"] },
  { key: "nav.iotSensors", codes: ["iot.sensors.deleted.read", "iot.sensors.deleted.restore", "iot.sensors.deleted.delete"] },
  { key: "nav.iotThresholds", codes: ["iot.thresholds.deleted.read", "iot.thresholds.deleted.restore", "iot.thresholds.deleted.delete"] },
  { key: "nav.predictionModels", codes: ["analytics.models.deleted.read", "analytics.models.deleted.restore", "analytics.models.deleted.delete"] },
];

export default function Roles() {
  const { t } = useI18n();
  const [roles, setRoles] = useState<Role[]>([]);
  const [permissions, setPermissions] = useState<Permission[]>([]);
  const [users, setUsers] = useState<User[]>([]);
  const [currentUser, setCurrentUser] = useState<User | null>(null);
  const [selected, setSelected] = useState<Role | null>(null);
  const [description, setDescription] = useState("");
  const [checked, setChecked] = useState<string[]>([]);
  const [error, setError] = useState("");
  const [toast, setToast] = useState("");
  const [confirming, setConfirming] = useState(false);
  async function load() {
    const [r, p, u, me] = await Promise.all([
      api<Role[]>("/roles"),
      api<Permission[]>("/roles/permissions"),
      api<User[]>("/users").catch(() => []),
      api<User>("/auth/me"),
    ]);
    setRoles(r);
    setPermissions(p);
    setUsers(u);
    setCurrentUser(me);
  }
  useEffect(() => {
    load().catch((e) =>
      setError(e instanceof Error ? e.message : "Gagal memuat hak akses"),
    );
  }, []);
  const permissionCodes = new Set(permissions.map((permission) => permission.kode));
  const canEditRoles = Boolean(currentUser?.is_superadmin || currentUser?.role.permissions.some((permission) => permission.kode === "roles.update"));
  const canViewUsers = Boolean(currentUser?.is_superadmin || currentUser?.role.permissions.some((permission) => permission.kode === "users.read"));
  function open(role: Role) {
    setSelected(role);
    setDescription(role.deskripsi ?? "");
    setChecked(role.permissions.map((p) => p.kode));
    setError("");
  }
  function toggleSet(codes: string[]) {
    const enabled = codes.length > 0 && codes.every((code) => checked.includes(code));
    setChecked((current) => enabled
      ? current.filter((code) => !codes.includes(code))
      : [...new Set([...current, ...codes])]);
  }
  function requestSave(e: FormEvent) {
    e.preventDefault();
    setConfirming(true);
  }
  async function save() {
    if (!selected) return;
    try {
      await api(`/roles/${selected.id_role}`, {
        method: "PUT",
        body: JSON.stringify({ deskripsi: description, permissions: checked }),
      });
      setConfirming(false);
      setSelected(null);
      setToast(t("roles.saved"));
      setTimeout(() => setToast(""), 3000);
      await load();
    } catch (e) {
      setError(e instanceof Error ? e.message : t("common.saveFailed"));
    }
  }
  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("roles.title")}</h2>
          <p>{t("roles.description")}</p>
        </div>
        <span className="badge blue role-access-overview">
          {t("roles.menuAccessSummary", { count: menuAccess.length })} · {t("roles.deletedAccessSummary", { count: deletedAccess.length })}
        </span>
      </div>
      {error && !selected ? <div className="error-box">{error}</div> : null}
      <section className="panel role-table-panel">
        <div className="table-wrap">
          <table className="data-table role-table">
            <thead><tr>
              <th>{t("roles.roleColumn")}</th>
              <th>{t("roles.usersColumn")}</th>
              <th>{t("roles.accessSummaryColumn")}</th>
              <th>{t("common.status")}</th>
              <th>{t("common.actions")}</th>
            </tr></thead>
            <tbody>{roles.map((role) => (
              <tr key={role.id_role}>
                <td><div className="role-table-name"><span><Icon name="shield" /></span><strong>{role.nama_role.replaceAll("_", " ")}</strong></div></td>
                <td>{canViewUsers ? t("roles.userCount", { count: users.filter((u) => u.role.id_role === role.id_role).length }) : "—"}</td>
                <td>
                  {(() => {
                    const codes = new Set(role.permissions.map((permission) => permission.kode));
                    const activeMenus = menuAccess.filter((item) => codes.has(item.codes[0])).length;
                    const activeDeletedTabs = deletedAccess.filter((item) => codes.has(item.codes[0])).length;
                    return <span className="role-access-summary">
                      <strong>{t("roles.menuAccessSummary", { count: activeMenus })}</strong>
                      <small>{t("roles.deletedAccessSummary", { count: activeDeletedTabs })}</small>
                    </span>;
                  })()}
                </td>
                <td>{role.nama_role === "SUPERADMIN" ? <span className="badge superadmin">{t("roles.locked")}</span> : <span className="badge blue">{t("roles.editable")}</span>}</td>
                <td><button className="icon-button" onClick={() => open(role)} title={t("common.detail")} aria-label={`${t("common.detail")} ${role.nama_role}`}><Icon name="eye" /></button></td>
              </tr>
            ))}</tbody>
          </table>
        </div>
      </section>
      {selected && !confirming ? (
        <Modal
          title={t("roles.detail", {
            name: selected.nama_role.replaceAll("_", " "),
          })}
          subtitle={t("roles.detailSubtitle")}
          onClose={() => setSelected(null)}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setSelected(null)}
              >
                {t("common.cancel")}
              </button>
              {selected.nama_role !== "SUPERADMIN" && canEditRoles ? (
                <button className="button button-primary" form="role-form">
                  {t("common.saveChanges")}
                </button>
              ) : null}
            </>
          }
        >
          <form id="role-form" onSubmit={requestSave}>
            {error ? <div className="error-box">{error}</div> : null}
            <section className="role-access-section">
              <h4>{t("roles.menuAccessTitle")}</h4>
              <div className="role-access-table-wrap">
                <table className="role-access-table">
                  <thead><tr><th>{t("roles.menuColumn")}</th><th>{t("roles.crudColumn")}</th></tr></thead>
                  <tbody>{menuAccess.map((item) => {
                    const codes = item.codes.filter((code) => permissionCodes.has(code));
                    const enabled = codes.length > 0 && codes.every((code) => checked.includes(code));
                    return <tr key={item.key}>
                      <td>{t(item.key)}</td>
                      <td><button type="button" className={`permission-toggle ${enabled ? "on" : ""}`} aria-pressed={enabled} disabled={selected.nama_role === "SUPERADMIN" || !canEditRoles || codes.length === 0} onClick={() => toggleSet(codes)}><span className="permission-toggle-track"><i /></span><span>{enabled ? t("roles.enabled") : t("roles.disabled")}</span></button></td>
                    </tr>;
                  })}</tbody>
                </table>
              </div>
            </section>
            <section className="role-access-section deleted-access-section">
              <h4>{t("roles.deletedAccessTitle")}</h4>
              <p>{t("roles.deletedAccessHelp")}</p>
              <div className="role-access-table-wrap">
                <table className="role-access-table">
                  <thead><tr><th>{t("roles.deletedResourceColumn")}</th><th>{t("roles.deletedColumn")}</th></tr></thead>
                  <tbody>{deletedAccess.map((item) => {
                    const codes = item.codes.filter((code) => permissionCodes.has(code));
                    const enabled = codes.length > 0 && codes.every((code) => checked.includes(code));
                    return <tr key={item.key}>
                      <td>{t(item.key)}</td>
                      <td><button type="button" className={`permission-toggle ${enabled ? "on" : ""}`} aria-pressed={enabled} disabled={selected.nama_role === "SUPERADMIN" || !canEditRoles || codes.length === 0} onClick={() => toggleSet(codes)}><span className="permission-toggle-track"><i /></span><span>{enabled ? t("roles.enabled") : t("roles.disabled")}</span></button></td>
                    </tr>;
                  })}</tbody>
                </table>
              </div>
            </section>
            {selected.nama_role === "SUPERADMIN" ? (
              <div className="security-note">
                <Icon name="shield" />
                <div>
                  <strong>{t("roles.superadminLocked")}</strong>
                  <span>
                    Role utama selalu memiliki seluruh izin dan tidak dapat
                    dikurangi.
                  </span>
                </div>
              </div>
            ) : null}
          </form>
        </Modal>
      ) : null}
      {selected && confirming ? (
        <Modal
          title={t("roles.confirmTitle")}
          subtitle={t("roles.confirmBody")}
          onClose={() => setConfirming(false)}
          actions={
            <>
              <button
                className="button button-ghost"
                onClick={() => setConfirming(false)}
              >
                {t("common.cancel")}
              </button>
              <button className="button button-primary" onClick={save}>
                {t("common.confirm")}
              </button>
            </>
          }
        >
          <p className="confirm-copy">
            <strong>{selected.nama_role.replaceAll("_", " ")}</strong>
          </p>
          {error ? <div className="error-box">{error}</div> : null}
        </Modal>
      ) : null}
      {toast ? <div className="toast">{toast}</div> : null}
    </>
  );
}
