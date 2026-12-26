import { withApi } from "@/lib/route";
import bcrypt from "bcryptjs";
import { prisma } from "@/lib/prisma";
import { isPin4, setAdminSession } from "@/lib/auth";
import { getClientIp, jsonError, jsonOk, readJson } from "@/lib/http";
import { consumeLoginAttempt, resetLoginAttempts } from "@/lib/rate-limit";
import { findRestaurantBySlug } from "@/lib/restaurant";

export const runtime = "nodejs";

async function POSTHandler(request: Request) {
  const ip = getClientIp(request);
  const body = await readJson<{ pin?: string; slug?: string }>(request);
  if (!body) return jsonError("Invalid JSON body", 400);
  if (!isPin4(body.pin)) return jsonError("PIN must be exactly 4 digits", 400);
  if (!body.slug || typeof body.slug !== "string") return jsonError("slug is required", 400);

  const limit = consumeLoginAttempt("admin-login", `${ip}:${body.slug.trim()}`);
  if (!limit.allowed) {
    return jsonError("Too many login attempts. Try again later.", 429);
  }

  const restaurant = await findRestaurantBySlug(body.slug.trim());
  if (!restaurant) return jsonError("Invalid PIN or restaurant", 401);

  const admins = await prisma.adminUser.findMany({
    where: { restaurantId: restaurant.id, isActive: true },
  });

  let matchedId: string | null = null;
  for (const admin of admins) {
    if (await bcrypt.compare(body.pin, admin.pinHash)) {
      matchedId = admin.id;
      break;
    }
  }

  if (!matchedId) return jsonError("Invalid PIN or restaurant", 401);

  await prisma.adminUser.update({
    where: { id: matchedId },
    data: { lastLoginAt: new Date() },
  });

  await setAdminSession({
    restaurantId: restaurant.id,
    adminUserId: matchedId,
    issuedAt: Date.now(),
  });
  resetLoginAttempts("admin-login", `${ip}:${body.slug.trim()}`);

  return jsonOk({
    ok: true,
    restaurantId: restaurant.id,
    restaurantSlug: restaurant.slug,
    adminUserId: matchedId,
  });
}

export const POST = withApi(POSTHandler);
