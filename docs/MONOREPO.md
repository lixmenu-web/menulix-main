# Monorepo layout

```
menulix/
  apps/
    backend/     Next.js API on port 3001
    frontend/    Next.js pages on port 3000
  packages/
    types/
    api-client/
    shared/
  docs/
  scripts/
  package.json
```

## Backend

`apps/backend` owns every server-only concern:

- Existing `/api/*`, `/data/*`, and `/assets/*` route handlers
- Prisma schema, migrations, and client
- Neon PostgreSQL access
- Cloudflare R2 and Sharp image optimization
- Cookie sessions, authorization, and tenant isolation
- Upload validation, rate limiting, caching, and invalidation

The backend does not import frontend pages, hooks, or UI components.

## Frontend

`apps/frontend` owns browser-facing pages and assets:

- Super admin placeholders
- Restaurant slug routes for welcome, menu, feedback, and admin portal
- Public static files
- Frontend hooks and styles
- Same-origin rewrites to the backend

The frontend must not receive Prisma, R2 secrets, session secrets, or admin passwords.

## Shared packages

- `@menulix/types`: request and response contracts that are safe to import in the browser
- `@menulix/api-client`: `createApiClient`, media URL resolution, client-side file validation, `MenulixApiError`
- `@menulix/shared`: slug validation, reserved slugs, menu language helpers

Dependency direction:

```
frontend -> api-client -> types
frontend -> shared
backend  -> shared
```

No package imports an application. The backend does not import `@menulix/api-client`.
