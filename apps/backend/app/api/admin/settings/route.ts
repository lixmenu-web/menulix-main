import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateRestaurantCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { replaceR2Key } from "@/lib/r2";
import { verifyOwnedMediaId, verifyRestaurantR2Ref } from "@/lib/r2-refs";
import { serializeRestaurantBranding } from "@/lib/restaurant";
import { asNumber, asOptionalString, asString } from "@/lib/validate";

export const runtime = "nodejs";

async function GETHandler() {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const restaurant = await prisma.restaurant.findUnique({ where: { id: auth.restaurantId } });
  if (!restaurant) return jsonError("SESSION_EXPIRED", 401);
  return jsonOk({ settings: serializeRestaurantBranding(restaurant) });
}

async function PUTHandler(request: Request) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);

  const current = await prisma.restaurant.findUnique({ where: { id: auth.restaurantId } });
  if (!current) return jsonError("SESSION_EXPIRED", 401);

  const data: Record<string, unknown> = {};
  const stringFields = ["nameKu", "nameEn", "nameAr", "welcomeOverlayColor"] as const;

  for (const field of stringFields) {
    if (!(field in body)) continue;
    const value = asString(body[field]);
    if (!value?.trim()) return jsonError(`${field} must be a non-empty string`, 400);
    data[field] = value.trim();
  }

  const mediaPairs = [
    ["logoR2Key", "logoR2Url", "logo", false],
    ["footerLogoR2Key", "footerLogoR2Url", "footerLogo", false],
    ["welcomeBgR2Key", "welcomeBgR2Url", "welcomeBg", true],
  ] as const;

  for (const [keyField, urlField, scope, allowVideo] of mediaPairs) {
    if (!(keyField in body) && !(urlField in body)) continue;
    const verified = await verifyRestaurantR2Ref({
      restaurantId: auth.restaurantId,
      key: asOptionalString(body[keyField]) ?? null,
      url: asOptionalString(body[urlField]) ?? null,
      scopeHint: scope,
      allowVideo,
    });
    if ("error" in verified) return verified.error;
    data[keyField] = verified.key;
    data[urlField] = verified.url;
  }

  if ("welcomeBgMimeType" in body) data.welcomeBgMimeType = asOptionalString(body.welcomeBgMimeType) ?? null;

  const mediaIdFields = [
    ["logoMediaId", current.logoMediaId],
    ["footerLogoMediaId", current.footerLogoMediaId],
    ["welcomeBackgroundMediaId", current.welcomeBackgroundMediaId],
  ] as const;
  for (const [field] of mediaIdFields) {
    if (!(field in body)) continue;
    const media = await verifyOwnedMediaId(auth.restaurantId, asOptionalString(body[field]) ?? null);
    if ("error" in media) return media.error;
    data[field] = media.id;
  }

  const optionalText = [
    "welcomeTextEn",
    "googleMapsUrl",
    "phoneNumber",
    "instagramUrl",
    "snapchatUrl",
    "tiktokUrl",
  ] as const;
  for (const field of optionalText) {
    if (field in body) data[field] = asOptionalString(body[field]) ?? null;
  }

  if ("welcomeOverlayOpacity" in body) {
    const opacity = asNumber(body.welcomeOverlayOpacity);
    if (opacity == null || opacity < 0 || opacity > 1) {
      return jsonError("welcomeOverlayOpacity must be between 0 and 1", 400);
    }
    data.welcomeOverlayOpacity = opacity;
  }

  if ("serviceChargePercent" in body) {
    const percent = asNumber(body.serviceChargePercent);
    if (percent == null || percent < 0) return jsonError("serviceChargePercent must be >= 0", 400);
    data.serviceChargePercent = percent;
  }

  try {
    const restaurant = await prisma.restaurant.update({
      where: { id: auth.restaurantId },
      data,
    });
    await replaceR2Key(current.logoR2Key, restaurant.logoR2Key);
    await replaceR2Key(current.footerLogoR2Key, restaurant.footerLogoR2Key);
    await replaceR2Key(current.welcomeBgR2Key, restaurant.welcomeBgR2Key);
    invalidateRestaurantCaches(auth.restaurantSlug);
    return jsonOk({ settings: serializeRestaurantBranding(restaurant) });
  } catch {
    return jsonError("Unable to save restaurant settings", 500);
  }
}

export const GET = withApi(GETHandler);
export const PUT = withApi(PUTHandler);
