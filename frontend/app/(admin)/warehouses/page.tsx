"use client";
import { MasterCrudPage } from "@/components/MasterCrudPage";
import { useI18n } from "@/i18n/I18nProvider";

export default function WarehousesPage() {
  const { t, formatNumber } = useI18n();
  return (
    <MasterCrudPage
      title={t("warehouses.title")}
      description={t("warehouses.description")}
      singular={t("warehouses.singular")}
      endpoint="/warehouses"
      resource="warehouses"
      idKey="id_gudang"
      nameKey="nama_gudang"
      fields={[
        { key: "nama_gudang", label: t("warehouses.name"), required: true },
        { key: "alamat", label: t("warehouses.address"), type: "textarea" },
        { key: "keterangan", label: t("warehouses.notes"), type: "textarea" },
      ]}
      columns={[
        { key: "nama_gudang", label: t("warehouses.name") },
        { key: "alamat", label: t("warehouses.address") },
        {
          key: "total_produk",
          label: t("warehouses.productTotal"),
          render: (row) =>
            t("warehouses.products", { count: Number(row.total_produk ?? 0) }),
        },
        {
          key: "total_stok",
          label: t("warehouses.stockTotal"),
          render: (row) => formatNumber(Number(row.total_stok ?? 0)),
        },
        {
          key: "jumlah_perangkat",
          label: t("warehouses.devices"),
          render: (row) =>
            t("warehouses.deviceCount", {
              count: Number(row.jumlah_perangkat ?? 0),
            }),
        },
        {
          key: "sensor_aktif",
          label: t("warehouses.activeSensors"),
          render: (row) =>
            t("warehouses.sensorCount", {
              count: Number(row.sensor_aktif ?? 0),
            }),
        },
        { key: "keterangan", label: t("warehouses.notes") },
      ]}
    />
  );
}
