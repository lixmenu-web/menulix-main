import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateMenuCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { deleteR2Key, replaceR2Key } from "@/lib/r2";
import { assignVerifiedImageFields } from "@/lib/r2-refs";
import { collectWarnings, resolveArabicField } from "@/lib/translate";
import { asBoolean, asInt, asNumber, asOptionalString, asString } from "@/lib/validate";

export const runtime = "nodejs";

async function PATCHHandler(request: Request, ctx: RouteContext<"/api/admin/items/[id]">) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { id } = await ctx.params;
  const existing = await prisma.item.findFirst({ where: { id, restaurantId: auth.restaurantId } });
  if (!existing) return jsonError("Not found", 404);

  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);

  const data: Record<string, unknown> = {};
  if ("categoryId" in body) {
    const categoryId = asString(body.categoryId);
    if (!categoryId) return jsonError("categoryId is required", 400);
    const category = await prisma.category.findFirst({
      where: { id: categoryId, restaurantId: auth.restaurantId },
    });
    if (!category) return jsonError("Category not found", 404);
    data.categoryId = categoryId;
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
  if ("descriptionKu" in body) data.descriptionKu = asOptionalString(body.descriptionKu) ?? null;
  if ("descriptionEn" in body) data.descriptionEn = asOptionalString(body.descriptionEn) ?? null;
  if ("price" in body) {
    const price = asNumber(body.price);
    if (price == null || price < 0) return jsonError("price must be >= 0", 400);
    data.price = price;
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

  const warnings: Array<string | undefined> = [];
  if ("nameAr" in body || "nameEn" in body) {
    const nameEn = (data.nameEn as string | undefined) ?? existing.nameEn;
    const incomingAr = "nameAr" in body ? asString(body.nameAr) : existing.nameArManual ? existing.nameAr : "";
    const arabic = await resolveArabicField(nameEn, incomingAr);
    data.nameAr = arabic.text;
    data.nameArManual = arabic.manual;
    warnings.push(arabic.warning);
  }
  if ("descriptionAr" in body || "descriptionEn" in body) {
    const descriptionEn =
      "descriptionEn" in data ? ((data.descriptionEn as string | null) ?? "") : existing.descriptionEn;
    const incomingAr =
      "descriptionAr" in body
        ? asString(body.descriptionAr)
        : existing.descriptionArManual
          ? existing.descriptionAr
          : "";
    const arabic = await resolveArabicField(descriptionEn, incomingAr);
    data.descriptionAr = arabic.text || null;
    data.descriptionArManual = arabic.manual;
    warnings.push(arabic.warning);
  }

  const item = await prisma.item.update({ where: { id }, data });
  await replaceR2Key(previousImageR2Key, item.imageR2Key);
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ item, translationWarning: collectWarnings(...warnings) });
}

async function DELETEHandler(_request: Request, ctx: RouteContext<"/api/admin/items/[id]">) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { id } = await ctx.params;
  const existing = await prisma.item.findFirst({ where: { id, restaurantId: auth.restaurantId } });
  if (!existing) return jsonError("Not found", 404);
  await prisma.item.delete({ where: { id } });
  await deleteR2Key(existing.imageR2Key);
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ ok: true });
}

export const PATCH = withApi(PATCHHandler);
export const DELETE = withApi(DELETEHandler);
