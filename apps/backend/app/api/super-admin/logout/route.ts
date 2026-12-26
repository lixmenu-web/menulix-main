import { withApi } from "@/lib/route";
import { clearSuperAdminSession } from "@/lib/auth";
import { jsonOk } from "@/lib/http";

export const runtime = "nodejs";

async function POSTHandler() {
  await clearSuperAdminSession();
  return jsonOk({ ok: true });
}

export const POST = withApi(POSTHandler);
