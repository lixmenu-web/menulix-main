import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateMenuCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { collectWarnings, resolveArabicField } from "@/lib/translate";
import { asBoolean, asInt, asString } from "@/lib/validate";

export const runtime = "nodejs";

async function PATCHHandler(request: Request, ctx: RouteContext<"/api/admin/sections/[id]">) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { id } = await ctx.params;
  const existing = await prisma.section.findFirst({ where: { id, restaurantId: auth.restaurantId } });
  if (!existing) return jsonError("Not found", 404);

  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);

  const data: Record<string, unknown> = {};
  if ("nameKu" in body) {
    const nameKu = asString(body.nameKu)?.trim();
    if (!nameKu) return jsonError("nameKu is required", 400);
    data.nameKu = nameKu;
  }
  if ("nameEn" in body) {
    const nameEn = asString(body.nameEn)?.trim();
    if (!nameEn) return jsonError("nameEn is required", 400);
    data.nameEn = nameEn;
  }
  if ("sortOrder" in body) {
    const sortOrder = asInt(body.sortOrder);
    if (sortOrder == null) return jsonError("sortOrder must be a number", 400);
    data.sortOrder = sortOrder;
  }
  if ("isActive" in body) data.isActive = asBoolean(body.isActive, existing.isActive);

  let warning: string | undefined;
  if ("nameAr" in body || "nameEn" in body) {
    const nameEn = (data.nameEn as string | undefined) ?? existing.nameEn;
    const incomingAr = "nameAr" in body ? asString(body.nameAr) : existing.nameArManual ? existing.nameAr : "";
    const arabic = await resolveArabicField(nameEn, incomingAr);
    data.nameAr = arabic.text;
    data.nameArManual = arabic.manual;
    warning = arabic.warning;
  }

  const section = await prisma.section.update({ where: { id }, data });
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ section, translationWarning: collectWarnings(warning) });
}

async function DELETEHandler(_request: Request, ctx: RouteContext<"/api/admin/sections/[id]">) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { id } = await ctx.params;
  const existing = await prisma.section.findFirst({ where: { id, restaurantId: auth.restaurantId } });
  if (!existing) return jsonError("Not found", 404);
  await prisma.section.delete({ where: { id } });
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ ok: true });
}

export const PATCH = withApi(PATCHHandler);
export const DELETE = withApi(DELETEHandler);
