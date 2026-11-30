"use client";

import { useEffect, useMemo, useRef, useState, type Dispatch, type SetStateAction } from "react";
import { usePathname } from "next/navigation";

type Values = Record<string, string | number>;

export function useListFilters<T extends Values>(defaults: T) {
  const pathname = usePathname();
  const schema = JSON.stringify(defaults);
  const initial = useMemo(() => JSON.parse(schema) as T, [schema]);
  const [state, setState] = useState<{ path: string; values: T }>({ path: "", values: initial });
  const ready = state.path === pathname;
  const values = ready ? state.values : initial;

  useEffect(() => {
    const restore = () => {
      const params = new URLSearchParams(window.location.search);
      const next = { ...initial };
      for (const key of Object.keys(next)) {
        const stored = params.get(key);
        if (stored === null) continue;
        if (typeof next[key] === "number") {
          const number = Number(stored);
          if (Number.isSafeInteger(number) && number > 0 && (key !== "pageSize" || [10, 25, 50, 100].includes(number))) {
            next[key as keyof T] = number as T[keyof T];
          }
        } else if (key !== "tab" || ["active", "deleted"].includes(stored)) {
          next[key as keyof T] = stored as T[keyof T];
        }
      }
      setState({ path: pathname, values: next });
    };
    restore();
    window.addEventListener("popstate", restore);
    return () => window.removeEventListener("popstate", restore);
  }, [pathname, initial]);

  useEffect(() => {
    if (!ready) return;
    const url = new URL(window.location.href);
    for (const key of Object.keys(initial)) {
      if (values[key] === initial[key]) url.searchParams.delete(key);
      else url.searchParams.set(key, String(values[key]));
    }
    const next = url.pathname + url.search + url.hash;
    if (next !== window.location.pathname + window.location.search + window.location.hash) {
      window.history.replaceState(window.history.state, "", next);
    }
  }, [ready, values, initial]);

  function field<K extends keyof T>(key: K): [T[K], Dispatch<SetStateAction<T[K]>>] {
    return [values[key], (value) => {
      setState((current) => {
        const previous = current.path === pathname ? current.values : initial;
        const result = typeof value === "function" ? value(previous[key]) : value;
        if (result === previous[key]) return current;
        const next = { ...previous };
        next[key] = result;
        if (key !== "page" && "page" in next) next["page" as keyof T] = 1 as T[keyof T];
        return { path: pathname, values: next };
      });
    }];
  }

  function reset() {
    const next = { ...initial };
    for (const key of ["tab", "pageSize"]) {
      if (key in next) next[key as keyof T] = values[key] as T[keyof T];
    }
    setState({ path: pathname, values: next });
  }
  function clear(key: string) {
    field(key as keyof T)[1]("" as T[keyof T]);
  }
  function setSort(value: string) {
    field("sort" as keyof T)[1](value as T[keyof T]);
  }
  return { values, ready, field, reset, clear, setSort };
}

export function useLatestRequest(key: string) {
  const controller = useRef<AbortController | null>(null);
  const latestKey = useRef(key);
  latestKey.current = key;
  useEffect(() => () => controller.current?.abort(), [key]);
  return {
    start() {
      controller.current?.abort();
      const next = new AbortController();
      controller.current = next;
      return { signal: next.signal, current: () => !next.signal.aborted && latestKey.current === key };
    },
  };
}
