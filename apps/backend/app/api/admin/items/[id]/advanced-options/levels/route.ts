import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateMenuCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { nextSortOrder } from "@/lib/menu";
import { prisma } from "@/lib/prisma";
import { asBoolean, asInt, asString } from "@/lib/validate";

export const runtime = "nodejs";

async function POSTHandler(
  request: Request,
  ctx: RouteContext<"/api/admin/items/[id]/advanced-options/levels">,
) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { id } = await ctx.params;
  const item = await prisma.item.findFirst({ where: { id, restaurantId: auth.restaurantId } });
  if (!item) return jsonError("Not found", 404);

  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);
  const nameKu = asString(body.nameKu)?.trim();
  const nameEn = asString(body.nameEn)?.trim();
  const nameAr = asString(body.nameAr)?.trim();
  const value = asInt(body.value);
  if (!nameKu || !nameEn || !nameAr) return jsonError("nameKu, nameEn, and nameAr are required", 400);
  if (value == null || value < 1 || value > 5) return jsonError("value must be an integer from 1 to 5", 400);

  const level = await prisma.itemLevel.create({
    data: {
      itemId: item.id,
      restaurantId: auth.restaurantId,
      nameKu,
      nameEn,
      nameAr,
      value,
      sortOrder: asInt(body.sortOrder) ?? (await nextSortOrder("level", { itemId: item.id, restaurantId: auth.restaurantId })),
      isActive: asBoolean(body.isActive, true) ?? true,
    },
  });
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ level }, { status: 201 });
}

export const POST = withApi(POSTHandler);
