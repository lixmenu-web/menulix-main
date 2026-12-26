import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { invalidateMenuCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { asInt } from "@/lib/validate";

export const runtime = "nodejs";

async function POSTHandler(request: Request) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const body = await readJson<{ items?: { id?: string; sortOrder?: number }[] }>(request);
  if (!body?.items || !Array.isArray(body.items)) return jsonError("items is required", 400);

  const ids = body.items.map((item) => item.id).filter((id): id is string => Boolean(id));
  const owned = await prisma.advancedOptionGroup.findMany({
    where: { restaurantId: auth.restaurantId, id: { in: ids } },
    select: { id: true },
  });
  if (owned.length !== ids.length) return jsonError("One or more groups were not found", 404);

  await prisma.$transaction(
    body.items.map((item) =>
      prisma.advancedOptionGroup.update({
        where: { id: item.id as string },
        data: { sortOrder: asInt(item.sortOrder) ?? 0 },
      }),
    ),
  );
  invalidateMenuCaches(auth.restaurantSlug);
  return jsonOk({ ok: true });
}

export const POST = withApi(POSTHandler);
