import { withApi } from "@/lib/route";
import { jsonError, jsonOk } from "@/lib/http";
import {
  getItemAdvancedOptions,
  itemHasAdvancedOptions,
  serializePublicItem,
} from "@/lib/menu";
import { findRestaurantBySlug } from "@/lib/restaurant";
import { prisma } from "@/lib/prisma";
import { isReservedSlug } from "@menulix/shared";

export const runtime = "nodejs";

async function GETHandler(request: Request, ctx: RouteContext<"/api/[slug]/public/menu-items">) {
  const { slug } = await ctx.params;
  if (isReservedSlug(slug)) return jsonError("Not found", 404);

  const restaurant = await findRestaurantBySlug(slug);
  if (!restaurant) return jsonError("Not found", 404);

  const url = new URL(request.url);
  const categoryId = url.searchParams.get("categoryId");
  const sectionId = url.searchParams.get("sectionId");
  if ((categoryId && sectionId) || (!categoryId && !sectionId)) {
    return jsonError("Provide exactly one of categoryId or sectionId", 400);
  }

  const items = await prisma.item.findMany({
    where: {
      restaurantId: restaurant.id,
      isActive: true,
      ...(categoryId
        ? { categoryId, category: { isActive: true, section: { isActive: true } } }
        : { category: { sectionId: sectionId as string, isActive: true, section: { isActive: true } } }),
    },
    orderBy: { sortOrder: "asc" },
  });

  const payload = await Promise.all(
    items.map(async (item) => {
      const hasAdvancedOptions = await itemHasAdvancedOptions(item.id, restaurant.id);
      const advancedOptions = hasAdvancedOptions
        ? await getItemAdvancedOptions(item.id, restaurant.id, true)
        : undefined;
      return {
        ...serializePublicItem(item),
        hasAdvancedOptions,
        ...(advancedOptions ? { advancedOptions } : {}),
      };
    }),
  );

  return jsonOk({ items: payload }, { cacheSeconds: 30 });
}

export const GET = withApi(GETHandler);
