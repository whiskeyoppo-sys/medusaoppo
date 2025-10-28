import { defineConfig } from "@medusajs/utils"

export default defineConfig({
  projectConfig: {
    database_url: "sqlite://./medusa-db.sqlite",
    database_type: "sqlite",
    http: {
      jwtSecret: "supersecret",
      cookieSecret: "supersecret",
    },
  },
  admin: {
    backendUrl: "http://localhost:9000",
  },
})
