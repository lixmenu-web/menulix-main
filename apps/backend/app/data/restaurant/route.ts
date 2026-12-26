import { withApi } from "@/lib/route";
import { cacheGet, cacheSet } from "@/lib/cache";
import { jsonError, jsonOk } from "@/lib/http";
import { getRestaurantBundle, serializeRestaurantPublic } from "@/lib/restaurant";
import { isReservedSlug } from "@menulix/shared";

export const runtime = "nodejs";

async function GETHandler(request: Request) {
  const slug = new URL(request.url).searchParams.get("slug")?.trim() || "";
  if (!slug || isReservedSlug(slug)) return jsonError("Not found", 404);

  const cacheKey = `restaurant:${slug}`;
  const cached = cacheGet<unknown>(cacheKey);
  if (cached) return jsonOk(cached, { cacheSeconds: 300 });

  const restaurant = await getRestaurantBundle(slug);
  if (!restaurant) return jsonError("Not found", 404);

  const payload = serializeRestaurantPublic(restaurant);
  cacheSet(cacheKey, payload, 300_000);
  return jsonOk(payload, { cacheSeconds: 300 });
}

export const GET = withApi(GETHandler);
