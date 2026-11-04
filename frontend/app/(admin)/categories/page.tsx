"use client";
import { MasterCrudPage } from "@/components/MasterCrudPage";
import { useI18n } from "@/i18n/I18nProvider";

export default function CategoriesPage() {
  const { t } = useI18n();
  return (
    <MasterCrudPage
      title={t("categories.title")}
      description={t("categories.description")}
      singular={t("categories.singular")}
      endpoint="/categories"
      resource="categories"
      idKey="id_kategori"
      nameKey="nama_kategori"
      fields={[
        { key: "nama_kategori", label: t("categories.name"), required: true },
      ]}
      columns={[
        { key: "nama_kategori", label: t("categories.name") },
        {
          key: "jumlah_produk",
          label: t("categories.productCount"),
          render: (row) =>
            t("categories.products", { count: Number(row.jumlah_produk ?? 0) }),
        },
      ]}
    />
  );
}
