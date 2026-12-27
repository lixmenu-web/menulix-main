import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  transpilePackages: ["@menulix/shared"],
  serverExternalPackages: ["sharp", "@prisma/client", "bcryptjs"],
};

export default nextConfig;
