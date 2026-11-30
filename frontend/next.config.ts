import type { NextConfig } from "next";

const config: NextConfig = {
  // Send the configured favicon in the initial document head.
  htmlLimitedBots: /.*/,
  async rewrites() {
    if (process.env.NEXT_PUBLIC_API_URL !== "/api") return [];
    const backend = process.env.INTERNAL_API_URL ?? "http://backend:8000";
    return [{ source: "/api/:path*", destination: `${backend}/:path*` }];
  },
};

export default config;
