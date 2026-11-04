"use client";

import { useEffect, useState } from "react";
import { IotCrudPage } from "@/components/IotCrudPage";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";

type Device = {
  id_perangkat: number;
  kode_perangkat: string;
  nama_perangkat: string;
};
type SensorType = {
  id_jenis_sensor: number;
  nama_jenis: string;
  satuan_ukur: string | null;
};
type Product = { id_produk: number; kode_produk: string; nama_produk: string };
type Page<T> = { items: T[] };

export default function SensorsPage() {
  const { t } = useI18n();
  const [devices, setDevices] = useState<Device[]>([]);
  const [types, setTypes] = useState<SensorType[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
  useEffect(() => {
    Promise.all([
      api<Page<Device>>("/iot/devices?page=1&page_size=100&deleted=false"),
      api<SensorType[]>("/iot/sensor-types"),
      api<Page<Product>>("/products?page=1&page_size=100"),
    ])
      .then(([deviceData, typeData, productData]) => {
        setDevices(deviceData.items);
        setTypes(typeData);
        setProducts(productData.items);
      })
      .catch(() => null);
  }, []);
  return (
    <IotCrudPage
      title={t("iot.sensorsTitle")}
      description={t("iot.sensorsDescription")}
      singular={t("iot.sensor")}
      endpoint="/iot/sensors"
      idKey="id_sensor"
      nameKey="nama_sensor"
      deletedPermissionPrefix="iot.sensors.deleted"
      fields={[
        { key: "kode_sensor", label: t("iot.sensorCode"), required: true },
        { key: "nama_sensor", label: t("iot.sensorName") },
        {
          key: "id_perangkat",
          label: t("iot.device"),
          type: "select",
          required: true,
          options: devices.map((item) => ({
            value: item.id_perangkat,
            label: `${item.kode_perangkat} · ${item.nama_perangkat}`,
          })),
        },
        {
          key: "id_jenis_sensor",
          label: t("iot.sensorType"),
          type: "select",
          required: true,
          options: types.map((item) => ({
            value: item.id_jenis_sensor,
            label: `${item.nama_jenis} (${item.satuan_ukur ?? "-"})`,
          })),
        },
        {
          key: "id_produk",
          label: t("iot.measuredProduct"),
          type: "select",
          nullable: true,
          options: products.map((item) => ({
            value: item.id_produk,
            label: `${item.kode_produk} · ${item.nama_produk}`,
          })),
        },
        {
          key: "is_aktif",
          label: t("common.active"),
          type: "checkbox",
          defaultValue: true,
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
        {
          key: "nama_jenis",
          label: t("iot.sensorType"),
          render: (row) =>
            `${String(row.nama_jenis)} (${String(row.satuan_ukur ?? "-")})`,
        },
        { key: "kode_perangkat", label: t("iot.device") },
        { key: "nama_gudang", label: t("inventory.warehouse") },
        {
          key: "nama_produk",
          label: t("iot.measuredProduct"),
          render: (row) => (row.nama_produk ? String(row.nama_produk) : "—"),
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
          key: "calibration_factor",
          label: t("iot.calibration"),
          render: (row) =>
            row.calibration_factor ? (
              <span>
                {String(row.calibration_factor)}
                <small className="product-code">
                  {row.calibrated_at
                    ? `${t("iot.calibratedAt")}: ${new Date(String(row.calibrated_at)).toLocaleDateString()}`
                    : t("iot.notCalibrated")}
                </small>
                {row.calibration_reference ? (
                  <small className="product-code">
                    {String(row.calibration_reference)}
                  </small>
                ) : null}
              </span>
            ) : (
              t("iot.notCalibrated")
            ),
        },
      ]}
    />
  );
}
