export function asString(value: unknown) {
  return typeof value === "string" ? value : undefined;
}

export function asOptionalString(value: unknown) {
  if (value == null) return null;
  if (typeof value !== "string") return undefined;
  const trimmed = value.trim();
  return trimmed ? trimmed : null;
}

export function asBoolean(value: unknown, fallback?: boolean) {
  if (typeof value === "boolean") return value;
  return fallback;
}

export function asNumber(value: unknown) {
  if (typeof value === "number" && Number.isFinite(value)) return value;
  if (typeof value === "string" && value.trim() && Number.isFinite(Number(value))) {
    return Number(value);
  }
  return undefined;
}

export function asInt(value: unknown) {
  const num = asNumber(value);
  if (num == null) return undefined;
  return Math.trunc(num);
}

export function rating1to5(value: unknown) {
  const num = asInt(value);
  if (num == null || num < 1 || num > 5) return null;
  return num;
}
