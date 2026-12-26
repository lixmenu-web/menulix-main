import { withApi } from "@/lib/route";
import { jsonError, jsonOk } from "@/lib/http";
import { getRestaurantBundle, serializeRestaurantPublic } from "@/lib/restaurant";
import { isReservedSlug } from "@menulix/shared";

export const runtime = "nodejs";

async function GETHandler(_request: Request, ctx: RouteContext<"/api/restaurant/[slug]">) {
  const { slug } = await ctx.params;
  if (isReservedSlug(slug)) return jsonError("Not found", 404);
  const restaurant = await getRestaurantBundle(slug);
  if (!restaurant) return jsonError("Not found", 404);
  return jsonOk(serializeRestaurantPublic(restaurant), { cacheSeconds: 300 });
}

export const GET = withApi(GETHandler);
