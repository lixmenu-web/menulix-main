import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateRestaurantCaches } from "@/lib/cache";
import { serializeTheme } from "@/lib/defaults";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { replaceR2Key } from "@/lib/r2";
import { verifyRestaurantR2Ref } from "@/lib/r2-refs";
import { ensureRestaurantLook } from "@/lib/restaurant";
import { asOptionalString, asString } from "@/lib/validate";

export const runtime = "nodejs";

const THEME_FIELDS = [
  "appBg",
  "menuBackgroundR2Key",
  "menuBackgroundR2Url",
  "itemNameTextColor",
  "itemPriceTextColor",
  "itemDescriptionTextColor",
  "bottomNavSectionNameColor",
  "categoryNameColor",
  "headerFooterBgColor",
  "glassTintColor",
] as const;

async function updateTheme(restaurantId: string, slug: string, body: Record<string, unknown>) {
  const look = await ensureRestaurantLook(restaurantId);
  const data: Record<string, string | null> = {};
  for (const field of THEME_FIELDS) {
    if (!(field in body)) continue;
    if (field === "menuBackgroundR2Key" || field === "menuBackgroundR2Url") continue;
    if (field === "appBg") {
      const value = asString(body[field]);
      if (!value) return jsonError("appBg must be a string", 400);
      data[field] = value;
    } else {
      data[field] = asOptionalString(body[field]) ?? null;
    }
  }
  if ("menuBackgroundR2Key" in body || "menuBackgroundR2Url" in body) {
    const verified = await verifyRestaurantR2Ref({
      restaurantId,
      key: asOptionalString(body.menuBackgroundR2Key) ?? null,
      url: asOptionalString(body.menuBackgroundR2Url) ?? null,
      scopeHint: "menuBg",
    });
    if ("error" in verified) return verified.error;
    data.menuBackgroundR2Key = verified.key;
    data.menuBackgroundR2Url = verified.url;
  }
  try {
    const theme = await prisma.theme.update({
      where: { restaurantId },
      data,
    });
    await replaceR2Key(look.theme.menuBackgroundR2Key, theme.menuBackgroundR2Key);
    invalidateRestaurantCaches(slug);
    return jsonOk({ theme: serializeTheme(theme) });
  } catch {
    return jsonError("Unable to save theme", 500);
  }
}

async function GETHandler(_request: Request, ctx: RouteContext<"/api/[slug]/admin/theme">) {
  const { slug } = await ctx.params;
  const auth = await requireAdminSession(slug);
  if ("error" in auth) return auth.error;
  const look = await ensureRestaurantLook(auth.restaurantId);
  return jsonOk({ theme: serializeTheme(look.theme) });
}

async function PUTHandler(request: Request, ctx: RouteContext<"/api/[slug]/admin/theme">) {
  const { slug } = await ctx.params;
  const auth = await requireAdminSession(slug);
  if ("error" in auth) return auth.error;
  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);
  return updateTheme(auth.restaurantId, auth.restaurantSlug, body);
}

export const GET = withApi(GETHandler);
export const PUT = withApi(PUTHandler);
