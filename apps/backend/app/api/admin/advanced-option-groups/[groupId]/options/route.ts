import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateMenuCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { nextSortOrder } from "@/lib/menu";
import { prisma } from "@/lib/prisma";
import { asBoolean, asInt, asNumber, asString } from "@/lib/validate";

export const runtime = "nodejs";

async function POSTHandler(
  request: Request,
  ctx: RouteContext<"/api/admin/advanced-option-groups/[groupId]/options">,
) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { groupId } = await ctx.params;
  const group = await prisma.advancedOptionGroup.findFirst({
    where: { id: groupId, restaurantId: auth.restaurantId },
  });
  if (!group) return jsonError("Not found", 404);

  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);
  const nameKu = asString(body.nameKu)?.trim();
  const nameEn = asString(body.nameEn)?.trim();
  const nameAr = asString(body.nameAr)?.trim();
  if (!nameKu || !nameEn || !nameAr) return jsonError("nameKu, nameEn, and nameAr are required", 400);

  const option = await prisma.advancedOption.create({
    data: {
      groupId,
      restaurantId: auth.restaurantId,
      nameKu,
      nameEn,
      nameAr,
      priceAdjustment: asNumber(body.priceAdjustment) ?? null,
      sortOrder:
        asInt(body.sortOrder) ??
        (await nextSortOrder("option", { groupId, restaurantId: auth.restaurantId })),
      isActive: asBoolean(body.isActive, true) ?? true,
    },
  });
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ option }, { status: 201 });
}

export const POST = withApi(POSTHandler);
