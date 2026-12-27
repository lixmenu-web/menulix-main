import { withApi } from "@/lib/route";
import { isSuperAdminAuthenticated } from "@/lib/auth";
import { jsonError, jsonOk } from "@/lib/http";

export const runtime = "nodejs";

async function GETHandler() {
  if (!(await isSuperAdminAuthenticated())) {
    return jsonError("SESSION_EXPIRED", 401);
  }
  return jsonOk({ authenticated: true });
}

export const GET = withApi(GETHandler);
