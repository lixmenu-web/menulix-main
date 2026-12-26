import { requireAdminSession, requireSuperAdmin } from "@/lib/auth";
import { getClientIp, jsonError } from "@/lib/http";
import { optimizeUpload, validateFileContent } from "@/lib/images";
import { consumeUploadAttempt } from "@/lib/rate-limit";
import { platformFooterKey, r2Configured, restaurantObjectKey } from "@/lib/r2";

export const RESTAURANT_SCOPES = new Set([
  "logo",
  "footerLogo",
  "welcomeBg",
  "menuBg",
  "itemImage",
  "categoryImage",
]);

export function enforceUploadRateLimit(request: Request) {
  const limit = consumeUploadAttempt(getClientIp(request));
  if (!limit.allowed) return jsonError("Too many uploads. Try again later.", 429);
  return null;
}

export async function authorizeUpload(scope: string, restaurantIdFromClient?: string | null) {
  if (scope === "platformFooterLogo") {
    const superAuth = await requireSuperAdmin();
    if ("error" in superAuth) return { error: superAuth.error };
    return { scope, restaurantId: null as string | null, itemAware: false };
  }

  if (!RESTAURANT_SCOPES.has(scope)) {
    return { error: jsonError("Invalid scope", 400) };
  }

  const auth = await requireAdminSession();
  if ("error" in auth) {
    const superAuth = await requireSuperAdmin();
    if ("error" in superAuth) return { error: auth.error };
    if (!restaurantIdFromClient) return { error: jsonError("restaurantId is required", 400) };
    return { scope, restaurantId: restaurantIdFromClient, itemAware: true };
  }

  if (restaurantIdFromClient && restaurantIdFromClient !== auth.restaurantId) {
    return { error: jsonError("SESSION_RESTAURANT_MISMATCH", 403) };
  }

  return { scope, restaurantId: auth.restaurantId, itemAware: true };
}

export async function parseUploadFile(form: FormData, scope: string) {
  const file = form.get("file");
  if (!(file instanceof File)) return { error: jsonError("file is required", 400) };
  const mimeType = file.type || "application/octet-stream";
  const original = Buffer.from(await file.arrayBuffer());
  const validated = validateFileContent({
    buffer: original,
    fileName: file.name,
    declaredMime: mimeType,
    scope,
  });
  if ("error" in validated) return { error: jsonError(validated.error, 400) };

  try {
    const optimized = await optimizeUpload(original, validated.kind);
    return {
      file,
      mimeType,
      originalSize: original.length,
      buffer: optimized.buffer,
      contentType: optimized.contentType,
      optimizedSize: optimized.optimizedSize,
    };
  } catch {
    return { error: jsonError("Unable to process uploaded file", 400) };
  }
}

export function buildObjectKey(
  scope: string,
  restaurantId: string | null,
  fileName: string,
  itemId?: string | null,
) {
  if (scope === "platformFooterLogo") return platformFooterKey(fileName);
  return restaurantObjectKey(restaurantId as string, scope, fileName, itemId || undefined);
}

export function requireR2() {
  if (!r2Configured()) return jsonError("R2 is not configured", 500);
  return null;
}

export async function readUploadForm(request: Request) {
  try {
    return { form: await request.formData() };
  } catch {
    return { error: jsonError("Expected multipart form data", 400) };
  }
}
