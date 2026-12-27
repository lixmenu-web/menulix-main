import { withApi } from "@/lib/route";
import { cacheGet, cacheSet } from "@/lib/cache";
import { jsonOk } from "@/lib/http";
import { getPlatformFooter } from "@/lib/restaurant";

export const runtime = "nodejs";

async function GETHandler() {
  const cached = cacheGet<unknown>("platform:footer");
  if (cached) return jsonOk(cached, { cacheSeconds: 30 });
  const payload = await getPlatformFooter();
  cacheSet("platform:footer", payload, 30_000);
  return jsonOk(payload, { cacheSeconds: 30 });
}

export const GET = withApi(GETHandler);
