import { defineConfig } from "@playwright/test"

const baseURL = "http://localhost:4000"

export default defineConfig({
  testDir: ".",
  testMatch: "*.spec.js",
  workers: 1,
  forbidOnly: Boolean(process.env.CI),
  use: { baseURL, browserName: "chromium", trace: "retain-on-failure" },
  webServer: process.env.MANCALA_USE_RUNNING_SERVER === "1" ? undefined : {
    command: "mix assets.build && mix phx.server",
    cwd: "../..",
    url: baseURL,
    timeout: 120_000,
  },
})
