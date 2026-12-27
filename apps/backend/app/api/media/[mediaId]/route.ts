import { withApi } from "@/lib/route";
import { serveMedia } from "@/lib/media";

export const runtime = "nodejs";

async function GETHandler(request: Request, ctx: RouteContext<"/api/media/[mediaId]">) {
  const { mediaId } = await ctx.params;
  return serveMedia(mediaId, request, false);
}

export const GET = withApi(GETHandler);
