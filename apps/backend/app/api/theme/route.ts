import { withApi } from "@/lib/route";
import { cacheGet, cacheSet } from "@/lib/cache";
import { DEFAULT_THEME, serializeTheme } from "@/lib/defaults";
import { jsonOk } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { isReservedSlug } from "@menulix/shared";

export const runtime = "nodejs";

async function GETHandler(request: Request) {
  const slug = new URL(request.url).searchParams.get("slug")?.trim() || "";
  if (!slug || isReservedSlug(slug)) {
    return jsonOk({ theme: DEFAULT_THEME }, { cacheSeconds: 30 });
  }

  const cacheKey = `theme:${slug}:api`;
  const cached = cacheGet<unknown>(cacheKey);
  if (cached) return jsonOk(cached, { cacheSeconds: 30 });

  const restaurant = await prisma.restaurant.findUnique({
    where: { slug },
    include: { theme: true },
  });
  const payload = { theme: serializeTheme(restaurant?.theme ?? null) };
  cacheSet(cacheKey, payload, 30_000);
  return jsonOk(payload, { cacheSeconds: 30 });
}

export const GET = withApi(GETHandler);
