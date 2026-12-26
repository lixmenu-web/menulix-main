import type { UploadScope } from "@menulix/types";

export const DEFAULT_MAX_IMAGE_BYTES = 8 * 1024 * 1024;
export const DEFAULT_MAX_VIDEO_BYTES = 40 * 1024 * 1024;

const IMAGE_TYPES = new Set(["image/jpeg", "image/png", "image/webp"]);
const IMAGE_EXTENSIONS = new Set([".jpg", ".jpeg", ".png", ".webp"]);

export type MediaRef = {
  r2Url?: string | null;
  mediaId?: string | null;
};

export function resolveMediaUrl(ref: MediaRef) {
  if (ref.r2Url) return ref.r2Url;
  if (ref.mediaId) return `/assets/${ref.mediaId}`;
  return null;
}

export function fileExtension(fileName: string) {
  const match = fileName.toLowerCase().match(/\.[a-z0-9]+$/);
  return match?.[0] ?? "";
}

export function allowedMimeTypes(scope: UploadScope) {
  if (scope === "welcomeBg") return ["image/jpeg", "image/png", "image/webp", "video/mp4"] as const;
  return ["image/jpeg", "image/png", "image/webp"] as const;
}

export function validateSelectedFile(options: {
  file: File;
  scope: UploadScope;
  maxImageBytes?: number;
  maxVideoBytes?: number;
}) {
  const mime = options.file.type || "application/octet-stream";
  const extension = fileExtension(options.file.name);
  const maxImageBytes = options.maxImageBytes ?? DEFAULT_MAX_IMAGE_BYTES;
  const maxVideoBytes = options.maxVideoBytes ?? DEFAULT_MAX_VIDEO_BYTES;

  if (mime === "video/mp4") {
    if (options.scope !== "welcomeBg") return "Video uploads are only allowed for the welcome background";
    if (extension !== ".mp4") return "Video uploads must use a .mp4 extension";
    if (options.file.size > maxVideoBytes) return "File exceeds the configured upload size limit";
    return null;
  }

  if (!IMAGE_TYPES.has(mime)) return "Unsupported file type";
  if (!IMAGE_EXTENSIONS.has(extension)) return "Image uploads must use .jpg, .jpeg, .png, or .webp";
  if (mime === "image/jpeg" && extension !== ".jpg" && extension !== ".jpeg") {
    return "JPEG uploads must use a .jpg or .jpeg extension";
  }
  if (mime === "image/png" && extension !== ".png") return "PNG uploads must use a .png extension";
  if (mime === "image/webp" && extension !== ".webp") return "WEBP uploads must use a .webp extension";
  if (options.file.size > maxImageBytes) return "File exceeds the configured upload size limit";
  return null;
}

export async function validateSelectedFileContent(file: File, scope: UploadScope) {
  const declared = validateSelectedFile({ file, scope });
  if (declared) return declared;

  const header = new Uint8Array(await file.slice(0, 16).arrayBuffer());
  const detected = detectFileKind(header);
  if (!detected) return "File content does not match an allowed image or video type";
  if (detected === "video/mp4" && scope !== "welcomeBg") return "Unsupported file type";
  if (detected !== (file.type || detected)) return "Declared MIME type does not match file content";
  return null;
}

function detectFileKind(bytes: Uint8Array) {
  if (bytes.length >= 3 && bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff) {
    return "image/jpeg";
  }
  if (bytes.length >= 8 && bytes[0] === 0x89 && bytes[1] === 0x50 && bytes[2] === 0x4e && bytes[3] === 0x47) {
    return "image/png";
  }
  if (
    bytes.length >= 12 &&
    String.fromCharCode(...bytes.slice(0, 4)) === "RIFF" &&
    String.fromCharCode(...bytes.slice(8, 12)) === "WEBP"
  ) {
    return "image/webp";
  }
  if (bytes.length >= 12 && String.fromCharCode(...bytes.slice(4, 8)) === "ftyp") {
    return "video/mp4";
  }
  return null;
}
