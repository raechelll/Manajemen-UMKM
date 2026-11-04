export const API_URL = process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:8000";

const stableErrors: Record<string, { id: string; en: string }> = {
  STOCK_INSUFFICIENT: {
    id: "Stok tidak mencukupi untuk menyelesaikan transaksi.",
    en: "There is not enough stock to complete the transaction.",
  },
  OVER_RECEIVE: {
    id: "Jumlah penerimaan melebihi sisa pesanan.",
    en: "The received quantity exceeds the remaining order.",
  },
  PREDICTION_DATA_INSUFFICIENT: {
    id: "Data historis belum mencukupi untuk membuat prediksi.",
    en: "There is not enough historical data to generate a forecast.",
  },
  RESOURCE_IN_USE: {
    id: "Data tidak dapat dihapus permanen karena masih digunakan oleh riwayat lain.",
    en: "This record cannot be permanently deleted because it is used by historical data.",
  },
  RESTORE_UNIQUE_CONFLICT: {
    id: "Data tidak dapat dipulihkan karena nilai uniknya sudah digunakan.",
    en: "This record cannot be restored because its unique value is already in use.",
  },
};

function errorMessage(detail: unknown): string {
  if (typeof detail === "string") return detail;
  if (detail && typeof detail === "object") {
    const value = detail as { code?: string; message?: string };
    const locale = typeof window !== "undefined" && window.localStorage.getItem("simpas-locale") === "en" ? "en" : "id";
    if (value.code && stableErrors[value.code]) return stableErrors[value.code][locale];
    if (value.message) return value.message;
  }
  return "Permintaan gagal";
}

export async function api<T>(path: string, options: RequestInit = {}): Promise<T> {
  let locationHeaders: Record<string, string> = {};
  if (typeof window !== "undefined") {
    try {
      const saved = window.sessionStorage.getItem("simpas-browser-location");
      if (saved) {
        const location = JSON.parse(saved) as { latitude?: number; longitude?: number };
        if (Number.isFinite(location.latitude) && Number.isFinite(location.longitude)) locationHeaders = {
          "X-Location-Latitude": String(location.latitude),
          "X-Location-Longitude": String(location.longitude),
        };
      }
    } catch { /* Abaikan data lokasi browser yang tidak valid. */ }
  }
  const headers = new Headers(options.headers);
  if (!(options.body instanceof FormData)) headers.set("Content-Type", "application/json");
  if (typeof options.body === "string") {
    try {
      const parsed = JSON.parse(options.body) as Record<string, unknown>;
      const safe = Object.fromEntries(Object.entries(parsed).map(([key, value]) => [key, key.toLowerCase().includes("password") ? "[DIRAHASIAKAN]" : value]));
      headers.set("X-Activity-Input", encodeURIComponent(JSON.stringify(safe)).slice(0, 1400));
    } catch { /* Body non-JSON tidak dimasukkan ke audit. */ }
  }
  Object.entries(locationHeaders).forEach(([key, value]) => headers.set(key, value));
  const response = await fetch(`${API_URL}${path}`, { ...options, credentials: "include", headers });
  if (!response.ok) {
    const body = await response.json().catch(() => ({ detail: "Terjadi kesalahan pada server" }));
    throw new Error(errorMessage(body.detail));
  }
  return response.json();
}
