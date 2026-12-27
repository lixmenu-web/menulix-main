import { withApi } from "@/lib/route";
import { clearAdminSession } from "@/lib/auth";
import { jsonOk } from "@/lib/http";

export const runtime = "nodejs";

async function POSTHandler() {
  await clearAdminSession();
  return jsonOk({ ok: true });
}

export const POST = withApi(POSTHandler);
