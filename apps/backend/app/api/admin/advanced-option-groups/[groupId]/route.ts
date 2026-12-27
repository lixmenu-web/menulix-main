import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateMenuCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { asBoolean, asInt, asString } from "@/lib/validate";

export const runtime = "nodejs";

async function PATCHHandler(
  request: Request,
  ctx: RouteContext<"/api/admin/advanced-option-groups/[groupId]">,
) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { groupId } = await ctx.params;
  const existing = await prisma.advancedOptionGroup.findFirst({
    where: { id: groupId, restaurantId: auth.restaurantId },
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
  if ("selectionMode" in body) {
    if (body.selectionMode !== "single" && body.selectionMode !== "multiple") {
      return jsonError("selectionMode must be single or multiple", 400);
    }
    data.selectionMode = body.selectionMode;
  }
  if ("sortOrder" in body) {
    const sortOrder = asInt(body.sortOrder);
    if (sortOrder == null) return jsonError("sortOrder must be a number", 400);
    data.sortOrder = sortOrder;
  }
  if ("isActive" in body) data.isActive = asBoolean(body.isActive, existing.isActive);

  const group = await prisma.advancedOptionGroup.update({ where: { id: groupId }, data });
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ group });
}

async function DELETEHandler(
  _request: Request,
  ctx: RouteContext<"/api/admin/advanced-option-groups/[groupId]">,
) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { groupId } = await ctx.params;
  const existing = await prisma.advancedOptionGroup.findFirst({
    where: { id: groupId, restaurantId: auth.restaurantId },
  });
  if (!existing) return jsonError("Not found", 404);
  await prisma.advancedOptionGroup.delete({ where: { id: groupId } });
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ ok: true });
}

export const PATCH = withApi(PATCHHandler);
export const DELETE = withApi(DELETEHandler);
