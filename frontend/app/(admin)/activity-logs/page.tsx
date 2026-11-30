"use client";

import { useListFilters } from "@/lib/useListFilters";
import { FilterTools } from "@/components/FilterTools";
import { useEffect, useMemo, useState } from "react";
import { Icon } from "@/components/Icons";
import { FilterField } from "@/components/FilterField";
import { Pagination } from "@/components/Pagination";
import { useI18n } from "@/i18n/I18nProvider";
import { api } from "@/lib/api";
import type { Activity } from "@/lib/types";

type LocationState = "requesting" | "granted" | "denied" | "unavailable";

export default function ActivityLogs() {
  const { t, formatDate } = useI18n();
  const [logs, setLogs] = useState<Activity[]>([]);
  const filters = useListFilters({ query: "", action: "", actor: "", date: "", page: 1, pageSize: 10 });
  const [query, setQuery] = filters.field("query");
  const [action, setAction] = filters.field("action");
  const [actor, setActor] = filters.field("actor");
  const [date, setDate] = filters.field("date");
  const [loading, setLoading] = useState(true);
  const [page, setPage] = filters.field("page");
  const [pageSize, setPageSize] = filters.field("pageSize");
  const [locationState, setLocationState] =
    useState<LocationState>("requesting");

  async function load() {
    try {
      setLogs(await api<Activity[]>("/activity-logs?limit=250"));
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    let active = true;
    async function readLocationState() {
      if (window.sessionStorage.getItem("simpas-browser-location")) {
        setLocationState("granted");
        return;
      }
      if (!("permissions" in navigator)) {
        setLocationState("unavailable");
        return;
      }
      const result = await navigator.permissions
        .query({ name: "geolocation" })
        .catch(() => null);
      if (!active) return;
      setLocationState(
        result?.state === "granted"
          ? "granted"
          : result?.state === "denied"
            ? "denied"
            : "unavailable",
      );
    }
    void load();
    void readLocationState();
    return () => {
      active = false;
    };
  }, []);

  const actions = useMemo(
    () => [...new Set(logs.map((log) => log.aksi))].sort(),
    [logs],
  );
  const actors = useMemo(
    () => [...new Set(logs.map((log) => log.actor))].sort(),
    [logs],
  );
  const filtered = useMemo(
    () =>
      logs.filter((log) => {
        const matchesQuery =
          `${log.actor} ${log.aksi} ${log.entitas} ${log.detail} ${log.alamat_ip ?? ""}`
            .toLowerCase()
            .includes(query.toLowerCase());
        const matchesAction = !action || log.aksi === action;
        const matchesActor = !actor || log.actor === actor;
        const matchesDate =
          !date ||
          new Date(log.dibuat_pada).toLocaleDateString("en-CA") === date;
        return matchesQuery && matchesAction && matchesActor && matchesDate;
      }),
    [logs, query, action, actor, date],
  );
  const pages = Math.max(1, Math.ceil(filtered.length / pageSize));
  const visible = filtered.slice((page - 1) * pageSize, page * pageSize);

  const locationCopy =
    locationState === "granted"
      ? t("logs.locationGranted")
      : locationState === "requesting"
        ? t("logs.locationRequesting")
        : locationState === "denied"
          ? t("logs.locationDenied")
          : t("logs.locationUnavailable");

  return (
    <>
      <div className="page-head">
        <div>
          <h2>{t("logs.title")}</h2>
          <p>{t("logs.description")}</p>
        </div>
        <span
          className={`badge ${locationState === "granted" ? "" : "inactive"}`}
        >
          <Icon name="map" /> {locationCopy}
        </span>
      </div>
      <section className="panel">
        <div className="activity-filters">
          <FilterField label={t("common.search")} className="filter-search">
            <div className="search-box">
              <Icon name="search" />
              <input
                className="input"
                placeholder={t("logs.search")}
                value={query}
                onChange={(event) => setQuery(event.target.value)}
              />
            </div>
          </FilterField>
          <FilterField label={t("movements.user")}>
            <select
              className="input"
              value={actor}
              onChange={(event) => setActor(event.target.value)}
            >
              <option value="">{t("movements.allUsers")}</option>
              {actors.map((value) => (
                <option key={value}>{value}</option>
              ))}
            </select>
          </FilterField>
          <FilterField label={t("common.actions")}>
            <select
              className="input"
              value={action}
              onChange={(event) => setAction(event.target.value)}
            >
              <option value="">{t("logs.allActions")}</option>
              {actions.map((value) => (
                <option key={value}>{value.replaceAll("_", " ")}</option>
              ))}
            </select>
          </FilterField>
          <FilterField label={t("logs.dateFilter")}>
            <input
              className="input"
              type="date"
              value={date}
              onChange={(event) => setDate(event.target.value)}
            />
          </FilterField>
          <span className="badge blue">
            {t("logs.count", { count: filtered.length })}
          </span>
        </div>
        <FilterTools filters={filters} />
        <div className="table-wrap">
          {loading ? (
            <div className="loading-state">{t("logs.loading")}</div>
          ) : (
            <table className="data-table">
              <thead>
                <tr>
                  <th>{t("movements.time")}</th>
                  <th>{t("movements.user")}</th>
                  <th>{t("common.actions")}</th>
                  <th>{t("common.detail")}</th>
                  <th>{t("logs.ip")}</th>
                  <th>{t("logs.location")}</th>
                </tr>
              </thead>
              <tbody>
                {visible.map((log) => {
                  const hasLocation =
                    log.latitude != null && log.longitude != null;
                  const mapsUrl = hasLocation
                    ? `https://www.google.com/maps?q=${log.latitude},${log.longitude}`
                    : "";
                  return (
                    <tr key={log.id_log}>
                      <td className="mono">
                        {formatDate(log.dibuat_pada, {
                          dateStyle: "medium",
                          timeStyle: "short",
                        })}
                      </td>
                      <td>
                        <div className="log-user">
                          <strong>{log.actor}</strong>
                          <small>{log.role.replaceAll("_", " ")}</small>
                        </div>
                      </td>
                      <td>
                        <span
                          className={`badge ${log.aksi.includes("PASSWORD") ? "amber" : "blue"}`}
                        >
                          {log.aksi.replaceAll("_", " ")}
                        </span>
                      </td>
                      <td>{log.detail}</td>
                      <td className="mono">{log.alamat_ip ?? "—"}</td>
                      <td>
                        {hasLocation ? (
                          <div className="coordinate-cell">
                            <span className="mono">
                              {Number(log.latitude).toFixed(6)},{" "}
                              {Number(log.longitude).toFixed(6)}
                            </span>
                            <a
                              className="icon-button map-link"
                              href={mapsUrl}
                              target="_blank"
                              rel="noreferrer"
                              title={t("logs.openMaps")}
                              aria-label={t("logs.openMaps")}
                            >
                              <Icon name="external" />
                            </a>
                          </div>
                        ) : (
                          <span
                            className="map-unavailable"
                            title={t("logs.noLocation")}
                          >
                            —
                          </span>
                        )}
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          )}
        </div>
        <Pagination
          total={filtered.length}
          page={page}
          pages={pages}
          pageSize={pageSize}
          onPage={setPage}
          onPageSize={setPageSize}
        />
      </section>
    </>
  );
}
