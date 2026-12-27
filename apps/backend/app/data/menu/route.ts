import { withApi } from "@/lib/route";
import { cacheGet, cacheSet } from "@/lib/cache";
import { jsonError, jsonOk } from "@/lib/http";
import { getPublicMenuTree } from "@/lib/menu";
import { findRestaurantBySlug } from "@/lib/restaurant";
import { isReservedSlug } from "@menulix/shared";

export const runtime = "nodejs";

async function GETHandler(request: Request) {
  const slug = new URL(request.url).searchParams.get("slug")?.trim() || "";
  if (!slug || isReservedSlug(slug)) return jsonError("Not found", 404);

  const cacheKey = `menu:${slug}:full`;
  const cached = cacheGet<unknown>(cacheKey);
  if (cached) return jsonOk(cached, { cacheSeconds: 30 });

  const restaurant = await findRestaurantBySlug(slug);
  if (!restaurant) return jsonError("Not found", 404);

  const sections = await getPublicMenuTree(restaurant.id, true);
  const payload = { sections };
  cacheSet(cacheKey, payload, 30_000);
  return jsonOk(payload, { cacheSeconds: 30 });
}

export const GET = withApi(GETHandler);
