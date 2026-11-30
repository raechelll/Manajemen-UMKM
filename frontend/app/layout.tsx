import type { Metadata } from "next";
import localFont from "next/font/local";
import { cache, type CSSProperties } from "react";
import "./globals.css";
import { I18nProvider } from "@/i18n/I18nProvider";
import { LocationPermission } from "@/components/LocationPermission";
import { AppIdentity } from "@/components/AppIdentity";
import { cookies } from "next/headers";

const manrope = localFont({
  src: "./fonts/manrope.ttf",
  weight: "200 800",
  display: "swap",
  variable: "--font-manrope",
});
const mono = localFont({
  src: "./fonts/jetbrains-mono.ttf",
  weight: "100 800",
  display: "swap",
  variable: "--font-mono",
});
const publicApi = process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:8000";
const fallbackName = "Sistem Manajemen Rantai Pasok UMKM";

function assetUrl(path?: string) {
  if (!path) return undefined;
  if (publicApi === "/api" && path.startsWith("/uploads/")) {
    return `${publicApi}${path}`;
  }
  try {
    const url = new URL(path, publicApi);
    return ["http:", "https:"].includes(url.protocol) ? url.href : undefined;
  } catch {
    return undefined;
  }
}

const getIdentity = cache(async () => {
  try {
    const response = await fetch(
      `${process.env.INTERNAL_API_URL ?? publicApi}/settings/public`,
      { cache: "no-store", signal: AbortSignal.timeout(3000) },
    );
    if (response.ok) {
      const settings: { site_name?: string; logo_url?: string; favicon_url?: string } = await response.json();
      return {
        name: settings.site_name?.trim() || fallbackName,
        logo: assetUrl(settings.logo_url),
        favicon: assetUrl(settings.favicon_url),
      };
    }
  } catch {
    // Keep the application available if the settings service is unreachable.
  }
  return { name: fallbackName };
});

export async function generateMetadata(): Promise<Metadata> {
  const { name, favicon, logo } = await getIdentity();
  return {
    title: name,
    description: "Sistem informasi rantai pasok, IoT, dan predictive analytics untuk UMKM.",
    icons: { icon: favicon ?? logo ?? "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg'/%3E" },
  };
}

export default async function RootLayout({ children }: { children: React.ReactNode }) {
  const [preferenceCookies, { name, logo }] = await Promise.all([cookies(), getIdentity()]);
  const initialLocale = preferenceCookies.get("simpas-locale")?.value === "en" ? "en" : "id";
  const initialTheme = preferenceCookies.get("simpas-theme")?.value === "dark" ? "dark" : "light";

  return (
    <html
      lang={initialLocale}
      data-theme={initialTheme}
      data-scroll-behavior="smooth"
      data-custom-logo={logo ? "true" : undefined}
      data-identity-ready={logo ? "true" : undefined}
      style={logo ? { "--app-logo-url": `url(${JSON.stringify(logo)})` } as CSSProperties : undefined}
      suppressHydrationWarning
    >
      <body className={`${manrope.variable} ${mono.variable}`}>
        <I18nProvider initialLocale={initialLocale} initialTheme={initialTheme}>
          <AppIdentity name={name}>
            <LocationPermission />
            {children}
          </AppIdentity>
        </I18nProvider>
      </body>
    </html>
  );
}
