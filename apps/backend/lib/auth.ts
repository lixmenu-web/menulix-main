import { createHmac, timingSafeEqual } from "node:crypto";
import { cookies, headers } from "next/headers";
import type { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { isProduction, jsonError } from "@/lib/http";
import {
  extractBearerToken,
  verifyFirebaseIdToken,
  type VerifiedFirebaseUser,
} from "@/lib/firebase-admin";

export const SUPER_ADMIN_COOKIE = "super_admin_session";
const SUPER_ADMIN_SESSION_MAX_AGE = 3600;

export type AdminAuthResult =
  | { error: NextResponse }
  | {
      restaurantId: string;
      restaurantSlug: string;
      adminUserId: string;
      firebaseUid: string;
      email: string | null;
      emailVerified: boolean;
    };

export type AdminAuthDependencies = {
  getAuthorizationHeader?: () => Promise<string | null>;
  verifyToken?: (token: string) => Promise<VerifiedFirebaseUser>;
  findAdminByFirebaseUid?: (firebaseUid: string) => Promise<{
    id: string;
    restaurantId: string;
    isActive: boolean;
    restaurant: { id: string; slug: string };
  } | null>;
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
    maxAge: SUPER_ADMIN_SESSION_MAX_AGE,
  };
}

// ---------------------------------------------------------------------------
// Super Admin Authentication (preserved independently)
// ---------------------------------------------------------------------------

export async function setSuperAdminSession() {
  const store = await cookies();
  store.set(SUPER_ADMIN_COOKIE, encodeSigned("authenticated"), cookieBase());
}

export async function clearSuperAdminSession() {
  const store = await cookies();
  store.set(SUPER_ADMIN_COOKIE, "", { ...cookieBase(), maxAge: 0 });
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

export function isPin4(pin: unknown): pin is string {
  return typeof pin === "string" && /^\d{4}$/.test(pin);
}

export function safeEqual(left: string, right: string) {
  const a = Buffer.from(left);
  const b = Buffer.from(right);
  if (a.length !== b.length) return false;
  return timingSafeEqual(a, b);
}

// ---------------------------------------------------------------------------
// Restaurant Admin Authentication (Firebase ID Token + DB authorization)
// ---------------------------------------------------------------------------

export type FirebaseAuthResult =
  | { error: NextResponse }
  | { user: VerifiedFirebaseUser };

/**
 * Verifies the Firebase ID Token from the Authorization Bearer header.
 * Does NOT require email verification and does NOT require an existing AdminUser.
 */
export async function requireFirebaseUser(
  deps?: Pick<AdminAuthDependencies, "getAuthorizationHeader" | "verifyToken">,
): Promise<FirebaseAuthResult> {
  const readAuthHeader =
    deps?.getAuthorizationHeader ??
    (async () => {
      const store = await headers();
      return store.get("authorization");
    });

  const authHeader = await readAuthHeader();
  const idToken = extractBearerToken(authHeader);
  if (!idToken) {
    return { error: jsonError("UNAUTHORIZED", 401) };
  }

  try {
    const verify = deps?.verifyToken ?? verifyFirebaseIdToken;
    const verified = await verify(idToken);
    return { user: verified };
  } catch (error) {
    const code =
      typeof error === "object" && error !== null && "code" in error
        ? String((error as { code?: unknown }).code)
        : "";
    if (code === "auth/id-token-expired" || code === "auth/id-token-revoked") {
      return { error: jsonError("SESSION_EXPIRED", 401) };
    }
    return { error: jsonError("INVALID_TOKEN", 401) };
  }
}

export async function requireAdminSession(
  urlSlug?: string,
  deps?: AdminAuthDependencies,
): Promise<AdminAuthResult> {
  const auth = await requireFirebaseUser(deps);
  if ("error" in auth) return auth;
  const verified = auth.user;

  const lookupAdmin =
    deps?.findAdminByFirebaseUid ??
    (async (firebaseUid: string) =>
      prisma.adminUser.findFirst({
        where: { firebaseUid, isActive: true },
        select: {
          id: true,
          restaurantId: true,
          isActive: true,
          restaurant: { select: { id: true, slug: true } },
        },
      }));

  const adminUser = await lookupAdmin(verified.uid);
  if (!adminUser || !adminUser.isActive || !adminUser.restaurant) {
    return { error: jsonError("ADMIN_NOT_AUTHORIZED", 403) };
  }

  if (urlSlug && urlSlug !== adminUser.restaurant.slug) {
    return { error: jsonError("SESSION_RESTAURANT_MISMATCH", 403) };
  }

  return {
    restaurantId: adminUser.restaurant.id,
    restaurantSlug: adminUser.restaurant.slug,
    adminUserId: adminUser.id,
    firebaseUid: verified.uid,
    email: verified.email,
    emailVerified: verified.emailVerified,
  };
}
