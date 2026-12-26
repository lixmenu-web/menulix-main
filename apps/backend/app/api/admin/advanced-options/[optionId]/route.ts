import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateMenuCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { asBoolean, asInt, asNumber, asString } from "@/lib/validate";

export const runtime = "nodejs";

async function PATCHHandler(
  request: Request,
  ctx: RouteContext<"/api/admin/advanced-options/[optionId]">,
) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { optionId } = await ctx.params;
  const existing = await prisma.advancedOption.findFirst({
    where: { id: optionId, restaurantId: auth.restaurantId },
  });
  if (!existing) return jsonError("Not found", 404);

  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);
  const data: Record<string, unknown> = {};
  for (const field of ["nameKu", "nameEn", "nameAr"] as const) {
    if (!(field in body)) continue;
    const value = asString(body[field])?.trim();
    if (!value) return jsonError(`${field} is required`, 400);
    data[field] = value;
  }
  if ("priceAdjustment" in body) {
    data.priceAdjustment = body.priceAdjustment == null ? null : asNumber(body.priceAdjustment);
    if (body.priceAdjustment != null && data.priceAdjustment == null) {
      return jsonError("priceAdjustment must be a number", 400);
    }
  }
  if ("sortOrder" in body) {
    const sortOrder = asInt(body.sortOrder);
    if (sortOrder == null) return jsonError("sortOrder must be a number", 400);
    data.sortOrder = sortOrder;
  }
  if ("isActive" in body) data.isActive = asBoolean(body.isActive, existing.isActive);

  const option = await prisma.advancedOption.update({ where: { id: optionId }, data });
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ option });
}

async function DELETEHandler(
  _request: Request,
  ctx: RouteContext<"/api/admin/advanced-options/[optionId]">,
) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { optionId } = await ctx.params;
  const existing = await prisma.advancedOption.findFirst({
    where: { id: optionId, restaurantId: auth.restaurantId },
  });
  if (!existing) return jsonError("Not found", 404);
  await prisma.advancedOption.delete({ where: { id: optionId } });
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ ok: true });
}

export const PATCH = withApi(PATCHHandler);
export const DELETE = withApi(DELETEHandler);
