import { withApi } from "@/lib/route";
import { requireSuperAdmin } from "@/lib/auth";
import { invalidateRestaurantCaches } from "@/lib/cache";
import { jsonError, jsonOk } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { deleteR2Prefix } from "@/lib/r2";
import { isReservedSlug } from "@menulix/shared";

export const runtime = "nodejs";

async function DELETEHandler(
  _request: Request,
  ctx: RouteContext<"/api/super-admin/restaurants/[slug]">,
) {
  const auth = await requireSuperAdmin();
  if ("error" in auth) return auth.error;

  const { slug } = await ctx.params;
  if (isReservedSlug(slug)) return jsonError("Not found", 404);

  const restaurant = await prisma.restaurant.findUnique({ where: { slug } });
  if (!restaurant) return jsonError("Not found", 404);

  await prisma.restaurant.delete({ where: { id: restaurant.id } });
  try {
    await deleteR2Prefix(`restaurants/${restaurant.id}/`);
  } catch (error) {
    console.error("Failed to delete restaurant R2 objects", error);
  }
  invalidateRestaurantCaches(slug);
  return jsonOk({ ok: true });
}

export const DELETE = withApi(DELETEHandler);
