import type { NextConfig } from "next";

const backendInternalUrl = (process.env.BACKEND_INTERNAL_URL || "http://127.0.0.1:3001").replace(/\/$/, "");

const nextConfig: NextConfig = {
  transpilePackages: ["@menulix/api-client", "@menulix/shared", "@menulix/types"],
  images: {
    unoptimized: true,
  },
  experimental: {
    proxyClientMaxBodySize: "45mb",
  },
  async rewrites() {
    return [
      {
        source: "/api/:path*",
        destination: `${backendInternalUrl}/api/:path*`,
      },
      {
        source: "/data/:path*",
        destination: `${backendInternalUrl}/data/:path*`,
      },
      {
        source: "/assets/:path*",
        destination: `${backendInternalUrl}/assets/:path*`,
      },
    ];
  },
};

export default nextConfig;
