import { withApi } from "@/lib/route";
import { requireSuperAdmin } from "@/lib/auth";
import { invalidatePlatformCaches } from "@/lib/cache";
import { jsonError, jsonOk, readJson } from "@/lib/http";
import { prisma } from "@/lib/prisma";
import { replaceR2Key } from "@/lib/r2";
import { verifyPlatformR2Ref } from "@/lib/r2-refs";
import { asOptionalString } from "@/lib/validate";

export const runtime = "nodejs";

async function GETHandler() {
  const auth = await requireSuperAdmin();
  if ("error" in auth) return auth.error;
  const settings = await prisma.platformSettings.upsert({
    where: { id: "platform-1" },
    update: {},
    create: { id: "platform-1" },
  });
  return jsonOk({
    footerLogoR2Key: settings.footerLogoR2Key,
    footerLogoR2Url: settings.footerLogoR2Url,
  });
}

async function PUTHandler(request: Request) {
  const auth = await requireSuperAdmin();
  if ("error" in auth) return auth.error;
  const body = await readJson<Record<string, unknown>>(request);
  if (!body) return jsonError("Invalid JSON body", 400);

  const current = await prisma.platformSettings.upsert({
    where: { id: "platform-1" },
    update: {},
    create: { id: "platform-1" },
  });

  const verified = await verifyPlatformR2Ref({
    key: asOptionalString(body.footerLogoR2Key) ?? null,
    url: asOptionalString(body.footerLogoR2Url) ?? null,
  });
  if ("error" in verified) return verified.error;

  try {
    const settings = await prisma.platformSettings.update({
      where: { id: "platform-1" },
      data: {
        footerLogoR2Key: verified.key,
        footerLogoR2Url: verified.url,
      },
    });
    await replaceR2Key(current.footerLogoR2Key, settings.footerLogoR2Key);
    invalidatePlatformCaches();
    return jsonOk({
      footerLogoR2Key: settings.footerLogoR2Key,
      footerLogoR2Url: settings.footerLogoR2Url,
    });
  } catch {
    return jsonError("Unable to save platform settings", 500);
  }
}

export const GET = withApi(GETHandler);
export const PUT = withApi(PUTHandler);
