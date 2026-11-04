"use client";

import { AppName } from "@/components/AppIdentity";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";
import type { User } from "@/lib/types";
import { BrandMark, Icon } from "./Icons";
import { PreferenceControls } from "./PreferenceControls";

type NavLink = { href: string; key: string; icon: string; permission?: string };
type NavGroup = { id: string; key: string; icon: string; links: NavLink[] };
const dashboard: NavLink = {
  href: "/dashboard",
  key: "nav.dashboard",
  icon: "dashboard",
  permission: "dashboard.read",
};
const groups: NavGroup[] = [
  {
    id: "master",
    key: "nav.master",
    icon: "database",
    links: [
      {
        href: "/products",
        key: "nav.products",
        icon: "package",
        permission: "master.read",
      },
      {
        href: "/categories",
        key: "nav.categories",
        icon: "tag",
        permission: "master.read",
      },
      {
        href: "/units",
        key: "nav.units",
        icon: "ruler",
        permission: "master.read",
      },
      {
        href: "/suppliers",
        key: "nav.suppliers",
        icon: "truck",
        permission: "master.read",
      },
      {
        href: "/warehouses",
        key: "nav.warehouses",
        icon: "warehouse",
        permission: "master.read",
      },
      {
        href: "/customers",
        key: "nav.customers",
        icon: "customer",
        permission: "master.read",
      },
    ],
  },
  {
    id: "transactions",
    key: "nav.transactions",
    icon: "cart",
    links: [
      {
        href: "/purchases",
        key: "nav.purchases",
        icon: "cart",
        permission: "purchases.read",
      },
      {
        href: "/receipts",
        key: "nav.receipts",
        icon: "receipt",
        permission: "receipts.read",
      },
      {
        href: "/sales",
        key: "nav.sales",
        icon: "send",
        permission: "sales.read",
      },
    ],
  },
  {
    id: "inventory",
    key: "nav.inventory",
    icon: "boxes",
    links: [
      {
        href: "/inventory",
        key: "nav.currentStock",
        icon: "boxes",
        permission: "inventory.read",
      },
      {
        href: "/inventory/movements",
        key: "nav.movements",
        icon: "history",
        permission: "inventory.read",
      },
      {
        href: "/inventory/adjustments",
        key: "nav.adjustments",
        icon: "sliders",
        permission: "inventory.read",
      },
      {
        href: "/inventory/iot-comparison",
        key: "nav.iotStockComparison",
        icon: "pulse",
        permission: "inventory.read",
      },
    ],
  },
  {
    id: "iot",
    key: "nav.iot",
    icon: "radio",
    links: [
      {
        href: "/iot/monitoring",
        key: "nav.iotMonitoring",
        icon: "pulse",
        permission: "iot.read",
      },
      {
        href: "/iot/devices",
        key: "nav.iotDevices",
        icon: "radio",
        permission: "iot.read",
      },
      {
        href: "/iot/sensors",
        key: "nav.iotSensors",
        icon: "pulse",
        permission: "iot.read",
      },
      {
        href: "/iot/thresholds",
        key: "nav.iotThresholds",
        icon: "sliders",
        permission: "iot.read",
      },
      {
        href: "/iot/alerts",
        key: "nav.iotAlerts",
        icon: "alert",
        permission: "iot.read",
      },
    ],
  },
  {
    id: "analytics",
    key: "nav.analytics",
    icon: "trend",
    links: [
      {
        href: "/analytics",
        key: "nav.analyticsDashboard",
        icon: "dashboard",
        permission: "analytics.read",
      },
      {
        href: "/analytics/models",
        key: "nav.predictionModels",
        icon: "database",
        permission: "analytics.read",
      },
      {
        href: "/analytics/run",
        key: "nav.runPrediction",
        icon: "trend",
        permission: "analytics.read",
      },
      {
        href: "/analytics/results",
        key: "nav.predictionResults",
        icon: "log",
        permission: "analytics.read",
      },
      {
        href: "/analytics/restock",
        key: "nav.restockRecommendations",
        icon: "cart",
        permission: "analytics.read",
      },
    ],
  },
  {
    id: "reports",
    key: "nav.reports",
    icon: "log",
    links: [
      {
        href: "/reports/purchases",
        key: "nav.reportPurchases",
        icon: "cart",
        permission: "reports.read",
      },
      {
        href: "/reports/sales",
        key: "nav.reportSales",
        icon: "send",
        permission: "reports.read",
      },
      {
        href: "/reports/inventory",
        key: "nav.reportInventory",
        icon: "boxes",
        permission: "reports.read",
      },
      {
        href: "/reports/iot",
        key: "nav.reportIot",
        icon: "radio",
        permission: "reports.read",
      },
      {
        href: "/reports/predictions",
        key: "nav.reportPredictions",
        icon: "trend",
        permission: "reports.read",
      },
    ],
  },
  {
    id: "access",
    key: "nav.userManagement",
    icon: "users",
    links: [
      {
        href: "/users",
        key: "nav.users",
        icon: "users",
        permission: "users.read",
      },
      {
        href: "/roles",
        key: "nav.roles",
        icon: "shield",
        permission: "roles.read",
      },
    ],
  },
  {
    id: "system",
    key: "nav.administration",
    icon: "settings",
    links: [
      {
        href: "/activity-logs",
        key: "nav.logs",
        icon: "log",
        permission: "logs.read",
      },
      {
        href: "/database",
        key: "nav.database",
        icon: "database",
        permission: "database.manage",
      },
      {
        href: "/settings",
        key: "nav.settings",
        icon: "settings",
        permission: "settings.update",
      },
    ],
  },
];
const titles: Record<string, [string, string]> = {
  "/dashboard": ["page.dashboardTitle", "page.dashboardSubtitle"],
  "/products": ["page.productsTitle", "page.productsSubtitle"],
  "/categories": ["page.categoriesTitle", "page.categoriesSubtitle"],
  "/units": ["page.unitsTitle", "page.unitsSubtitle"],
  "/suppliers": ["page.suppliersTitle", "page.suppliersSubtitle"],
  "/warehouses": ["page.warehousesTitle", "page.warehousesSubtitle"],
  "/customers": ["page.customersTitle", "page.customersSubtitle"],
  "/iot/monitoring": ["page.iotTitle", "page.iotSubtitle"],
  "/iot/devices": ["page.iotDevicesTitle", "page.iotDevicesSubtitle"],
  "/iot/sensors": ["page.iotSensorsTitle", "page.iotSensorsSubtitle"],
  "/iot/thresholds": ["page.iotThresholdsTitle", "page.iotThresholdsSubtitle"],
  "/iot/alerts": ["page.iotAlertsTitle", "page.iotAlertsSubtitle"],
  "/analytics": ["page.analyticsTitle", "page.analyticsSubtitle"],
  "/analytics/models": [
    "page.predictionModelsTitle",
    "page.predictionModelsSubtitle",
  ],
  "/analytics/run": ["page.runPredictionTitle", "page.runPredictionSubtitle"],
  "/analytics/results": [
    "page.predictionResultsTitle",
    "page.predictionResultsSubtitle",
  ],
  "/analytics/restock": ["page.restockTitle", "page.restockSubtitle"],
  "/purchases": ["page.purchasesTitle", "page.purchasesSubtitle"],
  "/receipts": ["page.receiptsTitle", "page.receiptsSubtitle"],
  "/sales": ["page.salesTitle", "page.salesSubtitle"],
  "/inventory": ["page.inventoryTitle", "page.inventorySubtitle"],
  "/inventory/movements": ["page.movementsTitle", "page.movementsSubtitle"],
  "/inventory/adjustments": [
    "page.adjustmentsTitle",
    "page.adjustmentsSubtitle",
  ],
  "/inventory/iot-comparison": [
    "page.iotComparisonTitle",
    "page.iotComparisonSubtitle",
  ],
  "/reports/purchases": ["page.reportPurchasesTitle", "page.reportsSubtitle"],
  "/reports/sales": ["page.reportSalesTitle", "page.reportsSubtitle"],
  "/reports/inventory": ["page.reportInventoryTitle", "page.reportsSubtitle"],
  "/reports/iot": ["page.reportIotTitle", "page.reportsSubtitle"],
  "/reports/predictions": [
    "page.reportPredictionsTitle",
    "page.reportsSubtitle",
  ],
  "/users": ["page.usersTitle", "page.usersSubtitle"],
  "/roles": ["page.rolesTitle", "page.rolesSubtitle"],
  "/activity-logs": ["page.logsTitle", "page.logsSubtitle"],
  "/database": ["page.databaseTitle", "page.databaseSubtitle"],
  "/settings": ["page.settingsTitle", "page.settingsSubtitle"],
  "/profile": ["profile.title", "profile.subtitle"],
};

