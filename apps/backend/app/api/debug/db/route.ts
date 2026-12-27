import { withApi } from "@/lib/route";
import { safeEqual } from "@/lib/auth";
import { jsonError, jsonOk } from "@/lib/http";
import { prisma } from "@/lib/prisma";

export const runtime = "nodejs";

async function GETHandler(request: Request) {
  const debugKey = process.env.DEBUG_KEY;
  const allowInProduction = process.env.DEBUG_ALLOW_PRODUCTION === "true";
  if (!debugKey || (process.env.NODE_ENV === "production" && !allowInProduction)) {
    return jsonError("Not found", 404);
  }
  const provided = new URL(request.url).searchParams.get("key") || request.headers.get("x-debug-key") || "";
  if (!safeEqual(provided, debugKey)) return jsonError("Unauthorized", 401);

  const [restaurants, admins] = await Promise.all([
    prisma.restaurant.count(),
    prisma.adminUser.count(),
  ]);
  return jsonOk({ ok: true, restaurants, admins });
}

export const GET = withApi(GETHandler);
