"use client";

import { createContext, useContext, useEffect, type ReactNode } from "react";
import { useRouter } from "next/navigation";

const IdentityContext = createContext("Sistem Manajemen Rantai Pasok UMKM");

export function AppIdentity({ name, children }: { name: string; children: ReactNode }) {
  const router = useRouter();
  useEffect(() => {
    const refresh = () => router.refresh();
    window.addEventListener("simpas-settings-updated", refresh);
    return () => window.removeEventListener("simpas-settings-updated", refresh);
  }, [router]);

  return <IdentityContext.Provider value={name}>{children}</IdentityContext.Provider>;
}

export function AppName() {
  const name = useContext(IdentityContext);
  return <strong title={name}>{name}</strong>;
}
