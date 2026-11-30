import { NextRequest, NextResponse } from "next/server";

export function proxy(request: NextRequest) {
  const loggedIn = Boolean(request.cookies.get("access_token")?.value);
  const origin = process.env.PUBLIC_APP_ORIGIN ?? request.url;
  if (request.nextUrl.pathname === "/login") {
    return loggedIn
      ? NextResponse.redirect(new URL("/dashboard", origin))
      : NextResponse.next();
  }
  if (!loggedIn) {
    const login = new URL("/login", origin);
    login.searchParams.set("next", request.nextUrl.pathname);
    return NextResponse.redirect(login);
  }
  return NextResponse.next();
}

export const config = {
  matcher: [
    "/dashboard/:path*",
    "/products/:path*",
    "/categories/:path*",
    "/units/:path*",
    "/suppliers/:path*",
    "/warehouses/:path*",
    "/customers/:path*",
    "/purchases/:path*",
    "/receipts/:path*",
    "/sales/:path*",
    "/inventory/:path*",
    "/users/:path*",
    "/roles/:path*",
    "/activity-logs/:path*",
    "/database/:path*",
    "/settings/:path*",
    "/profile/:path*",
    "/iot/:path*",
    "/analytics/:path*",
    "/reports/:path*",
    "/login",
  ],
};
