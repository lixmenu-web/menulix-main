import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateRestaurantCaches } from "@/lib/cache";
import { serializeUiSettings } from "@/lib/defaults";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { ensureRestaurantLook } from "@/lib/restaurant";
import { asInt } from "@/lib/validate";

export const runtime = "nodejs";

const SIZE_FIELDS = [
  "sectionTitleSize",
  "categoryTitleSize",
  "itemNameSize",
  "itemDescriptionSize",
  "itemPriceSize",
  "headerLogoSize",
  "bottomNavSectionSize",
  "bottomNavCategorySize",
] as const;

async function GETHandler() {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const look = await ensureRestaurantLook(auth.restaurantId);
  return jsonOk({ uiSettings: serializeUiSettings(look.uiSettings) });
}

async function PUTHandler(request: Request) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);

  await ensureRestaurantLook(auth.restaurantId);
  const data: Record<string, number | string> = {};
  for (const field of SIZE_FIELDS) {
    if (!(field in body)) continue;
    const value = asInt(body[field]);
    if (value == null || value < 1 || value > 200) {
      return jsonError(`${field} must be an integer between 1 and 200`, 400);
    }
    data[field] = value;
  }
  if ("currency" in body) {
    if (body.currency !== "IQD" && body.currency !== "USD") {
      return jsonError("currency must be IQD or USD", 400);
    }
    data.currency = body.currency;
  }

  const uiSettings = await prisma.uiSettings.update({
    where: { restaurantId: auth.restaurantId },
    data,
  });
  invalidateRestaurantCaches(auth.restaurantSlug);
  return jsonOk({ uiSettings: serializeUiSettings(uiSettings) });
}

export const GET = withApi(GETHandler);
export const PUT = withApi(PUTHandler);
