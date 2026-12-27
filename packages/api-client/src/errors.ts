export class MenulixApiError extends Error {
  readonly status: number;
  readonly code: string;
  readonly body: unknown;

  constructor(message: string, status: number, body?: unknown) {
    super(message);
    this.name = "MenulixApiError";
    this.status = status;
    this.code = message;
    this.body = body ?? { error: message };
  }

  get isUnauthorized() {
    return this.status === 401;
  }

  get isForbidden() {
    return this.status === 403;
  }

  get isNotFound() {
    return this.status === 404;
  }

  get isRateLimited() {
    return this.status === 429;
  }

  get isSessionExpired() {
    return this.status === 401 && (this.code === "SESSION_EXPIRED" || this.code === "Unauthorized");
  }
}

export function isMenulixApiError(error: unknown): error is MenulixApiError {
  return error instanceof MenulixApiError;
}

export function isAbortError(error: unknown) {
  return error instanceof DOMException
    ? error.name === "AbortError"
    : error instanceof Error && error.name === "AbortError";
}
