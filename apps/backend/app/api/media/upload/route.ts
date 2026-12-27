import { withApi } from "@/lib/route";
import { requireAdminSession } from "@/lib/auth";
import { jsonError, jsonOk } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { enforceUploadRateLimit, parseUploadFile, readUploadForm } from "@/lib/upload";

export const runtime = "nodejs";

async function POSTHandler(request: Request) {
  const limited = enforceUploadRateLimit(request);
  if (limited) return limited;

  const auth = await requireAdminSession();
  if ("error" in auth) return auth.error;

  const parsedForm = await readUploadForm(request);
  if ("error" in parsedForm) return parsedForm.error;
  const form = parsedForm.form;
  const scope = String(form.get("scope") || "itemImage");
  const parsed = await parseUploadFile(form, scope === "welcomeBg" ? "welcomeBg" : "itemImage");
  if ("error" in parsed) return parsed.error;

  try {
    const media = await prisma.media.create({
      data: {
        mimeType: parsed.contentType,
        bytes: parsed.buffer,
        size: parsed.optimizedSize,
        restaurantId: auth.restaurantId,
      },
    });
    return jsonOk({ id: media.id, mimeType: media.mimeType, size: media.size }, { status: 201 });
  } catch {
    return jsonError("Unable to store uploaded media", 500);
  }
}

export const POST = withApi(POSTHandler);
