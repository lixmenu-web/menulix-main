import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { jsonOk } from "@/lib/http";
import { getAdminMenuTree } from "@/lib/menu";

export const runtime = "nodejs";

async function GETHandler() {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const sections = await getAdminMenuTree(auth.restaurantId);
  return jsonOk({ sections });
}

export const GET = withApi(GETHandler);
