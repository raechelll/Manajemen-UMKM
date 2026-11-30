"use client";

import { FormEvent, useCallback, useEffect, useState } from "react";
import { Icon } from "@/components/Icons";
import { FilePicker } from "@/components/FilePicker";
import { useI18n } from "@/i18n/I18nProvider";
import { API_URL, api } from "@/lib/api";
import type { User } from "@/lib/types";
import { DemoAccountsSettings } from "@/components/DemoAccountsSettings";
import { NotificationDeliveries } from "@/components/NotificationDeliveries";

type Settings = {
  site_name: string;
  site_short_name: string;
  site_tagline: string;
  support_email: string;
  timezone: string;
  manager_name: string;
  company_address: string;
  contact_phone: string;
  logo_url: string;
  favicon_url: string;
  notification_email_enabled: string;
  notification_worker_enabled: string;
  notify_low_stock: string;
  notify_iot_alerts: string;
  daily_digest: string;
  security_session_minutes: string;
  security_min_password_length: string;
  security_location_audit: string;
};
type Service = {
  status: "online" | "offline" | "connected" | "disconnected";
  latency_ms: number | null;
};
type ServiceStatus = { database: Service; mqtt: Service; checked_at: string };
type SettingsTab = "identity" | "services" | "notifications" | "security" | "demo";

const initial: Settings = {
  site_name: "",
  site_short_name: "",
  site_tagline: "",
  support_email: "",
  timezone: "Asia/Jakarta",
  manager_name: "",
  company_address: "",
  contact_phone: "",
  logo_url: "",
  favicon_url: "",
  notification_email_enabled: "true",
  notification_worker_enabled: "false",
  notify_low_stock: "true",
  notify_iot_alerts: "true",
  daily_digest: "false",
  security_session_minutes: "480",
  security_min_password_length: "8",
  security_location_audit: "true",
};

