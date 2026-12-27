import { withApi } from "@/lib/route";
import { requireSuperAdmin } from "@/lib/auth";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { serializeRestaurantBranding } from "@/lib/restaurant";
import { validateSlug } from "@menulix/shared";
import { asString } from "@/lib/validate";

export const runtime = "nodejs";

async function GETHandler() {
  const auth = await requireSuperAdmin();
  if ("error" in auth) return auth.error;

  const restaurants = await prisma.restaurant.findMany({
    orderBy: { createdAt: "desc" },
    include: {
      _count: { select: { adminUsers: true, items: true, feedback: true } },
    },
  });

  return jsonOk({
    restaurants: restaurants.map((restaurant) => ({
      ...serializeRestaurantBranding(restaurant),
      createdAt: restaurant.createdAt,
      adminCount: restaurant._count.adminUsers,
      itemCount: restaurant._count.items,
      feedbackCount: restaurant._count.feedback,
    })),
  });
}

async function POSTHandler(request: Request) {
  const auth = await requireSuperAdmin();
  if ("error" in auth) return auth.error;

  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);

  const slugError = validateSlug(body.slug);
  if (slugError) return jsonError(slugError, 400);
  const slug = String(body.slug).trim();
  const nameEn = asString(body.nameEn)?.trim();
  if (!nameEn) return jsonError("nameEn is required", 400);

  const existing = await prisma.restaurant.findUnique({ where: { slug } });
  if (existing) return jsonError("Slug already exists", 409);

  const nameKu = asString(body.nameKu)?.trim() || nameEn;
  const nameAr = asString(body.nameAr)?.trim() || nameEn;

  const restaurant = await prisma.restaurant.create({
    data: {
      slug,
      nameEn,
      nameKu,
      nameAr,
      uiSettings: { create: {} },
      theme: { create: { appBg: "#FFFFFF" } },
    },
    include: { uiSettings: true, theme: true },
  });

  return jsonOk(
    {
      restaurant: serializeRestaurantBranding(restaurant),
      uiSettings: restaurant.uiSettings,
      theme: restaurant.theme,
    },
    { status: 201 },
  );
}

export const GET = withApi(GETHandler);
export const POST = withApi(POSTHandler);
