import { withApi } from "@/lib/route";
import bcrypt from "bcryptjs";
import { isPin4, requireSuperAdmin } from "@/lib/auth";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";

export const runtime = "nodejs";

function serializeAdmin(admin: {
  id: string;
  restaurantId: string;
  displayName: string;
  isActive: boolean;
  lastLoginAt: Date | null;
  createdAt: Date;
  updatedAt: Date;
}) {
  return {
    id: admin.id,
    restaurantId: admin.restaurantId,
    displayName: admin.displayName,
    isActive: admin.isActive,
    lastLoginAt: admin.lastLoginAt,
    createdAt: admin.createdAt,
    updatedAt: admin.updatedAt,
  };
}

async function GETHandler(request: Request) {
  const auth = await requireSuperAdmin();
  if ("error" in auth) return auth.error;
  const restaurantId = new URL(request.url).searchParams.get("restaurantId");
  if (!restaurantId) return jsonError("restaurantId is required", 400);

  const admins = await prisma.adminUser.findMany({
    where: { restaurantId },
    orderBy: { createdAt: "asc" },
  });
  return jsonOk({ admins: admins.map(serializeAdmin) });
}

async function POSTHandler(request: Request) {
  const auth = await requireSuperAdmin();
  if ("error" in auth) return auth.error;
  const body = await readJson<{ restaurantId?: string; pin?: string; displayName?: string }>(request);
  if (!body) return jsonError("Invalid JSON body", 400);
  if (!body.restaurantId) return jsonError("restaurantId is required", 400);
  if (!isPin4(body.pin)) return jsonError("PIN must be exactly 4 digits", 400);

  const restaurant = await prisma.restaurant.findUnique({ where: { id: body.restaurantId } });
  if (!restaurant) return jsonError("Restaurant not found", 404);

  const admin = await prisma.adminUser.create({
    data: {
      restaurantId: restaurant.id,
      pinHash: await bcrypt.hash(body.pin, 10),
      displayName: body.displayName?.trim() || "Admin",
    },
  });
  return jsonOk({ admin: serializeAdmin(admin) }, { status: 201 });
}

async function PUTHandler(request: Request) {
  const auth = await requireSuperAdmin();
  if ("error" in auth) return auth.error;
  const body = await readJson<{ adminId?: string; newPin?: string }>(request);
  if (!body) return jsonError("Invalid JSON body", 400);
  if (!body.adminId) return jsonError("adminId is required", 400);
  if (!isPin4(body.newPin)) return jsonError("PIN must be exactly 4 digits", 400);

  const existing = await prisma.adminUser.findUnique({ where: { id: body.adminId } });
  if (!existing) return jsonError("Not found", 404);

  const admin = await prisma.adminUser.update({
    where: { id: body.adminId },
    data: { pinHash: await bcrypt.hash(body.newPin, 10) },
  });
  return jsonOk({ admin: serializeAdmin(admin) });
}

async function DELETEHandler(request: Request) {
  const auth = await requireSuperAdmin();
  if ("error" in auth) return auth.error;
  const body = await readJson<{ adminId?: string }>(request);
  if (!body?.adminId) return jsonError("adminId is required", 400);

  const existing = await prisma.adminUser.findUnique({ where: { id: body.adminId } });
  if (!existing) return jsonError("Not found", 404);

  if (existing.isActive) {
    const activeCount = await prisma.adminUser.count({
      where: { restaurantId: existing.restaurantId, isActive: true },
    });
    if (activeCount <= 1) return jsonError("Cannot delete the last active admin", 400);
  }

  await prisma.adminUser.delete({ where: { id: existing.id } });
  return jsonOk({ ok: true });
}

export const GET = withApi(GETHandler);
export const POST = withApi(POSTHandler);
export const PUT = withApi(PUTHandler);
export const DELETE = withApi(DELETEHandler);
