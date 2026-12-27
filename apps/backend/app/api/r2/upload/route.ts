import { withApi } from "@/lib/route";
import { jsonOk } from "@/lib/http";
import { deleteR2Key, putR2Object } from "@/lib/r2";
import {
  authorizeUpload,
  buildObjectKey,
  enforceUploadRateLimit,
  parseUploadFile,
  readUploadForm,
  requireR2,
} from "@/lib/upload";

export const runtime = "nodejs";

async function POSTHandler(request: Request) {
  const limited = enforceUploadRateLimit(request);
  if (limited) return limited;

  const missing = requireR2();
  if (missing) return missing;

  const parsedForm = await readUploadForm(request);
  if ("error" in parsedForm) return parsedForm.error;
  const form = parsedForm.form;
  const scope = String(form.get("scope") || "");
  const restaurantId = form.get("restaurantId") ? String(form.get("restaurantId")) : null;
  const itemId = form.get("itemId") ? String(form.get("itemId")) : null;

  const auth = await authorizeUpload(scope, restaurantId);
  if ("error" in auth) return auth.error;

  const parsed = await parseUploadFile(form, scope);
  if ("error" in parsed) return parsed.error;

  const key = buildObjectKey(scope, auth.restaurantId, parsed.file.name, itemId);
  try {
    const stored = await putR2Object(key, parsed.buffer, parsed.contentType);
    return jsonOk({
      key: stored.key,
      publicUrl: stored.publicUrl,
      contentType: parsed.contentType,
      originalSize: parsed.originalSize,
      optimizedSize: parsed.optimizedSize,
    });
  } catch (error) {
    await deleteR2Key(key).catch(() => undefined);
    throw error;
  }
}

export const POST = withApi(POSTHandler);
