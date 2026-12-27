import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateMenuCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { asBoolean, asInt, asString } from "@/lib/validate";

export const runtime = "nodejs";

async function PATCHHandler(request: Request, ctx: RouteContext<"/api/admin/item-levels/[levelId]">) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { levelId } = await ctx.params;
  const existing = await prisma.itemLevel.findFirst({
    where: { id: levelId, restaurantId: auth.restaurantId },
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
  if ("value" in body) {
    const value = asInt(body.value);
    if (value == null || value < 1 || value > 5) return jsonError("value must be an integer from 1 to 5", 400);
    data.value = value;
  }
  if ("sortOrder" in body) {
    const sortOrder = asInt(body.sortOrder);
    if (sortOrder == null) return jsonError("sortOrder must be a number", 400);
    data.sortOrder = sortOrder;
  }
  if ("isActive" in body) data.isActive = asBoolean(body.isActive, existing.isActive);

  const level = await prisma.itemLevel.update({ where: { id: levelId }, data });
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ level });
}

async function DELETEHandler(_request: Request, ctx: RouteContext<"/api/admin/item-levels/[levelId]">) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { levelId } = await ctx.params;
  const existing = await prisma.itemLevel.findFirst({
    where: { id: levelId, restaurantId: auth.restaurantId },
  });
  if (!existing) return jsonError("Not found", 404);
  await prisma.itemLevel.delete({ where: { id: levelId } });
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ ok: true });
}

export const PATCH = withApi(PATCHHandler);
export const DELETE = withApi(DELETEHandler);
