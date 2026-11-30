"use client";

import { useEffect, useState } from "react";
import { api } from "@/lib/api";
import { useI18n } from "@/i18n/I18nProvider";

type Deliveries = {
  smtp_configured: boolean;
  enabled: boolean;
  recipient: string;
  items: { id: number; category: string; status: string; recipient: string; attempts: number; error: string | null; created_at: string }[];
};

export function NotificationDeliveries() {
  const { t, formatDate } = useI18n();
  const [data, setData] = useState<Deliveries | null>(null);
  const [error, setError] = useState("");
  useEffect(() => {
    let active = true;
    const load = async () => {
      try {
        const result = await api<Deliveries>("/settings/notification-deliveries");
        if (active) { setData(result); setError(""); }
      } catch (reason) {
        if (active) setError(reason instanceof Error ? reason.message : t("common.loadFailed"));
      }
    };
    void load();
    const timer = window.setInterval(load, 15000);
    window.addEventListener("simpas-settings-updated", load);
    return () => {
      active = false;
      window.clearInterval(timer);
      window.removeEventListener("simpas-settings-updated", load);
    };
  }, [t]);
  return (
    <div>
      <h3>{t("notifications.history")}</h3>
      {error && <p className="error-box">{error}</p>}
      {data && (
        <>
          <p className="muted">
            {t("notifications.recipient", { email: data.recipient })} · {t(data.smtp_configured ? "notifications.smtpReady" : "notifications.smtpMissing")}
          </p>
          <p className="muted">{t(data.enabled ? "notifications.running" : "notifications.stopped")}</p>
          {data.items.length > 0 ? (
            <div className="table-wrap"><table className="data-table">
              <thead><tr><th>{t("notifications.time")}</th><th>{t("notifications.type")}</th><th>{t("common.status")}</th></tr></thead>
              <tbody>{data.items.map((item) => (
                <tr key={item.id}>
                  <td>{formatDate(item.created_at)}</td>
                  <td>{t(`notifications.category.${item.category}`)}</td>
                  <td>{t(`notifications.status.${item.status}`)} ({item.attempts}/3)
                    {item.error && <small className="muted">{item.error}</small>}
                  </td>
                </tr>
              ))}</tbody>
            </table></div>
          ) : <p className="muted">{t("notifications.empty")}</p>}
        </>
      )}
    </div>
  );
}
