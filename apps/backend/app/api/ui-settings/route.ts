import { withApi } from "@/lib/route";
import { serializeTheme, serializeUiSettings } from "@/lib/defaults";
import { jsonError, jsonOk } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { isReservedSlug } from "@menulix/shared";

export const runtime = "nodejs";

async function GETHandler(request: Request) {
  const url = new URL(request.url);
  const slug = url.searchParams.get("slug")?.trim() || "";
  const restaurantId = url.searchParams.get("restaurantId")?.trim() || "";
  if (!slug && !restaurantId) return jsonError("slug or restaurantId is required", 400);
  if (slug && isReservedSlug(slug)) return jsonError("Not found", 404);

  const restaurant = await prisma.restaurant.findFirst({
    where: slug ? { slug } : { id: restaurantId },
    include: { uiSettings: true, theme: true },
  });
  if (!restaurant) return jsonError("Not found", 404);

  const ui = serializeUiSettings(restaurant.uiSettings);
  const theme = serializeTheme(restaurant.theme);
  return jsonOk(
    {
      ...ui,
      serviceChargePercent: restaurant.serviceChargePercent ?? 0,
      headerFooterBgColor: theme.headerFooterBgColor,
      glassTintColor: theme.glassTintColor,
    },
    { cacheSeconds: 30 },
  );
}

export const GET = withApi(GETHandler);
