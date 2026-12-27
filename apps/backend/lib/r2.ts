import {
  DeleteObjectCommand,
  DeleteObjectsCommand,
  GetObjectCommand,
  HeadObjectCommand,
  ListObjectsV2Command,
  PutObjectCommand,
  S3Client,
} from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";

function trimEnv(value: string | undefined) {
  return value?.trim() || "";
}

export function getR2PublicBaseUrl() {
  return trimEnv(process.env.R2_PUBLIC_BASE_URL) || trimEnv(process.env.R2_PUBLIC_URL);
}

export function getR2Endpoint() {
  const explicit = trimEnv(process.env.R2_ENDPOINT);
  if (explicit) return explicit;
  const accountId = trimEnv(process.env.R2_ACCOUNT_ID);
  return accountId ? `https://${accountId}.r2.cloudflarestorage.com` : "";
}

export function r2Configured() {
  return Boolean(
    getR2Endpoint() &&
      trimEnv(process.env.R2_ACCESS_KEY_ID) &&
      trimEnv(process.env.R2_SECRET_ACCESS_KEY) &&
      trimEnv(process.env.R2_BUCKET_NAME) &&
      getR2PublicBaseUrl(),
  );
}

function getClient() {
  if (!r2Configured()) {
    throw new Error("R2 is not configured");
  }
  return new S3Client({
    region: "auto",
    endpoint: getR2Endpoint(),
    credentials: {
      accessKeyId: process.env.R2_ACCESS_KEY_ID as string,
      secretAccessKey: process.env.R2_SECRET_ACCESS_KEY as string,
    },
  });
}

export function publicUrlForKey(key: string) {
  const base = getR2PublicBaseUrl().replace(/\/$/, "");
  return `${base}/${key}`;
}

export function keyFromPublicUrl(url: string) {
  const base = getR2PublicBaseUrl().replace(/\/$/, "");
  if (!base || !url.startsWith(`${base}/`)) return null;
  return url.slice(base.length + 1);
}

export function safeFileName(name: string) {
  return name.replace(/[^a-zA-Z0-9._-]/g, "_").slice(0, 80) || "file";
}

export function restaurantObjectKey(
  restaurantId: string,
  scope: string,
  fileName: string,
  itemId?: string,
) {
  const stamp = Date.now();
  const random = Math.random().toString(36).slice(2, 10);
  const safe = safeFileName(fileName);
  const itemPart = itemId ? `${itemId}` : "";
  return `restaurants/${restaurantId}/${scope}/${itemPart}${stamp}-${random}-${safe}`;
}

export function platformFooterKey(fileName: string) {
  const stamp = Date.now();
  const random = Math.random().toString(36).slice(2, 10);
  return `platform/footer-logo/${stamp}-${random}-${safeFileName(fileName)}`;
}

export function isRestaurantOwnedKey(key: string, restaurantId: string) {
  return key.startsWith(`restaurants/${restaurantId}/`) && !key.includes("..");
}

export function isPlatformFooterKey(key: string) {
  return key.startsWith("platform/footer-logo/") && !key.includes("..");
}

export async function putR2Object(key: string, body: Buffer, contentType: string) {
  const client = getClient();
  await client.send(
    new PutObjectCommand({
      Bucket: process.env.R2_BUCKET_NAME,
      Key: key,
      Body: body,
      ContentType: contentType,
    }),
  );
  return { key, publicUrl: publicUrlForKey(key) };
}

export async function presignR2Put(key: string, contentType: string) {
  const client = getClient();
  const command = new PutObjectCommand({
    Bucket: process.env.R2_BUCKET_NAME,
    Key: key,
    ContentType: contentType,
  });
  const uploadUrl = await getSignedUrl(client, command, { expiresIn: 60 * 5 });
  return { uploadUrl, key, publicUrl: publicUrlForKey(key) };
}

export async function headR2Object(key: string) {
  const client = getClient();
  return client.send(
    new HeadObjectCommand({
      Bucket: process.env.R2_BUCKET_NAME,
      Key: key,
    }),
  );
}

export async function readR2ObjectPrefix(key: string, bytes = 64) {
  const client = getClient();
  const result = await client.send(
    new GetObjectCommand({
      Bucket: process.env.R2_BUCKET_NAME,
      Key: key,
      Range: `bytes=0-${Math.max(bytes - 1, 0)}`,
    }),
  );
  const body = result.Body;
  if (!body) return Buffer.alloc(0);
  return Buffer.from(await body.transformToByteArray());
}

export async function deleteR2Key(key: string | null | undefined) {
  if (!key || !r2Configured()) return;
  const client = getClient();
  await client.send(
    new DeleteObjectCommand({
      Bucket: process.env.R2_BUCKET_NAME,
      Key: key,
    }),
  );
}

export async function deleteR2Prefix(prefix: string) {
  if (!r2Configured()) return;
  const client = getClient();
  let continuationToken: string | undefined;
  do {
    const listed = await client.send(
      new ListObjectsV2Command({
        Bucket: process.env.R2_BUCKET_NAME,
        Prefix: prefix,
        ContinuationToken: continuationToken,
      }),
    );
    const objects = (listed.Contents ?? [])
      .map((item) => item.Key)
      .filter((key): key is string => Boolean(key))
      .map((Key) => ({ Key }));
    if (objects.length) {
      await client.send(
        new DeleteObjectsCommand({
          Bucket: process.env.R2_BUCKET_NAME,
          Delete: { Objects: objects },
        }),
      );
    }
    continuationToken = listed.IsTruncated ? listed.NextContinuationToken : undefined;
  } while (continuationToken);
}

export async function replaceR2Key(previousKey: string | null | undefined, nextKey: string | null | undefined) {
  if (previousKey && previousKey !== nextKey) {
    try {
      await deleteR2Key(previousKey);
    } catch (error) {
      console.error("Failed to delete replaced R2 object", error);
    }
  }
}
