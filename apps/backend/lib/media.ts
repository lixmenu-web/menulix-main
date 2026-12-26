import { prisma } from "@/lib/prisma";

export async function serveMedia(mediaId: string, request: Request, allowRange: boolean) {
  const media = await prisma.media.findUnique({ where: { id: mediaId } });
  if (!media) {
    return new Response(JSON.stringify({ error: "Not found" }), {
      status: 404,
      headers: { "Content-Type": "application/json" },
    });
  }

  const bytes = Buffer.from(media.bytes);
  const mimeType = media.mimeType || "application/octet-stream";
  const size = bytes.length;
  const headers = new Headers({
    "Content-Type": mimeType,
    "Cache-Control": "public, max-age=31536000, immutable",
    "Accept-Ranges": allowRange ? "bytes" : "none",
  });

  if (allowRange) {
    const range = request.headers.get("range");
    if (range) {
      const match = /bytes=(\d*)-(\d*)/.exec(range);
      if (match) {
        const start = match[1] ? Number(match[1]) : 0;
        const end = match[2] ? Number(match[2]) : size - 1;
        if (Number.isNaN(start) || Number.isNaN(end) || start > end || start >= size) {
          return new Response(null, {
            status: 416,
            headers: { "Content-Range": `bytes */${size}` },
          });
        }
        const chunk = bytes.subarray(start, Math.min(end, size - 1) + 1);
        headers.set("Content-Range", `bytes ${start}-${start + chunk.length - 1}/${size}`);
        headers.set("Content-Length", String(chunk.length));
        return new Response(chunk, { status: 206, headers });
      }
    }
  }

  headers.set("Content-Length", String(size));
  return new Response(bytes, { status: 200, headers });
}
