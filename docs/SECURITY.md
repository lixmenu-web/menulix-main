# Security

The monorepo split preserves the existing backend protections.

## Sessions

- Restaurant admin cookie: `admin_session`
- Super admin cookie: `super_admin_session`
- Cookies are `httpOnly`, `SameSite=lax`, and `Secure` in production
- Session lifetime is one hour
- Browser JavaScript must not read session cookies

Login and logout continue to go through `/api/admin/*` and `/api/super-admin/*`.

## Same-origin proxy

The browser talks only to the frontend origin. Next.js rewrites forward `/api/*`, `/data/*`, and `/assets/*` to `BACKEND_INTERNAL_URL`.

This keeps cookies first-party. Do not point the browser API client at a second origin unless you also configure explicit trusted origins and credentialed CORS. Unrestricted credentialed CORS is not allowed.

## Tenant isolation

Restaurant admin sessions are bound to a restaurant id. Admin writes check that session restaurant against the target record. R2 keys are scoped as `restaurants/{restaurantId}/...`. Foreign object keys are rejected.

## Uploads

- Declared MIME type, extension, and magic bytes must match
- Images: JPEG, PNG, WEBP
- Welcome background may also be MP4
- Upload attempts are rate limited per client IP
- Frontend `proxy.ts` does not run on `/api/*`, so large upload bodies are not buffered or truncated by the page proxy

## Rate limiting and client IP

Login and upload limiters use `X-Forwarded-For` or `X-Real-IP`. In production, terminate TLS at a reverse proxy that sets these headers from the real client address. Do not trust client-supplied forwarded headers from the public internet without that proxy.

## Secrets

Database URLs, R2 secrets, `SESSION_SECRET`, `SUPER_ADMIN_PASSWORD`, `GEMINI_API_KEY`, and `DEBUG_KEY` belong only in `apps/backend/.env`.
