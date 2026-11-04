"use client";
import { MasterCrudPage } from "@/components/MasterCrudPage";
import { useI18n } from "@/i18n/I18nProvider";

export default function UnitsPage() {
  const { t } = useI18n();
  return (
    <MasterCrudPage
      title={t("units.title")}
      description={t("units.description")}
      singular={t("units.singular")}
      endpoint="/units"
      resource="units"
      idKey="id_satuan"
      nameKey="nama_satuan"
      fields={[
        { key: "nama_satuan", label: t("units.name"), required: true },
        {
          key: "simbol",
          label: t("units.symbol"),
          placeholder: t("units.placeholder"),
        },
      ]}
      columns={[
        { key: "nama_satuan", label: t("units.name") },
        { key: "simbol", label: t("units.symbol") },
        {
          key: "jumlah_produk",
          label: t("units.productCount"),
          render: (row) =>
            t("units.products", { count: Number(row.jumlah_produk ?? 0) }),
        },
      ]}
    />
  );
}
