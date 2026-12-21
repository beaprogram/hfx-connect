import type { NextConfig } from "next";

// When API_PROXY_TARGET is set (the public demo), the frontend forwards /api/v1/* to the backend.
// The browser then talks to one origin only, so the refresh cookie is first-party and works in
// browsers that block third-party cookies. Locally it stays unset and the browser calls the
// backend directly through NEXT_PUBLIC_API_BASE_URL, as before.
const apiProxyTarget = process.env.API_PROXY_TARGET?.replace(/\/+$/, "");

const nextConfig: NextConfig = {
  experimental: {
    // A sleeping free backend can take about a minute to start. The default proxy timeout of
    // 30 seconds would turn every cold start into an error, so wait up to two minutes instead.
    proxyTimeout: 120_000,
  },
  async rewrites() {
    if (!apiProxyTarget) {
      return [];
    }
    return [{ source: "/api/v1/:path*", destination: `${apiProxyTarget}/api/v1/:path*` }];
  },
};

export default nextConfig;
