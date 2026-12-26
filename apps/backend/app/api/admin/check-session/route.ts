import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { jsonOk } from "@/lib/http";

export const runtime = "nodejs";

async function GETHandler() {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  return jsonOk({
    authenticated: true,
    restaurantId: auth.restaurantId,
    restaurantSlug: auth.restaurantSlug,
    adminUserId: auth.adminUserId,
  });
}

export const GET = withApi(GETHandler);