export function AdminShell({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();
  const { t } = useI18n();
  const [user, setUser] = useState<User | null>(null);
  const [userLoading, setUserLoading] = useState(true);
  const [checkedPath, setCheckedPath] = useState("");
  const [menu, setMenu] = useState(false);
  const [openGroups, setOpenGroups] = useState<Record<string, boolean>>(() =>
    Object.fromEntries(
      groups.map((group) => [
        group.id,
        group.links.some(
          (link) =>
            pathname === link.href || pathname.startsWith(`${link.href}/`),
        ),
      ]),
    ),
  );
  useEffect(() => {
    let active = true;
    setUserLoading(true);
    api<User>("/auth/me")
      .then((currentUser) => {
        if (active) setUser(currentUser);
      })
      .catch(() => {
        if (active) {
          setUser(null);
          router.replace("/login");
        }
      })
      .finally(() => {
        if (active) {
          setCheckedPath(pathname);
          setUserLoading(false);
        }
      });
    return () => {
      active = false;
    };
  }, [pathname, router]);
  useEffect(() => {
    const refreshPermissions = () =>
      api<User>("/auth/me").then(setUser).catch(() => undefined);
    window.addEventListener("focus", refreshPermissions);
    return () => window.removeEventListener("focus", refreshPermissions);
  }, []);
  useEffect(() => {
    if (user)
      void api("/activity-logs/page-view", {
        method: "POST",
        body: JSON.stringify({ path: pathname }),
      }).catch(() => undefined);
  }, [pathname, user]);
  useEffect(() => {
    setMenu(false);
    setOpenGroups((value) => ({
      ...value,
      ...Object.fromEntries(
        groups
          .filter((group) =>
            group.links.some(
              (link) =>
                pathname === link.href || pathname.startsWith(`${link.href}/`),
            ),
          )
          .map((group) => [group.id, true]),
      ),
    }));
  }, [pathname]);
  useEffect(() => {
    document.body.style.overflow = menu ? "hidden" : "";
    return () => {
      document.body.style.overflow = "";
    };
  }, [menu]);
  const permissionSet = new Set(
    user?.role.permissions.map((permission) => permission.kode) ?? [],
  );
  const hasPermission = (code: string) =>
    Boolean(user?.is_superadmin) || permissionSet.has(code);
  const allowed = (link: NavLink) =>
    !link.permission || hasPermission(link.permission);
  const routePermission =
    pathname === dashboard.href
      ? dashboard.permission
      : groups
          .flatMap((group) => group.links)
          .find(
            (link) =>
              pathname === link.href || pathname.startsWith(`${link.href}/`),
          )?.permission;
  const routeAllowed = !routePermission || hasPermission(routePermission);
  async function logout() {
    await api("/auth/logout", { method: "POST" }).catch(() => null);
    router.push("/login");
  }
  const title = titles[pathname] ?? [
    "page.defaultTitle",
    "page.defaultSubtitle",
  ];
  return (
    <div className="app-shell">
      {menu ? (
        <button
          className="sidebar-backdrop"
          aria-label={t("nav.closeMenu")}
          onClick={() => setMenu(false)}
        />
      ) : null}
      <aside className={`sidebar ${menu ? "open" : ""}`}>
        <div className="sidebar-brand">
          <div className="brand">
            <BrandMark compact />
            <span>
              <AppName />
            </span>
          </div>
          <button
            className="icon-button bare sidebar-close"
            onClick={() => setMenu(false)}
            aria-label={t("nav.closeMenu")}
          >
            <Icon name="close" />
          </button>
        </div>
        <nav className="sidebar-nav">
          <div className="nav-label">{t("nav.summary").toUpperCase()}</div>
          {allowed(dashboard) ? (
            <Link
              className={`nav-link ${pathname === dashboard.href ? "active" : ""}`}
              href={dashboard.href}
            >
              <Icon name={dashboard.icon} />
              <span>{t(dashboard.key)}</span>
            </Link>
          ) : null}
          {groups.map((group) => {
            const links = group.links.filter(allowed);
            if (!links.length) return null;
            const active = links.some(
              (link) =>
                pathname === link.href || pathname.startsWith(`${link.href}/`),
            );
            const expanded = openGroups[group.id];
            return (
              <div className="nav-group" key={group.id}>
                <button
                  className={`nav-group-toggle ${active ? "active" : ""}`}
                  onClick={() =>
                    setOpenGroups((value) => ({
                      ...value,
                      [group.id]: !value[group.id],
                    }))
                  }
                  aria-expanded={expanded}
                >
                  <Icon name={group.icon} />
                  <span>{t(group.key)}</span>
                  <Icon
                    className={`nav-caret ${expanded ? "open" : ""}`}
                    name="chevron"
                  />
                </button>
                {expanded ? (
                  <div className="nav-children">
                    {links.map((link) => (
                      <Link
                        key={link.href}
                        className={`nav-link child ${pathname === link.href ? "active" : ""}`}
                        href={link.href}
                      >
                        <Icon name={link.icon} />
                        <span>{t(link.key)}</span>
                      </Link>
                    ))}
                  </div>
                ) : null}
              </div>
            );
          })}
        </nav>
        <div className="sidebar-user">
          <div className="avatar">
            {user?.nama
              .split(" ")
              .map((value) => value[0])
              .join("")
              .slice(0, 2) ?? "--"}
          </div>
          <Link className="user-meta sidebar-profile-link" href="/profile" title={t("profile.open")}>
            <strong>{user?.nama ?? t("common.loading")}</strong>
            <small>{user?.role.nama_role.replaceAll("_", " ") ?? ""}</small>
          </Link>
          <button
            className="icon-button bare"
            onClick={logout}
            title={t("nav.logout")}
          >
            <Icon name="logout" />
          </button>
        </div>
      </aside>
      <div className="main-frame">
        <header className="topbar">
          <div className="topbar-title-wrap">
            <button
              className="icon-button mobile-menu"
              onClick={() => setMenu((value) => !value)}
              aria-label={menu ? t("nav.closeMenu") : t("nav.openMenu")}
            >
              <Icon name={menu ? "close" : "menu"} />
            </button>
            <div className="top-title">
              <h1>{t(title[0])}</h1>
              <p>{t(title[1])}</p>
            </div>
          </div>
          <div className="top-actions">
            <PreferenceControls />
            <div className="live-pill">
              <i /> {t("common.systemLive")}
            </div>
            {hasPermission("iot.read") ? (
              <Link
                href="/iot/alerts"
                className="icon-button"
                aria-label={t("nav.notifications")}
                title={t("nav.notifications")}
              >
                <Icon name="bell" />
              </Link>
            ) : null}
          </div>
        </header>
        <main className="content">
          {userLoading || checkedPath !== pathname || !user ? (
            <div className="loading-state">{t("common.loading")}</div>
          ) : routeAllowed ? (
            children
          ) : (
            <section className="panel empty-state access-denied">
              <h2>{t("access.deniedTitle")}</h2>
              <p>{t("access.deniedDescription")}</p>
            </section>
          )}
        </main>
      </div>
    </div>
  );
}
