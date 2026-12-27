import { withApi } from "@/lib/route";
import { Prisma } from "@prisma/client";
import { requireAdminSession } from "@/lib/auth";
import { invalidateRestaurantCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";

export const runtime = "nodejs";

async function GETHandler() {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const restaurant = await prisma.restaurant.findUnique({
    where: { id: auth.restaurantId },
    select: { brandColors: true },
  });
  if (!restaurant) return jsonError("SESSION_EXPIRED", 401);
  return jsonOk({ brandColors: restaurant.brandColors ?? null });
}

async function PUTHandler(request: Request) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const body = await readJson<{ brandColors?: unknown }>(request);
  if (!body) return jsonError("Invalid JSON body", 400);
  if (!("brandColors" in body)) return jsonError("brandColors is required", 400);

  const restaurant = await prisma.restaurant.update({
    where: { id: auth.restaurantId },
    data: {
      brandColors:
        body.brandColors === null
          ? Prisma.JsonNull
          : (body.brandColors as Prisma.InputJsonValue),
    },
  });
  invalidateRestaurantCaches(auth.restaurantSlug);
  return jsonOk({ brandColors: restaurant.brandColors ?? null });
}

export const GET = withApi(GETHandler);
export const PUT = withApi(PUTHandler);
