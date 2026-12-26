"use client";

import { useCallback, useRef, useState } from "react";
import { isAbortError, isMenulixApiError, MenulixApiError } from "@menulix/api-client";

export type RequestStatus = "idle" | "loading" | "success" | "error";

export function useApiRequest<TArgs extends unknown[], TResult>(
  fn: (signal: AbortSignal, ...args: TArgs) => Promise<TResult>,
) {
  const [status, setStatus] = useState<RequestStatus>("idle");
  const [data, setData] = useState<TResult | null>(null);
  const [error, setError] = useState<MenulixApiError | Error | null>(null);
  const abortRef = useRef<AbortController | null>(null);

  const cancel = useCallback(() => {
    abortRef.current?.abort();
    abortRef.current = null;
  }, []);

  const run = useCallback(
    async (...args: TArgs) => {
      cancel();
      const controller = new AbortController();
      abortRef.current = controller;
      setStatus("loading");
      setError(null);
      try {
        const result = await fn(controller.signal, ...args);
        if (controller.signal.aborted) return null;
        setData(result);
        setStatus("success");
        return result;
      } catch (caught) {
        if (isAbortError(caught) || controller.signal.aborted) {
          setStatus("idle");
          return null;
        }
        const nextError = isMenulixApiError(caught)
          ? caught
          : caught instanceof Error
            ? caught
            : new Error("Request failed");
        setError(nextError);
        setStatus("error");
        throw nextError;
      }
    },
    [cancel, fn],
  );

  return {
    status,
    data,
    error,
    isLoading: status === "loading",
    run,
    cancel,
  };
}
