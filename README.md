# Menulix

Multi-tenant QR restaurant menu platform organized as an npm workspaces monorepo.

The backend keeps the existing Next.js API, Prisma, Neon, and Cloudflare R2 implementation. The frontend keeps the existing App Router placeholder pages and typed API client. Product UI is still not built in this phase.

## Applications and packages

| Workspace | Path | Responsibility |
| --- | --- | --- |
| `@menulix/backend` | `apps/backend` | API routes, auth, Prisma, R2, Sharp, rate limits, tenant isolation |
| `@menulix/frontend` | `apps/frontend` | Pages, layouts, static assets, hooks, same-origin API proxy |
| `@menulix/types` | `packages/types` | Frontend-safe TypeScript contracts |
| `@menulix/api-client` | `packages/api-client` | Typed API client, media helpers, standardized API errors |
| `@menulix/shared` | `packages/shared` | Environment-independent slug and language helpers |

`packages/ui` was not created because the project does not yet have reusable product UI components.

## Install

```bash
npm install
```

Copy the environment templates:

```bash
copy apps\backend\.env.example apps\backend\.env
copy apps\frontend\.env.example apps\frontend\.env
```

Fill backend secrets in `apps/backend/.env`. Keep `apps/frontend/.env` limited to `BACKEND_INTERNAL_URL`.

Do not run migrations automatically on startup. Apply schema changes only when you intend to:

```bash
npm run db:generate
npm run db:migrate:status
```

## Development

```bash
npm run dev
```

- Frontend: http://localhost:3000
- Backend: http://localhost:3001

Independent commands:

```bash
npm run dev:frontend
npm run dev:backend
npm run build
npm run build:frontend
npm run build:backend
npm run start:frontend
npm run start:backend
npm run test
npm run typecheck
```

Browser requests should go to the frontend origin. The frontend rewrites `/api/*`, `/data/*`, and `/assets/*` to the backend so session cookies remain same-origin.

## Documentation

- [docs/API.md](./docs/API.md) — short backend index
- [docs/API_REFERENCE.md](./docs/API_REFERENCE.md) — endpoint reference
- [docs/FRONTEND_INTEGRATION.md](./docs/FRONTEND_INTEGRATION.md) — frontend client usage
- [docs/FRONTEND_ARCHITECTURE.md](./docs/FRONTEND_ARCHITECTURE.md) — App Router structure
- [docs/MEDIA_WORKFLOW.md](./docs/MEDIA_WORKFLOW.md) — upload and public media URLs
- [docs/CUSTOMIZATION_OPTIONS.md](./docs/CUSTOMIZATION_OPTIONS.md) — supported look-and-feel settings
- [docs/ENVIRONMENT.md](./docs/ENVIRONMENT.md) — environment variable split
- [docs/SECURITY.md](./docs/SECURITY.md) — auth, cookies, tenant isolation
- [docs/DEPLOYMENT.md](./docs/DEPLOYMENT.md) — reverse-proxy requirements
- [docs/MONOREPO.md](./docs/MONOREPO.md) — workspace responsibilities
