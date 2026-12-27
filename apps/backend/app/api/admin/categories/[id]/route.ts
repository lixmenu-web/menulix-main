import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateMenuCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { deleteR2Key, replaceR2Key } from "@/lib/r2";
import { assignVerifiedImageFields } from "@/lib/r2-refs";
import { collectWarnings, resolveArabicField } from "@/lib/translate";
import { asBoolean, asInt, asString } from "@/lib/validate";

export const runtime = "nodejs";

async function PATCHHandler(request: Request, ctx: RouteContext<"/api/admin/categories/[id]">) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { id } = await ctx.params;
  const existing = await prisma.category.findFirst({ where: { id, restaurantId: auth.restaurantId } });
  if (!existing) return jsonError("Not found", 404);

  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);

  const data: Record<string, unknown> = {};
  if ("sectionId" in body) {
    const sectionId = asString(body.sectionId);
    if (!sectionId) return jsonError("sectionId is required", 400);
    const section = await prisma.section.findFirst({
      where: { id: sectionId, restaurantId: auth.restaurantId },
    });
    if (!section) return jsonError("Section not found", 404);
    data.sectionId = sectionId;
  }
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
  const assigned = await assignVerifiedImageFields(auth.restaurantId, body, data, existing);
  if ("error" in assigned) return assigned.error;
  const previousImageR2Key = (data.__previousImageR2Key as string | null | undefined) ?? existing.imageR2Key;
  delete data.__previousImageR2Key;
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

  const category = await prisma.category.update({ where: { id }, data });
  await replaceR2Key(previousImageR2Key, category.imageR2Key);
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ category, translationWarning: collectWarnings(warning) });
}

async function DELETEHandler(_request: Request, ctx: RouteContext<"/api/admin/categories/[id]">) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { id } = await ctx.params;
  const existing = await prisma.category.findFirst({ where: { id, restaurantId: auth.restaurantId } });
  if (!existing) return jsonError("Not found", 404);
  await prisma.category.delete({ where: { id } });
  await deleteR2Key(existing.imageR2Key);
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ ok: true });
}

export const PATCH = withApi(PATCHHandler);
export const DELETE = withApi(DELETEHandler);
