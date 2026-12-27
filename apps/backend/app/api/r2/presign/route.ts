import { withApi } from "@/lib/route";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { validateDeclaredUpload } from "@/lib/images";
import { presignR2Put } from "@/lib/r2";
import { authorizeUpload, buildObjectKey, enforceUploadRateLimit, requireR2 } from "@/lib/upload";

export const runtime = "nodejs";

async function POSTHandler(request: Request) {
  const limited = enforceUploadRateLimit(request);
  if (limited) return limited;

  const missing = requireR2();
  if (missing) return missing;

  const body = await readJson<{
    scope?: string;
    restaurantId?: string;
    itemId?: string;
    fileName?: string;
    contentType?: string;
  }>(request);
  if (!body) return jsonError("Invalid JSON body", 400);
  if (!body.scope) return jsonError("scope is required", 400);
  if (!body.fileName) return jsonError("fileName is required", 400);
  if (!body.contentType) return jsonError("contentType is required", 400);

  const declaredError = validateDeclaredUpload(body.fileName, body.contentType, body.scope);
  if (declaredError) return jsonError(declaredError, 400);

  const auth = await authorizeUpload(body.scope, body.restaurantId);
  if ("error" in auth) return auth.error;

  const key = buildObjectKey(body.scope, auth.restaurantId, body.fileName, body.itemId);
  const signed = await presignR2Put(key, body.contentType);
  return jsonOk(signed);
}

export const POST = withApi(POSTHandler);
