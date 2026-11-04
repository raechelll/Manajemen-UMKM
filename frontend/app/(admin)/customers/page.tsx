"use client";
import { MasterCrudPage } from "@/components/MasterCrudPage";
import { useI18n } from "@/i18n/I18nProvider";

export default function CustomersPage() {
  const { t } = useI18n();
  return (
    <MasterCrudPage
      title={t("customers.title")}
      description={t("customers.description")}
      singular={t("customers.singular")}
      endpoint="/customers"
      resource="customers"
      idKey="id_pelanggan"
      nameKey="nama"
      paginated
      fields={[
        { key: "nama", label: t("customers.name"), required: true },
        { key: "telepon", label: t("customers.phone") },
        { key: "email", label: t("common.email"), type: "email" },
        { key: "alamat", label: t("customers.address"), type: "textarea" },
      ]}
      columns={[
        { key: "nama", label: t("customers.name") },
        { key: "telepon", label: t("customers.phone") },
        { key: "email", label: t("common.email") },
        { key: "alamat", label: t("customers.address") },
      ]}
    />
  );
}
