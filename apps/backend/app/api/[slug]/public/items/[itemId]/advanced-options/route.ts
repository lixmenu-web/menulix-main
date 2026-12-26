import { withApi } from "@/lib/route";
import { jsonError, jsonOk } from "@/lib/http";
import { getItemAdvancedOptions } from "@/lib/menu";
import { findRestaurantBySlug } from "@/lib/restaurant";
import { prisma } from "@/lib/prisma";
import { isReservedSlug } from "@menulix/shared";

export const runtime = "nodejs";

async function GETHandler(
  _request: Request,
  ctx: RouteContext<"/api/[slug]/public/items/[itemId]/advanced-options">,
) {
  const { slug, itemId } = await ctx.params;
  if (isReservedSlug(slug)) return jsonError("Not found", 404);

  const restaurant = await findRestaurantBySlug(slug);
  if (!restaurant) return jsonError("Not found", 404);

  const item = await prisma.item.findFirst({
    where: {
      id: itemId,
      restaurantId: restaurant.id,
      isActive: true,
      category: { isActive: true, section: { isActive: true } },
    },
  });
  if (!item) return jsonError("Not found", 404);

  const advanced = await getItemAdvancedOptions(item.id, restaurant.id, true);
  return jsonOk({ itemId: item.id, groups: advanced.groups, levels: advanced.levels }, { cacheSeconds: 30 });
}

export const GET = withApi(GETHandler);
