import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateMenuCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { nextSortOrder } from "@/lib/menu";
import { prisma } from "@/lib/prisma";
import { assignVerifiedImageFields } from "@/lib/r2-refs";
import { collectWarnings, resolveArabicField } from "@/lib/translate";
import { asBoolean, asInt, asNumber, asOptionalString, asString } from "@/lib/validate";

export const runtime = "nodejs";

async function POSTHandler(request: Request) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);

  const categoryId = asString(body.categoryId);
  const nameKu = asString(body.nameKu)?.trim();
  const nameEn = asString(body.nameEn)?.trim();
  const price = asNumber(body.price);
  if (!categoryId) return jsonError("categoryId is required", 400);
  if (!nameKu || !nameEn) return jsonError("nameKu and nameEn are required", 400);
  if (price == null || price < 0) return jsonError("price must be >= 0", 400);

  const category = await prisma.category.findFirst({
    where: { id: categoryId, restaurantId: auth.restaurantId },
  });
  if (!category) return jsonError("Category not found", 404);

  const nameAr = await resolveArabicField(nameEn, asString(body.nameAr));
  const descriptionEn = asOptionalString(body.descriptionEn) ?? null;
  const descriptionAr = await resolveArabicField(descriptionEn, asString(body.descriptionAr));
  const sortOrder =
    asInt(body.sortOrder) ?? (await nextSortOrder("item", { restaurantId: auth.restaurantId, categoryId }));

  const imageData: Record<string, unknown> = {};
  const assigned = await assignVerifiedImageFields(auth.restaurantId, body, imageData);
  if ("error" in assigned) return assigned.error;

  const item = await prisma.item.create({
    data: {
      restaurantId: auth.restaurantId,
      categoryId,
      nameKu,
      nameEn,
      nameAr: nameAr.text,
      nameArManual: nameAr.manual,
      descriptionKu: asOptionalString(body.descriptionKu) ?? null,
      descriptionEn,
      descriptionAr: descriptionAr.text || null,
      descriptionArManual: descriptionAr.manual,
      price,
      imageMediaId: (imageData.imageMediaId as string | null | undefined) ?? null,
      imageR2Key: (imageData.imageR2Key as string | null | undefined) ?? null,
      imageR2Url: (imageData.imageR2Url as string | null | undefined) ?? null,
      sortOrder,
      isActive: asBoolean(body.isActive, true) ?? true,
    },
  });
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk(
    { item, translationWarning: collectWarnings(nameAr.warning, descriptionAr.warning) },
    { status: 201 },
  );
}

export const POST = withApi(POSTHandler);
