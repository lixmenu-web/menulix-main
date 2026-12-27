import { withApi } from "@/lib/route";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { findRestaurantBySlug } from "@/lib/restaurant";

export const runtime = "nodejs";

const PAGES = new Set(["welcome", "menu", "feedback"]);

function utcDay(date = new Date()) {
  return new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate()));
}

async function POSTHandler(request: Request) {
  const body = await readJson<{ slug?: string; page?: string }>(request);
  if (!body) return jsonError("Invalid JSON body", 400);
  if (!body.slug || typeof body.slug !== "string") return jsonError("slug is required", 400);
  if (!body.page || !PAGES.has(body.page)) {
    return jsonError("page must be welcome, menu, or feedback", 400);
  }

  const restaurant = await findRestaurantBySlug(body.slug.trim());
  if (!restaurant) return jsonError("Not found", 404);

  const day = utcDay();
  const view = await prisma.pageView.upsert({
    where: {
      restaurantId_page_day: {
        restaurantId: restaurant.id,
        page: body.page,
        day,
      },
    },
    create: {
      restaurantId: restaurant.id,
      page: body.page,
      day,
      count: 1,
    },
    update: { count: { increment: 1 } },
  });

  return jsonOk({ ok: true, count: view.count });
}

export const POST = withApi(POSTHandler);
