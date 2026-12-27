import { withApi } from "@/lib/route";
import { serveMedia } from "@/lib/media";

export const runtime = "nodejs";

async function GETHandler(request: Request, ctx: RouteContext<"/assets/[mediaId]">) {
  const { mediaId } = await ctx.params;
  return serveMedia(mediaId, request, true);
}

export const GET = withApi(GETHandler);