export default function SettingsPage() {
  const { t, formatDate } = useI18n();
  const [form, setForm] = useState(initial);
  const [status, setStatus] = useState<ServiceStatus | null>(null);
  const [tab, setTab] = useState<SettingsTab>("identity");
  const [error, setError] = useState("");
  const [statusError, setStatusError] = useState("");
  const [toast, setToast] = useState("");
  const [loading, setLoading] = useState(true);
  const [checking, setChecking] = useState(false);
  const [canManageDemo, setCanManageDemo] = useState(false);

  const checkServices = useCallback(async () => {
    setChecking(true);
    setStatusError("");
    try {
      setStatus(await api<ServiceStatus>("/settings/service-status"));
    } catch (requestError) {
      setStatusError(
        requestError instanceof Error
          ? requestError.message
          : "Status layanan tidak dapat diperiksa",
      );
    } finally {
      setChecking(false);
    }
  }, []);

  useEffect(() => {
    Promise.allSettled([
      api<Settings>("/settings"),
      api<ServiceStatus>("/settings/service-status"),
      api<User>("/auth/me"),
    ])
      .then(([settingsResult, servicesResult, userResult]) => {
        if (userResult.status === "fulfilled") setCanManageDemo(userResult.value.is_superadmin);
        if (settingsResult.status === "fulfilled")
          setForm(settingsResult.value);
        else
          setError(
            settingsResult.reason instanceof Error
              ? settingsResult.reason.message
              : t("common.loadFailed"),
          );
        if (servicesResult.status === "fulfilled")
          setStatus(servicesResult.value);
        else
          setStatusError(
            servicesResult.reason instanceof Error
              ? servicesResult.reason.message
              : "Status layanan tidak dapat diperiksa",
          );
      })
      .finally(() => setLoading(false));
  }, []);

  async function save(event: FormEvent) {
    event.preventDefault();
    setError("");
    try {
      setForm(
        await api<Settings>("/settings", {
          method: "PUT",
          body: JSON.stringify(form),
        }),
      );
      window.dispatchEvent(new Event("simpas-settings-updated"));
      setToast(t("settings.saved"));
      setTimeout(() => setToast(""), 3000);
    } catch (requestError) {
      setError(
        requestError instanceof Error
          ? requestError.message
          : t("common.saveFailed"),
      );
    }
  }

  async function upload(kind: "logo" | "favicon", file?: File) {
    if (!file) return;
    setError("");
    const body = new FormData();
    body.append("file", file);
    try {
      const result = await api<{ url: string }>(`/settings/assets/${kind}`, {
        method: "POST",
        body,
      });
      setForm((value) => ({ ...value, [`${kind}_url`]: result.url }));
      window.dispatchEvent(new Event("simpas-settings-updated"));
    } catch (requestError) {
      setError(
        requestError instanceof Error
          ? requestError.message
          : t("common.actionFailed"),
      );
    }
  }

  function showServices() {
    setTab("services");
    void checkServices();
  }

  return (
    <>
      <div className="page-head">
        <div>
          <h2>
            {tab === "identity"
              ? t("settings.identity")
              : tab === "services"
                ? t("settings.services")
                : tab === "notifications"
                  ? t("settings.notifications")
                  : tab === "demo" ? t("demo.title") : t("settings.security")}
          </h2>
          <p>
            {tab === "identity"
              ? t("settings.identityDescription")
              : tab === "services"
                ? t("settings.servicesDescription")
                : tab === "notifications"
                  ? "Atur pemberitahuan stok, perangkat IoT, dan ringkasan aktivitas."
                  : tab === "demo" ? t("demo.description") : "Atur durasi sesi, standar password, dan audit lokasi."}
          </p>
        </div>
      </div>
      <section className="settings-layout">
        <aside className="panel settings-menu">
          <button
            className={tab === "identity" ? "active" : ""}
            onClick={() => setTab("identity")}
          >
            <Icon name="settings" /> <span>{t("settings.systemIdentity")}</span>
          </button>
          <button
            className={tab === "services" ? "active" : ""}
            onClick={showServices}
          >
            <Icon name="pulse" /> <span>{t("settings.services")}</span>
          </button>
          <button
            className={tab === "notifications" ? "active" : ""}
            onClick={() => setTab("notifications")}
          >
            <Icon name="bell" /> <span>{t("settings.notifications")}</span>
          </button>
          <button
            className={tab === "security" ? "active" : ""}
            onClick={() => setTab("security")}
          >
            <Icon name="shield" /> <span>{t("settings.security")}</span>
          </button>
          {canManageDemo && (
            <button className={tab === "demo" ? "active" : ""} onClick={() => setTab("demo")}>
              <Icon name="users" /> <span>{t("demo.title")}</span>
            </button>
          )}
        </aside>

        {tab === "demo" ? <DemoAccountsSettings /> : tab === "identity" ? (
          <form className="panel settings-form" onSubmit={save}>
            {loading ? (
              <div className="loading-state">{t("settings.loading")}</div>
            ) : (
              <>
                {error ? <div className="error-box">{error}</div> : null}
                <div className="form-grid">
                  <div className="field">
                    <label>{t("settings.siteName")}</label>
                    <input
                      className="input"
                      required
                      minLength={2}
                      value={form.site_name}
                      onChange={(event) =>
                        setForm({ ...form, site_name: event.target.value })
                      }
                    />
                  </div>
                  <div className="field">
                    <label>{t("settings.supportEmail")}</label>
                    <input
                      className="input"
                      type="email"
                      required
                      value={form.support_email}
                      onChange={(event) =>
                        setForm({ ...form, support_email: event.target.value })
                      }
                    />
                  </div>
                  <div className="field">
                    <label>{t("settings.managerName")}</label>
                    <input
                      className="input"
                      value={form.manager_name}
                      onChange={(event) =>
                        setForm({ ...form, manager_name: event.target.value })
                      }
                    />
                  </div>
                  <div className="field">
                    <label>{t("settings.contactPhone")}</label>
                    <input
                      className="input"
                      value={form.contact_phone}
                      onChange={(event) =>
                        setForm({ ...form, contact_phone: event.target.value })
                      }
                    />
                  </div>
                  <div className="field form-span">
                    <label>{t("settings.companyAddress")}</label>
                    <textarea
                      className="input textarea"
                      value={form.company_address}
                      onChange={(event) =>
                        setForm({
                          ...form,
                          company_address: event.target.value,
                        })
                      }
                    />
                  </div>
                  <div className="field">
                    <label>{t("settings.websiteLogo")}</label>
                    <FilePicker
                      accept="image/png,image/jpeg,image/webp,image/svg+xml"
                      onChange={(file) => void upload("logo", file)}
                      buttonLabel={t("settings.chooseLogo")}
                    />
                    {form.logo_url ? (
                      <img
                        className="settings-asset-preview"
                        src={`${API_URL}${form.logo_url}`}
                        alt={t("settings.websiteLogo")}
                      />
                    ) : null}
                  </div>
                  <div className="field">
                    <label>{t("settings.favicon")}</label>
                    <FilePicker
                      accept="image/png,image/x-icon,image/svg+xml"
                      onChange={(file) => void upload("favicon", file)}
                      buttonLabel={t("settings.chooseFavicon")}
                    />
                    {form.favicon_url ? (
                      <img
                        className="settings-asset-preview favicon"
                        src={`${API_URL}${form.favicon_url}`}
                        alt={t("settings.favicon")}
                      />
                    ) : null}
                  </div>
                  <div className="field">
                    <label>{t("settings.timezone")}</label>
                    <select
                      className="input"
                      value={form.timezone}
                      onChange={(event) =>
                        setForm({ ...form, timezone: event.target.value })
                      }
                    >
                      <option>Asia/Jakarta</option>
                      <option>Asia/Makassar</option>
                      <option>Asia/Jayapura</option>
                    </select>
                  </div>
                </div>
                <div className="form-actions">
                  <button className="button button-primary">
                    <Icon name="check" /> {t("settings.save")}
                  </button>
                </div>
              </>
            )}
          </form>
        ) : tab === "services" ? (
          <section className="panel service-status-panel">
            <header className="service-status-head">
              <div>
                <h3>{t("settings.health")}</h3>
                <p>{t("settings.healthDescription")}</p>
              </div>
              <button
                className="button button-ghost button-sm"
                onClick={() => void checkServices()}
                disabled={checking}
              >
                <Icon name="pulse" />{" "}
                {checking ? t("settings.checking") : t("settings.recheck")}
              </button>
            </header>
            {statusError ? (
              <div className="error-box">{statusError}</div>
            ) : null}
            {!status ? (
              <div className="loading-state">
                {t("settings.checkingStatus")}
              </div>
            ) : (
              <div className="service-status-grid">
                <article className="service-card">
                  <div
                    className={`service-mark ${status.mqtt.status === "connected" ? "healthy" : "down"}`}
                  >
                    <Icon name="radio" />
                  </div>
                  <div>
                    <span>{t("settings.mqttBroker")}</span>
                    <strong>
                      {status.mqtt.status === "connected"
                        ? t("settings.connected")
                        : t("settings.disconnected")}
                    </strong>
                    <small>
                      {status.mqtt.latency_ms === null
                        ? t("settings.unreachableBroker")
                        : `${t("settings.response", { latency: status.mqtt.latency_ms })} · mqtt:1883`}
                    </small>
                  </div>
                </article>
                <article className="service-card">
                  <div
                    className={`service-mark ${status.database.status === "online" ? "healthy" : "down"}`}
                  >
                    <Icon name="boxes" />
                  </div>
                  <div>
                    <span>{t("settings.database")}</span>
                    <strong>
                      {status.database.status === "online"
                        ? t("settings.online")
                        : t("settings.offline")}
                    </strong>
                    <small>
                      {status.database.latency_ms === null
                        ? t("settings.unreachableDatabase")
                        : `${t("settings.response", { latency: status.database.latency_ms })} · PostgreSQL`}
                    </small>
                  </div>
                </article>
              </div>
            )}
            {status ? (
              <footer className="service-checked">
                {t("settings.lastCheck", {
                  date: formatDate(status.checked_at, {
                    dateStyle: "long",
                    timeStyle: "medium",
                    timeZone: "Asia/Jakarta",
                  }),
                })}
              </footer>
            ) : null}
          </section>
        ) : (
          <form
            className="panel settings-form settings-preferences"
            onSubmit={save}
          >
            {loading ? (
              <div className="loading-state">{t("settings.loading")}</div>
            ) : (
              <>
                {error ? <div className="error-box">{error}</div> : null}
                {tab === "notifications" ? (
                  <div className="settings-toggle-list">
                    <SettingToggle
                      title={t("notifications.activate")}
                      description={t("notifications.activateHelp")}
                      checked={form.notification_worker_enabled === "true"}
                      onChange={(checked) => setForm({ ...form, notification_worker_enabled: String(checked) })}
                    />
                    <SettingToggle
                      title={t("settings.emailNotifications")}
                      description={t("settings.emailNotificationsHint")}
                      checked={form.notification_email_enabled === "true"}
                      onChange={(checked) =>
                        setForm({
                          ...form,
                          notification_email_enabled: String(checked),
                        })
                      }
                    />
                    <SettingToggle
                      title={t("settings.lowStockAlerts")}
                      description={t("settings.lowStockAlertsHint")}
                      checked={form.notify_low_stock === "true"}
                      onChange={(checked) =>
                        setForm({ ...form, notify_low_stock: String(checked) })
                      }
                    />
                    <SettingToggle
                      title={t("settings.iotAlerts")}
                      description={t("settings.iotAlertsHint")}
                      checked={form.notify_iot_alerts === "true"}
                      onChange={(checked) =>
                        setForm({ ...form, notify_iot_alerts: String(checked) })
                      }
                    />
                    <SettingToggle
                      title={t("settings.dailyDigest")}
                      description={t("settings.dailyDigestHint")}
                      checked={form.daily_digest === "true"}
                      onChange={(checked) =>
                        setForm({ ...form, daily_digest: String(checked) })
                      }
                    />
                    <NotificationDeliveries />
                  </div>
                ) : (
                  <>
                    <div className="form-grid">
                      <div className="field">
                        <label>{t("settings.sessionDuration")}</label>
                        <select
                          className="input"
                          value={form.security_session_minutes}
                          onChange={(event) =>
                            setForm({
                              ...form,
                              security_session_minutes: event.target.value,
                            })
                          }
                        >
                          <option value="30">{t("settings.minutes30")}</option>
                          <option value="60">{t("settings.hour1")}</option>
                          <option value="240">{t("settings.hours4")}</option>
                          <option value="480">{t("settings.hours8")}</option>
                          <option value="1440">{t("settings.hours24")}</option>
                        </select>
                      </div>
                      <div className="field">
                        <label>{t("settings.minimumPassword")}</label>
                        <input
                          className="input"
                          type="number"
                          min="8"
                          max="32"
                          value={form.security_min_password_length}
                          onChange={(event) =>
                            setForm({
                              ...form,
                              security_min_password_length: event.target.value,
                            })
                          }
                        />
                      </div>
                    </div>
                    <div className="settings-toggle-list compact">
                      <SettingToggle
                        title={t("settings.locationAudit")}
                        description={t("settings.locationAuditHint")}
                        checked={form.security_location_audit === "true"}
                        onChange={(checked) =>
                          setForm({
                            ...form,
                            security_location_audit: String(checked),
                          })
                        }
                      />
                    </div>
                    <div className="security-note">
                      <Icon name="shield" />
                      <div>
                        <strong>{t("settings.superadminProtected")}</strong>
                        <span>{t("settings.superadminProtectedHint")}</span>
                      </div>
                    </div>
                  </>
                )}
                <div className="form-actions">
                  <button className="button button-primary" type="submit">
                    <Icon name="check" /> {t("settings.save")}
                  </button>
                </div>
              </>
            )}
          </form>
        )}
      </section>
      {toast ? <div className="toast">{toast}</div> : null}
    </>
  );
}

function SettingToggle({
  title,
  description,
  checked,
  onChange,
}: {
  title: string;
  description: string;
  checked: boolean;
  onChange: (checked: boolean) => void;
}) {
  return (
    <label className="setting-toggle">
      <span>
        <strong>{title}</strong>
        <small>{description}</small>
      </span>
      <input
        type="checkbox"
        checked={checked}
        onChange={(event) => onChange(event.target.checked)}
      />
      <i aria-hidden="true" />
    </label>
  );
}
