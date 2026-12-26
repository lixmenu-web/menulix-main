import { NextResponse } from "next/server";

export const runtime = "nodejs";

export function jsonError(error: string, status: number) {
  return NextResponse.json({ error }, { status });
}

export function jsonOk(data: unknown, init?: { status?: number; cacheSeconds?: number }) {
  const headers = new Headers();
  if (init?.cacheSeconds != null) {
    headers.set(
      "Cache-Control",
      `public, max-age=${init.cacheSeconds}, stale-while-revalidate=${init.cacheSeconds}`,
    );
  } else {
    headers.set("Cache-Control", "no-store");
  }
  return NextResponse.json(data, { status: init?.status ?? 200, headers });
}

export async function readJson<T = Record<string, unknown>>(request: Request): Promise<T | null> {
  try {
    return (await request.json()) as T;
  } catch {
    return null;
  }
}

export function getClientIp(request: Request) {
  const forwarded = request.headers.get("x-forwarded-for");
  if (forwarded) {
    return forwarded.split(",")[0]?.trim() || "unknown";
  }
  return request.headers.get("x-real-ip") || "unknown";
}

export function isProduction() {
  return process.env.NODE_ENV === "production";
}
