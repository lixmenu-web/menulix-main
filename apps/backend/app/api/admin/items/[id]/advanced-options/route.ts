import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { jsonError, jsonOk } from "@/lib/http";
import { getItemAdvancedOptions } from "@/lib/menu";
import { prisma } from "@/lib/prisma";

export const runtime = "nodejs";

async function GETHandler(_request: Request, ctx: RouteContext<"/api/admin/items/[id]/advanced-options">) {
  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;
  const { id } = await ctx.params;
  const item = await prisma.item.findFirst({ where: { id, restaurantId: auth.restaurantId } });
  if (!item) return jsonError("Not found", 404);
  const advanced = await getItemAdvancedOptions(item.id, auth.restaurantId, false);
  return jsonOk({ itemId: item.id, groups: advanced.groups, levels: advanced.levels });
}

export const GET = withApi(GETHandler);
