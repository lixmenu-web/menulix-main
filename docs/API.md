# Menulix HTTP API

Frontend integration docs live in [`FRONTEND_INTEGRATION.md`](./FRONTEND_INTEGRATION.md) and [`API_REFERENCE.md`](./API_REFERENCE.md). This file remains the short backend index.

JSON errors use `{ "error": string }`.
Admin cookies are signed, `httpOnly`, `sameSite=lax`, `secure` in production, `maxAge=3600`.
Public JSON is cached about 30 seconds unless noted. Media is cached 1 year immutable.

Reserved restaurant slugs: `super-admin`, `admin`, `api`, `auth`, `login`, `favicon.ico`, `robots.txt`, `sitemap.xml`, `assets`, `data`, `_next`.

Image URL rule:

1. `*R2Url`
2. else `/assets/{mediaId}`
3. else `null`

---

## Auth

### POST `/api/admin/login`
- Auth: none
- Body: `{ pin, slug }` — `pin` must be exactly 4 digits
- Success: sets `admin_session` cookie `{ restaurantId, adminUserId, issuedAt }`
- Response: `{ ok, restaurantId, restaurantSlug, adminUserId }`
- Rate limit: 5 attempts / 15 minutes / IP

### POST `/api/admin/logout`
- Auth: none
- Response: `{ ok: true }` and clears `admin_session`

### GET `/api/admin/check-session`
- Auth: `admin_session`
- Response: `{ authenticated, restaurantId, restaurantSlug, adminUserId }`
- 401 `{ error: "SESSION_EXPIRED" }`

### POST `/api/super-admin/login`
- Auth: none
- Body: `{ pin }` compared to `SUPER_ADMIN_PASSWORD`
- Success: sets `super_admin_session=authenticated`
- Rate limit: 5 attempts / 15 minutes / IP

### GET `/api/super-admin/check-session`
- Auth: `super_admin_session`
- Response: `{ authenticated: true }` or 401 `SESSION_EXPIRED`

### POST `/api/super-admin/logout`
- Clears `super_admin_session`

Admin APIs call `requireAdminSession()`. If the restaurant was deleted, the session is rejected. If a URL slug is present, it must match the session restaurant or the API returns 403 `SESSION_RESTAURANT_MISMATCH`. Admin writes always use `session.restaurantId`.

---

## Public welcome / menu / feedback

### GET `/api/{slug}/public/menu-bootstrap`
- Auth: none
- 404 if restaurant missing
- Response: `{ restaurant, theme, sections, uiSettings, platform }`
- `sections` include active categories only, no items
- Cache ~30s

### GET `/api/{slug}/public/menu-items?categoryId=` **or** `?sectionId=`
- Auth: none
- Exactly one of `categoryId` or `sectionId`
- Response: `{ items }` with active items, `hasAdvancedOptions`, and optional `advancedOptions: { groups, levels }`

### GET `/api/{slug}/public/items/{itemId}/advanced-options`
- Auth: none
- Response: `{ itemId, groups, levels }` for an active owned item

### GET `/data/restaurant?slug=`
- Auth: none
- Branding payload including R2 fields and media metadata
- Cache ~300s

### GET `/data/menu?slug=`
- Auth: none
- Response: `{ sections }` full active tree

### GET `/data/theme?slug=`
### GET `/api/theme?slug=`
- Auth: none
- Theme payload; default theme if slug is missing

### GET `/api/ui-settings?slug=` or `?restaurantId=`
- Auth: none
- Typography, currency, `serviceChargePercent`, `headerFooterBgColor`, `glassTintColor`

### GET `/api/platform-settings`
- Auth: none
- `{ footerLogoR2Key, footerLogoR2Url }` from singleton `platform-1`

### GET `/api/restaurant/{slug}`
- Auth: none
- Branding by slug

### GET `/assets/{mediaId}`
### GET `/api/media/{mediaId}`
- Auth: none
- Serves `Media.bytes` with the stored MIME type
- `/assets` supports video Range requests

### POST `/api/feedback`
- Auth: none
- Body: `{ restaurantSlug, staffRating, serviceRating, hygieneRating, satisfactionEmoji?, phoneNumber?, tableNumber?, comment? }`
- Ratings are integers 1–5
- Response: `{ ok, id }`

### POST `/api/analytics/view`
- Auth: none
- Body: `{ slug, page: "welcome" | "menu" | "feedback" }`
- Upserts the UTC day `PageView` and increments `count`

Public menu APIs return only `isActive=true` rows, sorted by `sortOrder`. Missing/invalid menu `lang` is a frontend concern and defaults to `en`.

---

## Restaurant admin

All routes require `admin_session` and stay inside `session.restaurantId`.

### GET `/api/{slug}/admin/bootstrap`
- Creates default `UiSettings` / `Theme` if missing
- Response: `{ restaurant, uiSettings, settings, theme, menuStructure }`

### GET/PUT `/api/admin/settings`
- Restaurant names, overlay, contact links, welcome media, service charge, logos

### GET/PUT `/api/admin/branding`
- GET `{ brandColors }`
- PUT body `{ brandColors }`

### GET/PUT `/api/admin/theme`
### GET/PUT `/api/{slug}/admin/theme`
- Theme colors and menu background R2 fields

### GET/PUT `/api/admin/ui-settings`
- Typography sizes and `currency` (`IQD` | `USD`)

