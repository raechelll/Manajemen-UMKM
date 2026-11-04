import type { ReactNode } from "react";

export function FilterField({
  label,
  children,
  className = "",
}: {
  label: string;
  children: ReactNode;
  className?: string;
}) {
  return (
    <label className={`filter-field ${className}`.trim()}>
      <span>{label}</span>
      {children}
    </label>
  );
}
