# Frontend architecture

Keep the existing App Router routes and backend contracts. Implement UI inside the current pages; do not add a second API layer.

The frontend lives in `apps/frontend` and talks to the backend through same-origin rewrites.

## Route map

| App | Route | Rendering |
| --- | --- | --- |
| Super admin login | `/super-admin/login` | Client form + `apiClient.auth.superAdminLogin` |
| Super admin dashboard | `/super-admin` | Client dashboard after session check |
| Restaurant admin | `/{slug}/admin-portal/[[...path]]` | Client app; slug must match the admin session |
| Welcome | `/{slug}` | Server Component fetch of restaurant + theme + platform |
| Menu | `/{slug}/menu` | Server Component bootstrap, client item loading |
| Feedback | `/{slug}/feedback` | Client form |

`proxy.ts` already blocks reserved first-path segments. It does not run on `/api`, `/data`, or `/assets`.

## Recommended folders

```
apps/frontend/
  app/
    super-admin/
    [slug]/
    [slug]/menu/
    [slug]/feedback/
    [slug]/admin-portal/
  hooks/
packages/api-client/
packages/types/
packages/shared/
```

`components/` does not exist yet. Add it when UI work is approved. A `packages/ui` workspace should be created only after reusable product components exist.

## Shared pieces

### API clients

Use one `createApiClient()` instance per runtime:

- Browser: default `apiClient` with `credentials: "include"` and relative `/api` paths
- Server Components: `createApiClient({ baseUrl: process.env.BACKEND_INTERNAL_URL ?? "http://127.0.0.1:3001" })`

Do not import Prisma, Sharp, or backend auth modules into client components.

### Types

Import from `@menulix/types` or `@menulix/api-client`. Do not generate frontend types from Prisma Client.

### Hooks

- `useApiRequest` for loading/error/cancel
- Later: `useAdminSession`, `useSuperAdminSession`, `useMenuLang`

### State

- Customer pages: server-fetched props plus local UI state (`lang`, selected section, cart is not in the backend)
- Admin portal: client state for the current menu tree, with refetch after writes
- Super admin: restaurant list and selected restaurant detail
- No global store is required for the first UI pass

### Layouts

- Root layout stays shared
- Add `app/[slug]/layout.tsx` later for customer chrome
- Add admin and super-admin layouts for authenticated shells

## Data loading

Customer pages should fetch on the server:

- Welcome: `getRestaurant`, `getPlatformSettings`
- Menu: `getMenuBootstrap`, then `getMenuItems` per category
- Feedback: restaurant branding for header/logo

Admin pages should check session on the client or with a server cookie forward, then load bootstrap.

Public backend caches are short. After admin saves, refetch.

## Auth handling

1. Login endpoints set cookies on the frontend origin through the rewrite proxy.
2. `check-session` gates dashboards.
3. `MenulixApiError.isSessionExpired` redirects to login.
4. `403 SESSION_RESTAURANT_MISMATCH` means the URL slug is not the logged-in restaurant.

## Media

Admin forms should use the workflow in [MEDIA_WORKFLOW.md](./MEDIA_WORKFLOW.md). Customer components should only consume resolved URLs.

## Suggested development order

1. Shared customer chrome, media helper, language switcher
2. Welcome page
3. Menu page and item details / advanced options
4. Feedback page and analytics beacons
5. Restaurant admin login and bootstrap shell
6. Menu CRUD, sorting, visibility
7. Branding, theme, UI settings, uploads
8. Super admin login, restaurant list, create/delete, admin PINs, platform footer

## Out of scope until approved

- Building the actual pages
- Changing backend routes or schema
- Adding a new state library unless the UI later needs it