### GET/PUT `/api/admin/template`
- `{ menuTemplateId: "classic" | "luxury-editorial" }`

### GET `/api/admin/menu`
- Full tree including inactive rows

### GET `/api/admin/feedback`
- `{ feedback }` newest first

### GET `/api/admin/statistics`
- `linkOpens`, `menuOpens`, `feedbackOpens`, funnel, daily welcome opens, feedback averages, menu counts

### Menu CRUD
- `POST /api/admin/sections` `{ nameKu, nameEn, nameAr?, sortOrder?, isActive? }`
- `PATCH/DELETE /api/admin/sections/{id}`
- `POST /api/admin/sections/reorder` `{ items: [{ id, sortOrder }] }`
- `POST /api/admin/categories` same names plus `sectionId` and optional image fields
- `PATCH/DELETE /api/admin/categories/{id}`
- `POST /api/admin/categories/reorder`
- `POST /api/admin/items` names, descriptions, `price >= 0`, image fields, `categoryId`
- `PATCH/DELETE /api/admin/items/{id}`
- `POST /api/admin/items/reorder`

Arabic rules for sections/categories/items:

- If the admin types Arabic, it is saved and `*ArManual=true`
- If Arabic is empty, English is translated with Gemini when `GEMINI_API_KEY` exists
- If translation fails, English is saved into the Arabic field, manual=false, and `translationWarning` is returned

### Advanced options
- `GET /api/admin/items/{id}/advanced-options`
- `POST /api/admin/items/{id}/advanced-options/groups` `{ nameKu, nameEn, nameAr, selectionMode? }`
- `POST /api/admin/items/{id}/advanced-options/levels` `{ nameKu, nameEn, nameAr, value }` value 1–5
- `PATCH/DELETE /api/admin/advanced-option-groups/{groupId}`
- `POST /api/admin/advanced-option-groups/{groupId}/options` `{ nameKu, nameEn, nameAr, priceAdjustment? }`
- `POST /api/admin/advanced-option-groups/reorder`
- `PATCH/DELETE /api/admin/advanced-options/{optionId}`
- `POST /api/admin/advanced-options/reorder`
- `PATCH/DELETE /api/admin/item-levels/{levelId}`

Advanced options and levels require all 3 language names from the client.

Menu writes invalidate menu caches. Settings/theme/ui/template writes invalidate restaurant/theme/welcome/menu caches.

---

## Uploads

### POST `/api/r2/upload`
- Auth: restaurant admin, except `platformFooterLogo` which requires super admin
- Multipart: `file`, `scope`, `restaurantId`, optional `itemId`
- Scopes: `logo`, `footerLogo`, `welcomeBg`, `menuBg`, `itemImage`, `categoryImage`, `platformFooterLogo`
- Allowed: jpeg/png/webp; `welcomeBg` also mp4
- Validates extension, declared MIME type, file magic bytes, and size limits
- Images are optimized server-side
- Rate limited per IP
- Response: `{ key, publicUrl, contentType, originalSize, optimizedSize }`
- Does **not** write the database; save `key` + `url` on the owning row afterwards
- Saving a key/url later re-checks that the object exists, matches this restaurant prefix, and still has allowed content

R2 keys:

- `restaurants/{restaurantId}/{scope}/{itemId?}{timestamp}-{random}-{safeFileName}`
- `platform/footer-logo/{timestamp}-{random}-{filename}`

### POST `/api/r2/presign`
- Body: `{ scope, restaurantId?, itemId?, fileName, contentType }`
- Validates declared MIME type and extension before signing
- Response: `{ uploadUrl, key, publicUrl }`
- After the client PUTs the file, the later database save verifies the stored object

### POST `/api/media/upload`
- Auth: restaurant admin
- Multipart `file`
- Stores optimized bytes in `Media`
- Response: `{ id, mimeType, size }`

Restaurant delete removes the restaurant and cascaded children first, then deletes `restaurants/{id}/` objects.

---

## Super admin

All routes except login require `super_admin_session`.

### GET `/api/super-admin/restaurants`
- `{ restaurants }`

### POST `/api/super-admin/restaurants`
- Body: `{ slug, nameEn, nameKu?, nameAr? }`
- Validates slug and uniqueness
- Creates restaurant, default `UiSettings`, and `Theme` with `appBg: "#FFFFFF"`
- Does not create menu rows or an admin PIN

### DELETE `/api/super-admin/restaurants/{slug}`
- Deletes the restaurant, then R2 files under `restaurants/{id}/`

### GET `/api/super-admin/admins?restaurantId=`
- `{ admins }` without PIN hashes

### POST `/api/super-admin/admins`
- `{ restaurantId, pin }` — 4 digits, bcrypt hashed into `AdminUser`

### PUT `/api/super-admin/admins`
- `{ adminId, newPin }`

### DELETE `/api/super-admin/admins`
- `{ adminId }`
- Refuses deleting the last active admin

### GET/PUT `/api/super-admin/platform-settings`
- Singleton `platform-1` footer logo key/url

---

## Optional debug

### GET `/api/debug/db?key=`
- Disabled by default
- Enabled only when `DEBUG_KEY` is set
- In production it also requires `DEBUG_ALLOW_PRODUCTION=true`
- Header `x-debug-key` is also accepted
