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
  ctx: RouteContext<"/api/admin/items/[id]/advanced-options/groups">,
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
  if (!nameKu || !nameEn || !nameAr) return jsonError("nameKu, nameEn, and nameAr are required", 400);

  const selectionMode = body.selectionMode === "multiple" ? "multiple" : "single";
  if (body.selectionMode && body.selectionMode !== "single" && body.selectionMode !== "multiple") {
    return jsonError("selectionMode must be single or multiple", 400);
  }

  const group = await prisma.advancedOptionGroup.create({
    data: {
      itemId: item.id,
      restaurantId: auth.restaurantId,
      nameKu,
      nameEn,
      nameAr,
      selectionMode,
      sortOrder: asInt(body.sortOrder) ?? (await nextSortOrder("group", { itemId: item.id, restaurantId: auth.restaurantId })),
      isActive: asBoolean(body.isActive, true) ?? true,
    },
  });
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ group }, { status: 201 });
}

export const POST = withApi(POSTHandler);
