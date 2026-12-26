export const RESERVED_SLUGS = new Set([
  "super-admin",
  "admin",
  "api",
  "auth",
  "login",
  "favicon.ico",
  "robots.txt",
  "sitemap.xml",
  "assets",
  "data",
  "_next",
]);

const SLUG_RE = /^[a-z0-9-]+$/;

export function validateSlug(slug: unknown): string | null {
  if (typeof slug !== "string") return "Slug is required";
  const value = slug.trim();
  if (value.length < 2 || value.length > 50) return "Slug must be 2–50 characters";
  if (!SLUG_RE.test(value)) return "Slug may only contain lowercase letters, numbers, and hyphens";
  if (value.startsWith("-") || value.endsWith("-")) return "Slug cannot start or end with a hyphen";
  if (value.includes("--")) return "Slug cannot contain consecutive hyphens";
  if (RESERVED_SLUGS.has(value)) return "Slug is reserved";
  return null;
}

export function isReservedSlug(slug: string) {
  return RESERVED_SLUGS.has(slug);
}

export function normalizeMenuTemplate(value: string | null | undefined) {
  return value === "luxury-editorial" ? "luxury-editorial" : "classic";
}

export const MENU_LANGS = ["ku", "en", "ar"] as const;
export type MenuLang = (typeof MENU_LANGS)[number];

export function normalizeMenuLang(value: string | null | undefined): MenuLang {
  if (value === "ku" || value === "en" || value === "ar") return value;
  return "en";
}
