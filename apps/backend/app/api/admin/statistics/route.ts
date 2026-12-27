import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { jsonOk } from "@/lib/http";
import { prisma } from "@/lib/prisma";

export const runtime = "nodejs";

async function GETHandler() {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const restaurantId = auth.restaurantId;

  const [views, dailyWelcome, feedback, sections, categories, items, activeItems] = await Promise.all([
    prisma.pageView.groupBy({
      by: ["page"],
      where: { restaurantId },
      _sum: { count: true },
    }),
    prisma.pageView.findMany({
      where: { restaurantId, page: "welcome" },
      orderBy: { day: "asc" },
      select: { day: true, count: true },
    }),
    prisma.feedback.aggregate({
      where: { restaurantId },
      _avg: { staffRating: true, serviceRating: true, hygieneRating: true },
      _count: { _all: true },
    }),
    prisma.section.count({ where: { restaurantId } }),
    prisma.category.count({ where: { restaurantId } }),
    prisma.item.count({ where: { restaurantId } }),
    prisma.item.count({ where: { restaurantId, isActive: true } }),
  ]);

  const totals = { welcome: 0, menu: 0, feedback: 0 };
  for (const row of views) {
    if (row.page === "welcome" || row.page === "menu" || row.page === "feedback") {
      totals[row.page] = row._sum.count ?? 0;
    }
  }

  return jsonOk({
    linkOpens: totals.welcome,
    menuOpens: totals.menu,
    feedbackOpens: totals.feedback,
    funnel: {
      welcome: totals.welcome,
      menu: totals.menu,
      feedback: totals.feedback,
    },
    dailyOpens: dailyWelcome.map((row) => ({
      day: row.day.toISOString().slice(0, 10),
      count: row.count,
    })),
    feedbackAverages: {
      count: feedback._count._all,
      staffRating: feedback._avg.staffRating,
      serviceRating: feedback._avg.serviceRating,
      hygieneRating: feedback._avg.hygieneRating,
    },
    menuCounts: {
      sections,
      categories,
      items,
      activeItems,
    },
  });
}

export const GET = withApi(GETHandler);
