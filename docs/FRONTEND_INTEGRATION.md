# Frontend integration

This document is the entry point for building the Menulix frontend against the existing backend. The backend contracts, schema, and routes stay unchanged.

Related documents:

- [API_REFERENCE.md](./API_REFERENCE.md) — every existing endpoint
- [MEDIA_WORKFLOW.md](./MEDIA_WORKFLOW.md) — upload, save, replace, delete
- [CUSTOMIZATION_OPTIONS.md](./CUSTOMIZATION_OPTIONS.md) — supported look-and-feel settings
- [FRONTEND_ARCHITECTURE.md](./FRONTEND_ARCHITECTURE.md) — recommended App Router structure
- [ENVIRONMENT.md](./ENVIRONMENT.md) — frontend and backend env split
- [SECURITY.md](./SECURITY.md) — cookies and the same-origin proxy

The older [API.md](./API.md) remains a short backend index. Prefer `docs/API_REFERENCE.md` for frontend work.

## What the frontend can use today

| Surface | Route the UI will own | Primary APIs |
| --- | --- | --- |
| Customer welcome | `/{slug}` | `GET /api/restaurant/{slug}`, `GET /data/restaurant?slug=`, `POST /api/analytics/view` |
| Customer menu | `/{slug}/menu?lang=ku\|en\|ar` | `GET /api/{slug}/public/menu-bootstrap`, `GET /data/menu?slug=`, `GET /api/{slug}/public/menu-items` |
| Customer feedback | `/{slug}/feedback` | `POST /api/feedback`, `POST /api/analytics/view` |
| Restaurant admin | `/{slug}/admin-portal/...` | `/api/admin/*`, `/api/{slug}/admin/*` |
| Super admin | `/super-admin`, `/super-admin/login` | `/api/super-admin/*` |

Placeholder pages already exist for these routes. Do not change the route map when implementing the UI.

During development, open the frontend at `http://localhost:3000`. Keep using the same browser-facing paths. The frontend rewrites them to the backend.

## Shared frontend modules

```ts
import { apiClient, resolveMediaUrl, MenulixApiError } from "@menulix/api-client";
import { useApiRequest } from "@/hooks/use-api-request";
```

- `@menulix/types` — response and request contracts
- `@menulix/api-client` — typed `fetch` client, media helpers, and standardized API errors
- `apps/frontend/hooks/use-api-request.ts` — loading, error, and cancellation state

## Authentication

Sessions are `httpOnly` cookies:

- Restaurant admin: `admin_session`
- Super admin: `super_admin_session`

The browser client uses `credentials: "include"`. Do not read or store session cookies in JavaScript.

On `401` with `SESSION_EXPIRED` or `Unauthorized`, send the user back to the matching login page.

Admin PIN: exactly 4 digits. Super admin password is compared to `SUPER_ADMIN_PASSWORD`. Both logins are rate limited to 5 attempts per 15 minutes per IP.

## Public media URL rule

1. Use `*R2Url` when present
2. Else use `/assets/{mediaId}`
3. Else use `null`

`resolveMediaUrl()` implements this rule.

## Languages

Public menu names exist in Kurdish (`Ku`), English (`En`), and Arabic (`Ar`). `lang` is a frontend concern and defaults to `en`. The backend does not take a `lang` query parameter.

## Caching

Public JSON is cached by the backend for about 30 seconds, except `/data/restaurant` which is about 300 seconds. After admin writes, refetch the affected public endpoints.

## Next step

Wait for approval before implementing the actual frontend pages.
