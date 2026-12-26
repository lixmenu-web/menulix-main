import { withApi } from "@/lib/route";
import { safeEqual, setSuperAdminSession } from "@/lib/auth";
import { getClientIp, jsonError, jsonOk, readJson } from "@/lib/http";
import { consumeLoginAttempt, resetLoginAttempts } from "@/lib/rate-limit";

export const runtime = "nodejs";

async function POSTHandler(request: Request) {
  const ip = getClientIp(request);
  const limit = consumeLoginAttempt("super-admin-login", ip);
  if (!limit.allowed) {
    return jsonError("Too many login attempts. Try again later.", 429);
  }

  const body = await readJson<{ pin?: string }>(request);
  if (!body) return jsonError("Invalid JSON body", 400);
  const expected = process.env.SUPER_ADMIN_PASSWORD;
  if (!expected) return jsonError("Super admin password is not configured", 500);
  if (typeof body.pin !== "string" || !safeEqual(body.pin, expected)) {
    return jsonError("Invalid PIN", 401);
  }

  await setSuperAdminSession();
  resetLoginAttempts("super-admin-login", ip);
  return jsonOk({ ok: true });
}

export const POST = withApi(POSTHandler);
