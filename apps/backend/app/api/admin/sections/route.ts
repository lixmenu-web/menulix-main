import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateMenuCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { nextSortOrder } from "@/lib/menu";
import { prisma } from "@/lib/prisma";
import { collectWarnings, resolveArabicField } from "@/lib/translate";
import { asBoolean, asInt, asString } from "@/lib/validate";

export const runtime = "nodejs";

async function POSTHandler(request: Request) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);

  const nameKu = asString(body.nameKu)?.trim();
  const nameEn = asString(body.nameEn)?.trim();
  if (!nameKu || !nameEn) return jsonError("nameKu and nameEn are required", 400);

  const arabic = await resolveArabicField(nameEn, asString(body.nameAr));
  const sortOrder = asInt(body.sortOrder) ?? (await nextSortOrder("section", { restaurantId: auth.restaurantId }));
  const section = await prisma.section.create({
    data: {
      restaurantId: auth.restaurantId,
      nameKu,
      nameEn,
      nameAr: arabic.text,
      nameArManual: arabic.manual,
      sortOrder,
      isActive: asBoolean(body.isActive, true) ?? true,
    },
  });
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ section, translationWarning: collectWarnings(arabic.warning) }, { status: 201 });
}

export const POST = withApi(POSTHandler);
