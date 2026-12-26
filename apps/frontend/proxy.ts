import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";
import { RESERVED_SLUGS } from "@menulix/shared";

export function proxy(request: NextRequest) {
  const { pathname } = request.nextUrl;
  const first = pathname.split("/").filter(Boolean)[0];
  if (!first) return NextResponse.next();

  if (RESERVED_SLUGS.has(first) && first !== "api" && first !== "assets" && first !== "data" && first !== "_next" && first !== "super-admin") {
    return new NextResponse("Not Found", { status: 404 });
  }

  return NextResponse.next();
}

export const config = {
  matcher: ["/((?!_next/static|_next/image|favicon.ico|api/|data/|assets/).*)"],
};
