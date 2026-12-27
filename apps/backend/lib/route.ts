import { jsonError } from "@/lib/http";

export function withApi<T extends unknown[]>(
  handler: (...args: T) => Promise<Response | undefined>,
) {
  return async (...args: T) => {
    try {
      const response = await handler(...args);
      return response ?? jsonError("Internal server error", 500);
    } catch (error) {
      console.error(error);
      return jsonError("Internal server error", 500);
    }
  };
}
