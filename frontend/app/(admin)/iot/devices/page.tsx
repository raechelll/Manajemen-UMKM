"use client";

import { useEffect, useState } from "react";
import { IotCrudPage } from "@/components/IotCrudPage";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";

type Warehouse = { id_gudang: number; nama_gudang: string };

export default function DevicesPage() {
  const { t, formatDate } = useI18n();
  const [warehouses, setWarehouses] = useState<Warehouse[]>([]);
  useEffect(() => {
    api<Warehouse[]>("/warehouses")
      .then(setWarehouses)
      .catch(() => null);
  }, []);
  return (
    <IotCrudPage
      title={t("iot.devicesTitle")}
      description={t("iot.devicesDescription")}
      singular={t("iot.device")}
      endpoint="/iot/devices"
      idKey="id_perangkat"
      nameKey="nama_perangkat"
      deletedPermissionPrefix="iot.devices.deleted"
      fields={[
        { key: "kode_perangkat", label: t("iot.deviceCode"), required: true },
        { key: "nama_perangkat", label: t("iot.deviceName"), required: true },
        { key: "tipe_perangkat", label: t("iot.deviceType") },
        {
          key: "id_gudang",
          label: t("inventory.warehouse"),
          type: "select",
          required: true,
          options: warehouses.map((item) => ({
            value: item.id_gudang,
            label: item.nama_gudang,
          })),
        },
        {
          key: "status",
          label: t("iot.deviceEnabled"),
          type: "select",
          required: true,
          defaultValue: "OFFLINE",
          normalizeValue: (value) => value === "NONAKTIF" ? "NONAKTIF" : "OFFLINE",
          options: [
            { value: "OFFLINE", label: t("iot.autoConnectionStatus") },
            { value: "NONAKTIF", label: t("iot.deviceStatus.NONAKTIF") },
          ],
        },
      ]}
      columns={[
        {
          key: "nama_perangkat",
          label: t("iot.device"),
          render: (row) => (
            <span>
              {String(row.nama_perangkat)}
              <small className="product-code">
                {String(row.kode_perangkat)}
              </small>
            </span>
          ),
        },
        { key: "tipe_perangkat", label: t("iot.deviceType") },
        { key: "nama_gudang", label: t("inventory.warehouse") },
        {
          key: "status",
          label: t("common.status"),
          render: (row) => (
            <span
              className={`badge ${row.status === "ONLINE" ? "" : row.status === "GANGGUAN" ? "amber" : "inactive"}`}
            >
              {t(`iot.deviceStatus.${String(row.status)}`)}
            </span>
          ),
        },
        { key: "jumlah_sensor", label: t("iot.sensorCount") },
        {
          key: "waktu_terakhir_online",
          label: t("iot.lastConnected"),
          render: (row) => row.waktu_terakhir_online
            ? formatDate(String(row.waktu_terakhir_online), { dateStyle: "medium", timeStyle: "medium" })
            : t("iot.neverConnected"),
        },
        {
          key: "firmware_version",
          label: t("iot.firmwareVersion"),
          render: (row) => (
            <span>
              {row.firmware_version ? String(row.firmware_version) : "—"}
              {row.alasan_boot ? (
                <small className="product-code">
                  {t("iot.bootReason")}: {String(row.alasan_boot)}
                </small>
              ) : null}
            </span>
          ),
        },
        {
          key: "status_sensor",
          label: t("iot.sensorHealth"),
          render: (row) => {
            const statuses = Object.entries(
              (row.status_sensor as Record<string, unknown> | null) ?? {},
            );
            return statuses.length ? (
              <span>
                {statuses.map(([code, status]) => (
                  <small className="product-code" key={code}>
                    {code}: {String(status)}
                  </small>
                ))}
              </span>
            ) : (
              "—"
            );
          },
        },
        {
          key: "heartbeat_terakhir",
          label: t("iot.lastHeartbeat"),
          render: (row) =>
            row.heartbeat_terakhir
              ? formatDate(String(row.heartbeat_terakhir), {
                  dateStyle: "medium",
                  timeStyle: "short",
                })
              : t("iot.neverConnected"),
        },
      ]}
    />
  );
}
