"use client";

import { IotCrudPage } from "@/components/IotCrudPage";
import { useI18n } from "@/i18n/I18nProvider";

function formatParameters(value: unknown, algorithm: string, t: (key: string) => string) {
  const params = value && typeof value === "object" ? value as Record<string, unknown> : {};
  if (!Object.keys(params).length) return t("analytics.defaultParameters");
  if (algorithm === "ARIMA" && Array.isArray(params.order)) return `ARIMA (${params.order.join(", ")})`;
  const labels: Record<string, string> = { max_depth: t("analytics.maxDepth"), n_estimators: t("analytics.treeCount") };
  return Object.entries(params).map(([key, item]) => `${labels[key] ?? key.replaceAll("_", " ")}: ${String(item)}`).join(" · ");
}

export default function PredictionModelsPage() {
  const { t, formatDate } = useI18n();
  return (
    <IotCrudPage
      title={t("analytics.modelsTitle")}
      description={t("analytics.modelsDescription")}
      singular={t("analytics.model")}
      endpoint="/analytics/models"
      idKey="id_model"
      nameKey="nama_model"
      writePermission="analytics.update"
      deletedPermissionPrefix="analytics.models.deleted"
      fields={[
        { key: "nama_model", label: t("analytics.modelName"), required: true },
        {
          key: "algoritma",
          label: t("analytics.algorithm"),
          type: "select",
          required: true,
          options: ["LINEAR_REGRESSION", "RANDOM_FOREST", "ARIMA"].map(
            (value) => ({ value, label: t(`analytics.algorithm.${value}`) }),
          ),
        },
        {
          key: "versi",
          label: t("analytics.version"),
          required: true,
          defaultValue: "v1.0",
        },
        {
          key: "parameter_model",
          label: t("analytics.parameters"),
          type: "json",
          required: true,
          defaultValue: "{}",
        },
        {
          key: "is_aktif",
          label: t("common.active"),
          type: "checkbox",
          defaultValue: true,
        },
      ]}
      columns={[
        { key: "nama_model", label: t("analytics.model") },
        {
          key: "algoritma",
          label: t("analytics.algorithm"),
          render: (row) => t(`analytics.algorithm.${String(row.algoritma)}`),
        },
        { key: "versi", label: t("analytics.version") },
        {
          key: "parameter_model",
          label: t("analytics.parameters"),
          render: (row) => <span className="analytics-params-friendly">{formatParameters(row.parameter_model, String(row.algoritma), t)}</span>,
        },
        {
          key: "is_aktif",
          label: t("common.status"),
          render: (row) => (
            <span className={`badge ${row.is_aktif ? "" : "inactive"}`}>
              {row.is_aktif ? t("common.active") : t("common.inactive")}
            </span>
          ),
        },
        {
          key: "tanggal_dibuat",
          label: t("common.createdAt"),
          render: (row) =>
            formatDate(String(row.tanggal_dibuat), { dateStyle: "medium" }),
        },
      ]}
    />
  );
}
