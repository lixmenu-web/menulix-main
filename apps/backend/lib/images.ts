import sharp from "sharp";

const IMAGE_TYPES = new Set(["image/jpeg", "image/png", "image/webp"]);
const IMAGE_EXTENSIONS = new Set([".jpg", ".jpeg", ".png", ".webp"]);
const VIDEO_EXTENSIONS = new Set([".mp4"]);

export type DetectedFileKind = "image/jpeg" | "image/png" | "image/webp" | "video/mp4";

function envBytes(name: string, fallback: number) {
  const raw = process.env[name];
  const parsed = raw ? Number(raw) : NaN;
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback;
}

export function maxImageUploadBytes() {
  return envBytes("UPLOAD_MAX_IMAGE_BYTES", 8 * 1024 * 1024);
}

export function maxVideoUploadBytes() {
  return envBytes("UPLOAD_MAX_VIDEO_BYTES", 40 * 1024 * 1024);
}

export function maxUploadBytesFor(kind: DetectedFileKind) {
  return kind === "video/mp4" ? maxVideoUploadBytes() : maxImageUploadBytes();
}

export function fileExtension(fileName: string) {
  const match = fileName.toLowerCase().match(/\.[a-z0-9]+$/);
  return match?.[0] ?? "";
}

export function detectFileKind(buffer: Buffer): DetectedFileKind | null {
  if (buffer.length >= 3 && buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff) {
    return "image/jpeg";
  }
  if (
    buffer.length >= 8 &&
    buffer[0] === 0x89 &&
    buffer[1] === 0x50 &&
    buffer[2] === 0x4e &&
    buffer[3] === 0x47
  ) {
    return "image/png";
  }
  if (
    buffer.length >= 12 &&
    buffer.toString("ascii", 0, 4) === "RIFF" &&
    buffer.toString("ascii", 8, 12) === "WEBP"
  ) {
    return "image/webp";
  }
  if (buffer.length >= 12 && buffer.toString("ascii", 4, 8) === "ftyp") {
    return "video/mp4";
  }
  return null;
}

export function isAllowedUpload(mimeType: string, scope: string) {
  if (IMAGE_TYPES.has(mimeType)) return true;
  return scope === "welcomeBg" && mimeType === "video/mp4";
}

export function validateDeclaredUpload(fileName: string, mimeType: string, scope: string) {
  if (!isAllowedUpload(mimeType, scope)) {
    return "Unsupported file type";
  }
  const extension = fileExtension(fileName);
  if (mimeType === "video/mp4") {
    if (!VIDEO_EXTENSIONS.has(extension)) return "Video uploads must use a .mp4 extension";
    return null;
  }
  if (!IMAGE_EXTENSIONS.has(extension)) return "Image uploads must use .jpg, .jpeg, .png, or .webp";
  if (mimeType === "image/jpeg" && extension !== ".jpg" && extension !== ".jpeg") {
    return "JPEG uploads must use a .jpg or .jpeg extension";
  }
  if (mimeType === "image/png" && extension !== ".png") return "PNG uploads must use a .png extension";
  if (mimeType === "image/webp" && extension !== ".webp") return "WEBP uploads must use a .webp extension";
  return null;
}

export function validateFileContent(options: {
  buffer: Buffer;
  fileName: string;
  declaredMime: string;
  scope: string;
}): { error: string } | { kind: DetectedFileKind } {
  const declaredError = validateDeclaredUpload(options.fileName, options.declaredMime, options.scope);
  if (declaredError) return { error: declaredError };

  const detected = detectFileKind(options.buffer);
  if (!detected) return { error: "File content does not match an allowed image or video type" };
  if (!isAllowedUpload(detected, options.scope)) {
    return { error: "Unsupported file type" };
  }
  if (detected !== options.declaredMime) {
    return { error: "Declared MIME type does not match file content" };
  }
  if (options.buffer.length > maxUploadBytesFor(detected)) {
    return { error: "File exceeds the configured upload size limit" };
  }
  return { kind: detected };
}

export async function optimizeUpload(buffer: Buffer, mimeType: string) {
  if (mimeType === "video/mp4") {
    return { buffer, contentType: mimeType, optimizedSize: buffer.length };
  }

  const image = sharp(buffer, { failOn: "error" }).rotate();
  const metadata = await image.metadata();
  if (!metadata.format) {
    throw new Error("Unable to read image");
  }
  const width = metadata.width && metadata.width > 1920 ? 1920 : undefined;
  let pipeline = image.resize({ width, withoutEnlargement: true });

  if (mimeType === "image/png") {
    pipeline = pipeline.png({ compressionLevel: 8 });
    const out = await pipeline.toBuffer();
    return { buffer: out, contentType: "image/png", optimizedSize: out.length };
  }

  if (mimeType === "image/webp") {
    pipeline = pipeline.webp({ quality: 80 });
    const out = await pipeline.toBuffer();
    return { buffer: out, contentType: "image/webp", optimizedSize: out.length };
  }

  pipeline = pipeline.jpeg({ quality: 82, mozjpeg: true });
  const out = await pipeline.toBuffer();
  return { buffer: out, contentType: "image/jpeg", optimizedSize: out.length };
}
