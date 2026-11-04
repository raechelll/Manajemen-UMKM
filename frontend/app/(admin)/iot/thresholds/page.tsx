"use client";

import { useEffect, useState } from "react";
import { IotCrudPage } from "@/components/IotCrudPage";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";

type Sensor = {
  id_sensor: number;
  kode_sensor: string;
  nama_sensor: string;
  satuan_ukur: string | null;
};
type Page<T> = { items: T[] };

export default function ThresholdsPage() {
  const { t, formatDate, formatNumber } = useI18n();
  const [sensors, setSensors] = useState<Sensor[]>([]);
  useEffect(() => {
    api<Page<Sensor>>("/iot/sensors?page=1&page_size=100&deleted=false")
      .then((data) => setSensors(data.items))
      .catch(() => null);
  }, []);
  return (
    <IotCrudPage
      title={t("iot.thresholdsTitle")}
      description={t("iot.thresholdsDescription")}
      singular={t("iot.threshold")}
      endpoint="/iot/thresholds"
      idKey="id_ambang"
      nameKey="nama_sensor"
      deletedPermissionPrefix="iot.thresholds.deleted"
      fields={[
        {
          key: "id_sensor",
          label: t("iot.sensor"),
          type: "select",
          required: true,
          options: sensors.map((item) => ({
            value: item.id_sensor,
            label: `${item.kode_sensor} · ${item.nama_sensor}`,
          })),
        },
        {
          key: "nilai_minimum",
          label: t("iot.minimum"),
          type: "number",
          nullable: true,
        },
        {
          key: "nilai_maksimum",
          label: t("iot.maximum"),
          type: "number",
          nullable: true,
        },
        {
          key: "berlaku_mulai",
          label: t("iot.validFrom"),
          type: "datetime-local",
          nullable: true,
        },
        {
          key: "berlaku_sampai",
          label: t("iot.validUntil"),
          type: "datetime-local",
          nullable: true,
        },
      ]}
      columns={[
        {
          key: "nama_sensor",
          label: t("iot.sensor"),
          render: (row) => (
            <span>
              {String(row.nama_sensor)}
              <small className="product-code">{String(row.kode_sensor)}</small>
            </span>
          ),
        },
        { key: "kode_perangkat", label: t("iot.device") },
        { key: "nama_gudang", label: t("inventory.warehouse") },
        {
          key: "nilai_minimum",
          label: t("iot.minimum"),
          render: (row) =>
            row.nilai_minimum === null
              ? "—"
              : `${formatNumber(Number(row.nilai_minimum))} ${String(row.satuan_ukur ?? "")}`,
        },
        {
          key: "nilai_maksimum",
          label: t("iot.maximum"),
          render: (row) =>
            row.nilai_maksimum === null
              ? "—"
              : `${formatNumber(Number(row.nilai_maksimum))} ${String(row.satuan_ukur ?? "")}`,
        },
        {
          key: "berlaku_mulai",
          label: t("iot.validFrom"),
          render: (row) =>
            formatDate(String(row.berlaku_mulai), {
              dateStyle: "medium",
              timeStyle: "short",
            }),
        },
      ]}
    />
  );
}
