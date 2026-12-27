import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { jsonOk } from "@/lib/http";
import { prisma } from "@/lib/prisma";

export const runtime = "nodejs";

async function GETHandler() {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const feedback = await prisma.feedback.findMany({
    where: { restaurantId: auth.restaurantId },
    orderBy: { createdAt: "desc" },
  });
  return jsonOk({ feedback });
}

export const GET = withApi(GETHandler);
