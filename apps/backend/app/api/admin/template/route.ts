import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateRestaurantCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { normalizeMenuTemplate } from "@menulix/shared";

export const runtime = "nodejs";

async function GETHandler() {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const restaurant = await prisma.restaurant.findUnique({
    where: { id: auth.restaurantId },
    select: { menuTemplateId: true },
  });
  if (!restaurant) return jsonError("SESSION_EXPIRED", 401);
  return jsonOk({ menuTemplateId: normalizeMenuTemplate(restaurant.menuTemplateId) });
}

async function PUTHandler(request: Request) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const body = await readJson<{ menuTemplateId?: string }>(request);
  if (!body) return jsonError("Invalid JSON body", 400);
  if (body.menuTemplateId !== "classic" && body.menuTemplateId !== "luxury-editorial") {
    return jsonError("menuTemplateId must be classic or luxury-editorial", 400);
  }

  const restaurant = await prisma.restaurant.update({
    where: { id: auth.restaurantId },
    data: { menuTemplateId: body.menuTemplateId },
  });
  invalidateRestaurantCaches(auth.restaurantSlug);
  return jsonOk({ menuTemplateId: restaurant.menuTemplateId });
}

export const GET = withApi(GETHandler);
export const PUT = withApi(PUTHandler);
