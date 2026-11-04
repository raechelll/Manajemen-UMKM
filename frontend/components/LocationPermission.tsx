"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

const ASKED_KEY = "simpas-location-permission-asked";
const LOCATION_KEY = "simpas-browser-location";

export function LocationPermission() {
  const pathname = usePathname();

  useEffect(() => {
    if (pathname !== "/" && pathname !== "/login") return;
    if (!("geolocation" in navigator)) return;

    const saveLocation = (position: GeolocationPosition) => {
      window.sessionStorage.setItem(
        LOCATION_KEY,
        JSON.stringify({
          latitude: position.coords.latitude,
          longitude: position.coords.longitude,
        }),
      );
    };
    const request = () =>
      navigator.geolocation.getCurrentPosition(saveLocation, () => undefined, {
        enableHighAccuracy: true,
        timeout: 10000,
        maximumAge: 300000,
      });

    const asked = window.localStorage.getItem(ASKED_KEY) === "true";
    if (!asked) {
      window.localStorage.setItem(ASKED_KEY, "true");
      request();
      return;
    }

    if ("permissions" in navigator) {
      void navigator.permissions
        .query({ name: "geolocation" })
        .then((result) => {
          if (
            result.state === "granted" &&
            !window.sessionStorage.getItem(LOCATION_KEY)
          )
            request();
        })
        .catch(() => undefined);
    }
  }, [pathname]);

  return null;
}
