import { withApi } from "@/lib/route";
import { cacheGet, cacheSet } from "@/lib/cache";
import { jsonError, jsonOk } from "@/lib/http";
import { getPublicMenuTree } from "@/lib/menu";
import { getPlatformFooter, getRestaurantBundle, serializeRestaurantBranding } from "@/lib/restaurant";
import { serializeTheme, serializeUiSettings } from "@/lib/defaults";
import { isReservedSlug } from "@menulix/shared";

export const runtime = "nodejs";

async function GETHandler(_request: Request, ctx: RouteContext<"/api/[slug]/public/menu-bootstrap">) {
  const { slug } = await ctx.params;
  if (isReservedSlug(slug)) return jsonError("Not found", 404);

  const cacheKey = `bootstrap:${slug}`;
  const cached = cacheGet<unknown>(cacheKey);
  if (cached) return jsonOk(cached, { cacheSeconds: 30 });

  const restaurant = await getRestaurantBundle(slug);
  if (!restaurant) return jsonError("Not found", 404);

  const [sections, platform] = await Promise.all([
    getPublicMenuTree(restaurant.id, false),
    getPlatformFooter(),
  ]);

  const payload = {
    restaurant: {
      ...serializeRestaurantBranding(restaurant),
      footerLogoR2Url: restaurant.footerLogoR2Url || platform.footerLogoR2Url,
    },
    theme: serializeTheme(restaurant.theme),
    sections,
    uiSettings: serializeUiSettings(restaurant.uiSettings),
    platform,
  };

  cacheSet(cacheKey, payload, 30_000);
  return jsonOk(payload, { cacheSeconds: 30 });
}

export const GET = withApi(GETHandler);
