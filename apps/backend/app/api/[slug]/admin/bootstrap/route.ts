import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { serializeTheme, serializeUiSettings } from "@/lib/defaults";
import { jsonError, jsonOk } from "@/lib/http";
import { getAdminMenuTree } from "@/lib/menu";
import { prisma } from "@/lib/prisma";
import { ensureRestaurantLook, serializeRestaurantBranding } from "@/lib/restaurant";

export const runtime = "nodejs";

async function GETHandler(_request: Request, ctx: RouteContext<"/api/[slug]/admin/bootstrap">) {
  const { slug } = await ctx.params;
  const auth = await requireAdminSession(slug);
  if ("error" in auth) return auth.error;

  const restaurant = await prisma.restaurant.findUnique({ where: { id: auth.restaurantId } });
  if (!restaurant) return jsonError("SESSION_EXPIRED", 401);

  const look = await ensureRestaurantLook(restaurant.id);
  const menuStructure = await getAdminMenuTree(restaurant.id);

  return jsonOk({
    restaurant: serializeRestaurantBranding(restaurant),
    uiSettings: serializeUiSettings(look.uiSettings),
    settings: serializeRestaurantBranding(restaurant),
    theme: serializeTheme(look.theme),
    menuStructure,
  });
}

export const GET = withApi(GETHandler);
