import { withApi } from "@/lib/route";
import { requireFirebaseUser } from "@/lib/auth";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { serializeRestaurantBranding } from "@/lib/restaurant";
import { asOptionalString, asString } from "@/lib/validate";
import { isReservedSlug, validateSlug } from "@menulix/shared";

export const runtime = "nodejs";

function toSlugBase(rawName: string): string {
  const cleaned = rawName
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9\s-]/g, "")
    .replace(/\s+/g, "-")
    .replace(/-+/g, "-")
    .replace(/^-+|-+$/g, "")
    .slice(0, 40);

  if (cleaned.length >= 2 && !isReservedSlug(cleaned)) {
    return cleaned;
  }
  return "restaurant";
}

async function generateUniqueSlug(
  tx: Parameters<Parameters<typeof prisma.$transaction>[0]>[0],
  nameEn: string,
  requestedSlug?: string,
): Promise<string> {
  if (requestedSlug) {
    const candidate = requestedSlug.trim().toLowerCase();
    if (validateSlug(candidate) === null) {
      const taken = await tx.restaurant.findUnique({ where: { slug: candidate } });
      if (!taken) return candidate;
    }
  }

  const base = toSlugBase(nameEn);
  const direct = await tx.restaurant.findUnique({ where: { slug: base } });
  if (!direct && validateSlug(base) === null) {
    return base;
  }

  for (let attempt = 0; attempt < 20; attempt++) {
    const suffix = Math.floor(1000 + Math.random() * 9000);
    const candidate = `${base.slice(0, 45)}-${suffix}`;
    const taken = await tx.restaurant.findUnique({ where: { slug: candidate } });
    if (!taken && validateSlug(candidate) === null) {
      return candidate;
    }
  }

  return `${base.slice(0, 36)}-${Date.now().toString(36)}`;
}

/**
 * POST /api/admin/register-restaurant
 *
 * Allows a newly authenticated Firebase user (email/password or Google,
 * verified or unverified) to register their restaurant once and become its
 * active Restaurant Admin in Neon PostgreSQL.
 */
async function POSTHandler(request: Request) {
  const auth = await requireFirebaseUser();
  if ("error" in auth) return auth.error;
  const user = auth.user;

  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);

  const nameEn = asString(body.nameEn)?.trim();
  if (!nameEn || nameEn.length < 2) {
    return jsonError("Restaurant name must be at least 2 characters", 400);
  }

  const nameKu = asString(body.nameKu)?.trim() || nameEn;
  const nameAr = asString(body.nameAr)?.trim() || nameEn;
  const phoneNumber = asOptionalString(body.phoneNumber) ?? null;
  const requestedSlug = asOptionalString(body.slug);

  const existingAdmin = await prisma.adminUser.findFirst({
    where: { firebaseUid: user.uid },
    include: { restaurant: true },
  });

  if (existingAdmin && existingAdmin.restaurant) {
    if (!existingAdmin.isActive) {
      return jsonError("ADMIN_NOT_AUTHORIZED", 403);
    }
    return jsonOk(
      {
        error: "RESTAURANT_ALREADY_REGISTERED",
        restaurant: serializeRestaurantBranding(existingAdmin.restaurant),
        session: {
          authenticated: true,
          restaurantId: existingAdmin.restaurant.id,
          restaurantSlug: existingAdmin.restaurant.slug,
          adminUserId: existingAdmin.id,
          firebaseUid: user.uid,
          email: user.email,
          emailVerified: user.emailVerified,
        },
      },
      { status: 409 },
    );
  }

  try {
    const result = await prisma.$transaction(async (tx) => {
      // Re-check inside transaction to guard against concurrent duplicate requests
      const concurrent = await tx.adminUser.findFirst({
        where: { firebaseUid: user.uid },
        include: { restaurant: true },
      });
      if (concurrent && concurrent.restaurant) {
        return { duplicate: true as const, admin: concurrent, restaurant: concurrent.restaurant };
      }

      const slug = await generateUniqueSlug(tx, nameEn, requestedSlug ?? undefined);
      const restaurant = await tx.restaurant.create({
        data: {
          slug,
          nameEn,
          nameKu,
          nameAr,
          phoneNumber,
          uiSettings: { create: {} },
          theme: { create: { appBg: "#FFFFFF" } },
        },
      });

      const admin = await tx.adminUser.create({
        data: {
          firebaseUid: user.uid,
          email: user.email,
          displayName: user.name?.trim() || user.email || "Restaurant Owner",
          pinHash: "",
          restaurantId: restaurant.id,
          isActive: true,
          lastLoginAt: new Date(),
        },
      });

      return { duplicate: false as const, admin, restaurant };
    });

    const payload = {
      restaurant: serializeRestaurantBranding(result.restaurant),
      session: {
        authenticated: true,
        restaurantId: result.restaurant.id,
        restaurantSlug: result.restaurant.slug,
        adminUserId: result.admin.id,
        firebaseUid: user.uid,
        email: user.email,
        emailVerified: user.emailVerified,
      },
    };

    if (result.duplicate) {
      return jsonOk(
        { error: "RESTAURANT_ALREADY_REGISTERED", ...payload },
        { status: 409 },
      );
    }

    return jsonOk(payload, { status: 201 });
  } catch (error) {
    // Handle unique constraint race on firebase_uid gracefully
    const code =
      typeof error === "object" && error !== null && "code" in error
        ? String((error as { code?: unknown }).code)
        : "";
    if (code === "P2002") {
      const winner = await prisma.adminUser.findFirst({
        where: { firebaseUid: user.uid },
        include: { restaurant: true },
      });
      if (winner && winner.restaurant) {
        return jsonOk(
          {
            error: "RESTAURANT_ALREADY_REGISTERED",
            restaurant: serializeRestaurantBranding(winner.restaurant),
            session: {
              authenticated: true,
              restaurantId: winner.restaurant.id,
              restaurantSlug: winner.restaurant.slug,
              adminUserId: winner.id,
              firebaseUid: user.uid,
              email: user.email,
              emailVerified: user.emailVerified,
            },
          },
          { status: 409 },
        );
      }
    }
    return jsonError("Unable to register restaurant", 500);
  }
}

export const POST = withApi(POSTHandler);
