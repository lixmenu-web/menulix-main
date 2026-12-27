import { withApi } from "@/lib/route";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { findRestaurantBySlug } from "@/lib/restaurant";
import { asOptionalString, rating1to5 } from "@/lib/validate";

export const runtime = "nodejs";

async function POSTHandler(request: Request) {
  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);

  const restaurantSlug = typeof body.restaurantSlug === "string" ? body.restaurantSlug.trim() : "";
  if (!restaurantSlug) return jsonError("restaurantSlug is required", 400);

  const staffRating = rating1to5(body.staffRating);
  const serviceRating = rating1to5(body.serviceRating);
  const hygieneRating = rating1to5(body.hygieneRating);
  if (!staffRating || !serviceRating || !hygieneRating) {
    return jsonError("staffRating, serviceRating, and hygieneRating must be integers from 1 to 5", 400);
  }

  const restaurant = await findRestaurantBySlug(restaurantSlug);
  if (!restaurant) return jsonError("Not found", 404);

  const feedback = await prisma.feedback.create({
    data: {
      restaurantId: restaurant.id,
      staffRating,
      serviceRating,
      hygieneRating,
      satisfactionEmoji: asOptionalString(body.satisfactionEmoji) ?? null,
      phoneNumber: asOptionalString(body.phoneNumber) ?? null,
      tableNumber: asOptionalString(body.tableNumber) ?? null,
      comment: asOptionalString(body.comment) ?? null,
    },
  });

  return jsonOk({ ok: true, id: feedback.id }, { status: 201 });
}

export const POST = withApi(POSTHandler);
