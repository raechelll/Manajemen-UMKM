import type { NextConfig } from "next";

const config: NextConfig = {
  // Send the configured favicon in the initial document head.
  htmlLimitedBots: /.*/,
};

export default config;
