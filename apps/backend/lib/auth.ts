import { createHmac, timingSafeEqual } from "node:crypto";
import { cookies } from "next/headers";
import type { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { isProduction, jsonError } from "@/lib/http";

export const ADMIN_COOKIE = "admin_session";
export const SUPER_ADMIN_COOKIE = "super_admin_session";
const SESSION_MAX_AGE = 3600;

export type AdminSession = {
  restaurantId: string;
  adminUserId: string;
  issuedAt: number;
};

function sessionSecret() {
  return process.env.SESSION_SECRET || process.env.SUPER_ADMIN_PASSWORD || "";
}

function signValue(value: string) {
  const secret = sessionSecret();
  if (!secret) {
    throw new Error("SESSION_SECRET or SUPER_ADMIN_PASSWORD must be set to sign sessions");
  }
  return createHmac("sha256", secret).update(value).digest("base64url");
}

function encodeSigned(value: string) {
  return `${Buffer.from(value, "utf8").toString("base64url")}.${signValue(value)}`;
}

function decodeSigned(raw: string | undefined) {
  if (!raw) return null;
  const split = raw.lastIndexOf(".");
  if (split <= 0) return null;
  const encoded = raw.slice(0, split);
  const signature = raw.slice(split + 1);
  let value = "";
  try {
    value = Buffer.from(encoded, "base64url").toString("utf8");
  } catch {
    return null;
  }
  const expected = signValue(value);
  const left = Buffer.from(signature);
  const right = Buffer.from(expected);
  if (left.length !== right.length || !timingSafeEqual(left, right)) return null;
  return value;
}

function cookieBase() {
  return {
    httpOnly: true,
    sameSite: "lax" as const,
    secure: isProduction(),
    path: "/",
    maxAge: SESSION_MAX_AGE,
  };
}

export async function setAdminSession(session: AdminSession) {
  const store = await cookies();
  store.set(ADMIN_COOKIE, encodeSigned(JSON.stringify(session)), cookieBase());
}

export async function clearAdminSession() {
  const store = await cookies();
  store.set(ADMIN_COOKIE, "", { ...cookieBase(), maxAge: 0 });
}

export async function setSuperAdminSession() {
  const store = await cookies();
  store.set(SUPER_ADMIN_COOKIE, encodeSigned("authenticated"), cookieBase());
}

export async function clearSuperAdminSession() {
  const store = await cookies();
  store.set(SUPER_ADMIN_COOKIE, "", { ...cookieBase(), maxAge: 0 });
}

export async function readAdminSessionCookie(): Promise<AdminSession | null> {
  const store = await cookies();
  const raw = decodeSigned(store.get(ADMIN_COOKIE)?.value);
  if (!raw) return null;
  try {
    const parsed = JSON.parse(raw) as AdminSession;
    if (!parsed?.restaurantId || !parsed?.adminUserId || !parsed?.issuedAt) return null;
    if (Date.now() - parsed.issuedAt > SESSION_MAX_AGE * 1000) return null;
    return parsed;
  } catch {
    return null;
  }
}

export async function isSuperAdminAuthenticated() {
  const store = await cookies();
  return decodeSigned(store.get(SUPER_ADMIN_COOKIE)?.value) === "authenticated";
}

export async function requireSuperAdmin(): Promise<{ error: NextResponse } | { ok: true }> {
  if (!(await isSuperAdminAuthenticated())) {
    return { error: jsonError("Unauthorized", 401) };
  }
  return { ok: true as const };
}

export async function requireAdminSession(urlSlug?: string): Promise<
  | { error: NextResponse }
  | {
      session: AdminSession;
      restaurantId: string;
      restaurantSlug: string;
      adminUserId: string;
    }
> {
  const session = await readAdminSessionCookie();
  if (!session) {
    return { error: jsonError("SESSION_EXPIRED", 401) };
  }

  const restaurant = await prisma.restaurant.findUnique({
    where: { id: session.restaurantId },
    select: { id: true, slug: true },
  });
  if (!restaurant) {
    await clearAdminSession();
    return { error: jsonError("SESSION_EXPIRED", 401) };
  }

  const adminUser = await prisma.adminUser.findFirst({
    where: { id: session.adminUserId, restaurantId: restaurant.id, isActive: true },
    select: { id: true },
  });
  if (!adminUser) {
    await clearAdminSession();
    return { error: jsonError("SESSION_EXPIRED", 401) };
  }

  if (urlSlug && urlSlug !== restaurant.slug) {
    return { error: jsonError("SESSION_RESTAURANT_MISMATCH", 403) };
  }

  return {
    session,
    restaurantId: restaurant.id,
    restaurantSlug: restaurant.slug,
    adminUserId: adminUser.id,
  };
}

export function isPin4(pin: unknown): pin is string {
  return typeof pin === "string" && /^\d{4}$/.test(pin);
}

export function safeEqual(left: string, right: string) {
  const a = Buffer.from(left);
  const b = Buffer.from(right);
  if (a.length !== b.length) return false;
  return timingSafeEqual(a, b);
}
