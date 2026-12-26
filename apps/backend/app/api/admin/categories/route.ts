import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateMenuCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { nextSortOrder } from "@/lib/menu";
import { prisma } from "@/lib/prisma";
import { assignVerifiedImageFields } from "@/lib/r2-refs";
import { collectWarnings, resolveArabicField } from "@/lib/translate";
import { asBoolean, asInt, asString } from "@/lib/validate";

export const runtime = "nodejs";

async function POSTHandler(request: Request) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);

  const sectionId = asString(body.sectionId);
  const nameKu = asString(body.nameKu)?.trim();
  const nameEn = asString(body.nameEn)?.trim();
  if (!sectionId) return jsonError("sectionId is required", 400);
  if (!nameKu || !nameEn) return jsonError("nameKu and nameEn are required", 400);

  const section = await prisma.section.findFirst({
    where: { id: sectionId, restaurantId: auth.restaurantId },
  });
  if (!section) return jsonError("Section not found", 404);

  const arabic = await resolveArabicField(nameEn, asString(body.nameAr));
  const sortOrder =
    asInt(body.sortOrder) ?? (await nextSortOrder("category", { restaurantId: auth.restaurantId, sectionId }));

  const imageData: Record<string, unknown> = {};
  const assigned = await assignVerifiedImageFields(auth.restaurantId, body, imageData);
  if ("error" in assigned) return assigned.error;

  const category = await prisma.category.create({
    data: {
      restaurantId: auth.restaurantId,
      sectionId,
      nameKu,
      nameEn,
      nameAr: arabic.text,
      nameArManual: arabic.manual,
      imageMediaId: (imageData.imageMediaId as string | null | undefined) ?? null,
      imageR2Key: (imageData.imageR2Key as string | null | undefined) ?? null,
      imageR2Url: (imageData.imageR2Url as string | null | undefined) ?? null,
      sortOrder,
      isActive: asBoolean(body.isActive, true) ?? true,
    },
  });
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ category, translationWarning: collectWarnings(arabic.warning) }, { status: 201 });
}

export const POST = withApi(POSTHandler);
