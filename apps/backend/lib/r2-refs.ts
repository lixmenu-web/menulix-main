import { jsonError } from "@/lib/http";
import { detectFileKind, maxUploadBytesFor } from "@/lib/images";
import {
  headR2Object,
  isPlatformFooterKey,
  isRestaurantOwnedKey,
  keyFromPublicUrl,
  publicUrlForKey,
  r2Configured,
  readR2ObjectPrefix,
} from "@/lib/r2";
import { prisma } from "@/lib/prisma";

type VerifyResult =
  | { error: ReturnType<typeof jsonError> }
  | { key: string | null; url: string | null };

export async function verifyRestaurantR2Ref(options: {
  restaurantId: string;
  key?: string | null;
  url?: string | null;
  scopeHint?: string;
  allowVideo?: boolean;
}): Promise<VerifyResult> {
  const key = options.key ?? null;
  const url = options.url ?? null;
  if (!key && !url) return { key: null, url: null };
  if (!r2Configured()) return { error: jsonError("R2 is not configured", 500) };

  const resolvedKey = key || (url ? keyFromPublicUrl(url) : null);
  if (!resolvedKey) return { error: jsonError("Invalid R2 object reference", 400) };
  if (!isRestaurantOwnedKey(resolvedKey, options.restaurantId)) {
    return { error: jsonError("R2 object does not belong to this restaurant", 403) };
  }
  if (url && url !== publicUrlForKey(resolvedKey)) {
    return { error: jsonError("R2 URL does not match the object key", 400) };
  }

  return verifyStoredObject(resolvedKey, options.scopeHint || "itemImage", Boolean(options.allowVideo));
}

export async function verifyPlatformR2Ref(options: {
  key?: string | null;
  url?: string | null;
}): Promise<VerifyResult> {
  const key = options.key ?? null;
  const url = options.url ?? null;
  if (!key && !url) return { key: null, url: null };
  if (!r2Configured()) return { error: jsonError("R2 is not configured", 500) };

  const resolvedKey = key || (url ? keyFromPublicUrl(url) : null);
  if (!resolvedKey) return { error: jsonError("Invalid R2 object reference", 400) };
  if (!isPlatformFooterKey(resolvedKey)) {
    return { error: jsonError("R2 object is not a platform footer logo", 403) };
  }
  if (url && url !== publicUrlForKey(resolvedKey)) {
    return { error: jsonError("R2 URL does not match the object key", 400) };
  }
  return verifyStoredObject(resolvedKey, "platformFooterLogo", false);
}

async function verifyStoredObject(
  key: string,
  _scope: string,
  allowVideo: boolean,
): Promise<VerifyResult> {
  try {
    const head = await headR2Object(key);
    const size = head.ContentLength ?? 0;
    const prefix = await readR2ObjectPrefix(key);
    const detected = detectFileKind(prefix);
    if (!detected) return { error: jsonError("Uploaded object content is not an allowed file type", 400) };
    if (detected === "video/mp4" && !allowVideo) {
      return { error: jsonError("Video is not allowed for this field", 400) };
    }
    if (size > maxUploadBytesFor(detected)) {
      return { error: jsonError("File exceeds the configured upload size limit", 400) };
    }
    const declared = head.ContentType || detected;
    if (declared && declared !== "application/octet-stream" && declared !== detected) {
      return { error: jsonError("Uploaded object MIME type does not match file content", 400) };
    }
    return { key, url: publicUrlForKey(key) };
  } catch {
    return { error: jsonError("Uploaded R2 object was not found or could not be verified", 400) };
  }
}

export async function assignVerifiedImageFields(
  restaurantId: string,
  body: Record<string, unknown>,
  data: Record<string, unknown>,
  current?: { imageR2Key?: string | null },
) {
  if ("imageMediaId" in body) {
    const mediaId = typeof body.imageMediaId === "string" ? body.imageMediaId.trim() || null : null;
    const media = await verifyOwnedMediaId(restaurantId, mediaId);
    if ("error" in media) return media;
    data.imageMediaId = media.id;
  }
  if ("imageR2Key" in body || "imageR2Url" in body) {
    const verified = await verifyRestaurantR2Ref({
      restaurantId,
      key: typeof body.imageR2Key === "string" ? body.imageR2Key : null,
      url: typeof body.imageR2Url === "string" ? body.imageR2Url : null,
      scopeHint: "itemImage",
    });
    if ("error" in verified) return verified;
    data.imageR2Key = verified.key;
    data.imageR2Url = verified.url;
    data.__previousImageR2Key = current?.imageR2Key ?? null;
  }
  return { ok: true as const };
}

export async function verifyOwnedMediaId(restaurantId: string, mediaId: string | null) {
  if (!mediaId) return { id: null as string | null };
  const media = await prisma.media.findFirst({
    where: { id: mediaId, restaurantId },
    select: { id: true },
  });
  if (!media) return { error: jsonError("Media does not belong to this restaurant", 403) };
  return { id: media.id };
}
