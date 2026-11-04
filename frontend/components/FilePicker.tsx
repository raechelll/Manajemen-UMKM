"use client";

import { ChangeEvent, useId, useState } from "react";
import { Icon } from "./Icons";

export function FilePicker({
  accept,
  onChange,
  buttonLabel = "Pilih file",
  emptyLabel = "Belum ada file",
}: {
  accept?: string;
  onChange: (file?: File) => void;
  buttonLabel?: string;
  emptyLabel?: string;
}) {
  const id = useId();
  const [name, setName] = useState("");
  function pick(event: ChangeEvent<HTMLInputElement>) {
    const file = event.target.files?.[0];
    setName(file?.name ?? "");
    onChange(file);
  }
  return (
    <div className="file-picker">
      <input id={id} type="file" accept={accept} onChange={pick} />
      <label htmlFor={id} className="button button-ghost button-sm">
        <Icon name="upload" /> {buttonLabel}
      </label>
      <span title={name || emptyLabel}>{name || emptyLabel}</span>
    </div>
  );
}
