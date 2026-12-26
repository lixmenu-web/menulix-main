import { createApiClient, isMenulixApiError } from "@menulix/api-client";

export function getServerApiClient() {
  return createApiClient({
    baseUrl: process.env.BACKEND_INTERNAL_URL || "http://127.0.0.1:3001",
    credentials: "omit",
  });
}

export function isNotFoundError(error: unknown) {
  return isMenulixApiError(error) && error.status === 404;
}
