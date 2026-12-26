# API reference

This reference is generated from the current route handlers. JSON errors use `{ "error": string }`. Successful JSON uses `Cache-Control: no-store` unless a public cache is noted.

Common status codes:

| Status | Meaning |
| --- | --- |
| 400 | Validation failed or invalid JSON/form body |
| 401 | Missing/expired session, or invalid login |
| 403 | Authenticated but wrong restaurant or foreign R2 object |
| 404 | Resource, restaurant, or reserved slug not found |
| 409 | Duplicate restaurant slug |
| 429 | Login or upload rate limit |
| 500 | Unexpected server or storage failure |

Reserved slugs: `super-admin`, `admin`, `api`, `auth`, `login`, `favicon.ico`, `robots.txt`, `sitemap.xml`, `assets`, `data`, `_next`.

---

## Super admin

### POST `/api/super-admin/login`

- Auth: none
- Body: `{ "pin": string }` compared to `SUPER_ADMIN_PASSWORD`
- Success: `200 { "ok": true }` and sets `super_admin_session`
- Errors: `400 Invalid JSON body`, `401 Invalid PIN`, `429 Too many login attempts. Try again later.`, `500 Super admin password is not configured`

```bash
curl -i -c cookies.txt -X POST /api/super-admin/login \
  -H "Content-Type: application/json" \
  -d "{\"pin\":\"YOUR_SUPER_ADMIN_PASSWORD\"}"
```

### GET `/api/super-admin/check-session`

- Auth: `super_admin_session`
- Success: `200 { "authenticated": true }`
- Errors: `401 SESSION_EXPIRED`

### POST `/api/super-admin/logout`

- Auth: none
- Success: `200 { "ok": true }` and clears `super_admin_session`

### GET `/api/super-admin/restaurants`

- Auth: `super_admin_session`
- Success: `200 { restaurants: SuperAdminRestaurant[] }`
- Each restaurant includes branding fields plus `createdAt`, `adminCount`, `itemCount`, `feedbackCount`
- Errors: `401 Unauthorized`

### POST `/api/super-admin/restaurants`

- Auth: `super_admin_session`
- Body: `{ slug, nameEn, nameKu?, nameAr? }`
- Validation: slug 2–50 chars, `[a-z0-9-]`, no leading/trailing/consecutive hyphens, not reserved; `nameEn` required
- Success: `201 { restaurant, uiSettings, theme }`
- Creates default UI settings and theme `appBg: "#FFFFFF"`
- Errors: `400` slug/name errors, `409 Slug already exists`

### DELETE `/api/super-admin/restaurants/{slug}`

- Auth: `super_admin_session`
- Success: `200 { "ok": true }`
- Deletes the restaurant and cascaded rows, then R2 objects under `restaurants/{id}/`
- Errors: `401`, `404 Not found`

### GET `/api/super-admin/admins?restaurantId=`

- Auth: `super_admin_session`
- Success: `200 { admins }` without PIN hashes
- Errors: `400 restaurantId is required`, `401`

### POST `/api/super-admin/admins`

- Auth: `super_admin_session`
- Body: `{ restaurantId, pin, displayName? }`
- Validation: `pin` exactly 4 digits
- Success: `201 { admin }`
- Errors: `400`, `401`, `404 Restaurant not found`

### PUT `/api/super-admin/admins`

- Auth: `super_admin_session`
- Body: `{ adminId, newPin }`
- Success: `200 { admin }`
- Errors: `400`, `401`, `404`

### DELETE `/api/super-admin/admins`

- Auth: `super_admin_session`
- Body: `{ adminId }`
- Success: `200 { "ok": true }`
- Errors: `400 Cannot delete the last active admin`, `404`

### GET `/api/super-admin/platform-settings`

- Auth: `super_admin_session`
- Success: `200 { footerLogoR2Key, footerLogoR2Url }`

### PUT `/api/super-admin/platform-settings`

- Auth: `super_admin_session`
- Body: `{ footerLogoR2Key?, footerLogoR2Url? }`
- The object must exist in R2 under `platform/footer-logo/`
- Success: `200 { footerLogoR2Key, footerLogoR2Url }`
- Errors: `400`, `401`, `403`, `500 Unable to save platform settings`

---

## Restaurant admin authentication

### POST `/api/admin/login`

- Auth: none
- Body: `{ pin, slug }`
- Validation: `pin` exactly 4 digits; `slug` required
- Success: `200 { ok, restaurantId, restaurantSlug, adminUserId }` and sets `admin_session`
- Errors: `400`, `401 Invalid PIN or restaurant`, `429`

### GET `/api/admin/check-session`

- Auth: `admin_session`
- Success: `200 { authenticated, restaurantId, restaurantSlug, adminUserId }`
- Errors: `401 SESSION_EXPIRED`

### POST `/api/admin/logout`

- Auth: none
- Success: `200 { "ok": true }` and clears `admin_session`

### GET `/api/{slug}/admin/bootstrap`

- Auth: `admin_session`; URL slug must match the session restaurant
- Success: `200 { restaurant, uiSettings, settings, theme, menuStructure }`
- `menuStructure` includes inactive rows
- Errors: `401`, `403 SESSION_RESTAURANT_MISMATCH`

---

## Restaurant management

### GET `/api/admin/settings`

- Auth: `admin_session`
- Success: `200 { settings: RestaurantBranding }`

### PUT `/api/admin/settings`

- Auth: `admin_session`
- Body may include:
  - `nameKu`, `nameEn`, `nameAr`, `welcomeOverlayColor` — non-empty strings
  - `welcomeTextEn`, `googleMapsUrl`, `phoneNumber`, `instagramUrl`, `snapchatUrl`, `tiktokUrl`
  - `welcomeOverlayOpacity` 0–1
  - `serviceChargePercent` >= 0
  - `logoR2Key`/`logoR2Url`, `footerLogoR2Key`/`footerLogoR2Url`, `welcomeBgR2Key`/`welcomeBgR2Url`
  - `welcomeBgMimeType`
  - `logoMediaId`, `footerLogoMediaId`, `welcomeBackgroundMediaId`
- R2 refs must belong to the current restaurant and exist in R2
- Success: `200 { settings }`
- Errors: `400`, `401`, `403`, `500 Unable to save restaurant settings`

### GET `/api/admin/feedback`

- Auth: `admin_session`
- Success: `200 { feedback: FeedbackEntry[] }` newest first

### GET `/api/admin/statistics`

- Auth: `admin_session`
- Success:

```json
{
  "linkOpens": 0,
  "menuOpens": 0,
  "feedbackOpens": 0,
  "funnel": { "welcome": 0, "menu": 0, "feedback": 0 },
  "dailyOpens": [{ "day": "2026-12-26", "count": 1 }],
  "feedbackAverages": { "count": 0, "staffRating": null, "serviceRating": null, "hygieneRating": null },
  "menuCounts": { "sections": 0, "categories": 0, "items": 0, "activeItems": 0 }
}
```

### GET `/api/admin/menu`

- Auth: `admin_session`
- Success: `200 { sections }` full tree including inactive rows

---

## Menu sections

### POST `/api/admin/sections`

- Auth: `admin_session`
- Body: `{ nameKu, nameEn, nameAr?, sortOrder?, isActive? }`
- Success: `201 { section, translationWarning }`
- Errors: `400 nameKu and nameEn are required`

### PATCH `/api/admin/sections/{id}`

- Auth: `admin_session`
- Body: any of `nameKu`, `nameEn`, `nameAr`, `sortOrder`, `isActive`
- Success: `200 { section, translationWarning }`
- Errors: `404 Not found`

### DELETE `/api/admin/sections/{id}`

- Auth: `admin_session`
- Success: `200 { "ok": true }`
- Cascades categories and items

### POST `/api/admin/sections/reorder`

- Auth: `admin_session`
- Body: `{ items: [{ id, sortOrder }] }`
- Success: `200 { "ok": true }`
- Errors: `400 items is required`, `404 One or more sections were not found`

---

## Categories

### POST `/api/admin/categories`

- Auth: `admin_session`
- Body: `{ sectionId, nameKu, nameEn, nameAr?, sortOrder?, isActive?, imageMediaId?, imageR2Key?, imageR2Url? }`
- Success: `201 { category, translationWarning }`
- Errors: `400`, `403` foreign media/R2, `404 Section not found`

### PATCH `/api/admin/categories/{id}`

- Auth: `admin_session`
- Body: any of `sectionId`, names, `sortOrder`, `isActive`, image fields
- Success: `200 { category, translationWarning }`
- Replacing or clearing `imageR2Key` deletes the previous R2 object after a successful save

### DELETE `/api/admin/categories/{id}`

- Auth: `admin_session`
- Success: `200 { "ok": true }`
- Deletes the category R2 image after the row is removed

### POST `/api/admin/categories/reorder`

- Auth: `admin_session`
- Body: `{ items: [{ id, sortOrder }] }`
- Success: `200 { "ok": true }`

---

## Menu items

### POST `/api/admin/items`

- Auth: `admin_session`
- Body: `{ categoryId, nameKu, nameEn, price, nameAr?, descriptionKu?, descriptionEn?, descriptionAr?, sortOrder?, isActive?, imageMediaId?, imageR2Key?, imageR2Url? }`
- Validation: `price >= 0`
- Success: `201 { item, translationWarning }`
- Errors: `400`, `404 Category not found`

### PATCH `/api/admin/items/{id}`

- Auth: `admin_session`
- Body: any of category, names, descriptions, price, sort, visibility, image fields
- Success: `200 { item, translationWarning }`

### DELETE `/api/admin/items/{id}`

- Auth: `admin_session`
- Success: `200 { "ok": true }`
- Deletes the item R2 image after the row is removed

### POST `/api/admin/items/reorder`

- Auth: `admin_session`
- Body: `{ items: [{ id, sortOrder }] }`

### Advanced options

All require `admin_session`. Groups, options, and levels require `nameKu`, `nameEn`, and `nameAr` on create.

| Method | Path | Body / result |
| --- | --- | --- |
| GET | `/api/admin/items/{id}/advanced-options` | `{ itemId, groups, levels }` including inactive |
| POST | `/api/admin/items/{id}/advanced-options/groups` | `{ nameKu, nameEn, nameAr, selectionMode? }` → `201 { group }` |
| POST | `/api/admin/items/{id}/advanced-options/levels` | `{ nameKu, nameEn, nameAr, value }` value 1–5 → `201 { level }` |
| PATCH/DELETE | `/api/admin/advanced-option-groups/{groupId}` | update or `{ ok: true }` |
| POST | `/api/admin/advanced-option-groups/{groupId}/options` | `{ nameKu, nameEn, nameAr, priceAdjustment? }` → `201 { option }` |
| POST | `/api/admin/advanced-option-groups/reorder` | `{ items: [{ id, sortOrder }] }` |
| PATCH/DELETE | `/api/admin/advanced-options/{optionId}` | update or `{ ok: true }` |
| POST | `/api/admin/advanced-options/reorder` | `{ items: [{ id, sortOrder }] }` |
| PATCH/DELETE | `/api/admin/item-levels/{levelId}` | update or `{ ok: true }` |

`selectionMode` is `single` or `multiple`.

---

## Media uploads

### POST `/api/r2/upload`

- Auth: `admin_session`, except `platformFooterLogo` which requires `super_admin_session`
- Multipart: `file`, `scope`, optional `restaurantId`, optional `itemId`
- Scopes: `logo`, `footerLogo`, `welcomeBg`, `menuBg`, `itemImage`, `categoryImage`, `platformFooterLogo`
- Allowed: jpeg/png/webp; `welcomeBg` also mp4
- Validates extension, declared MIME, magic bytes, and size
- Images are optimized with Sharp
- Success: `200 { key, publicUrl, contentType, originalSize, optimizedSize }`
- Does not write the database
- Errors: `400`, `401`, `403 SESSION_RESTAURANT_MISMATCH`, `429`, `500`

### POST `/api/r2/presign`

- Auth: same as direct upload
- Body: `{ scope, fileName, contentType, restaurantId?, itemId? }`
- Validates declared MIME and extension only
- Success: `200 { uploadUrl, key, publicUrl }`
- Client then `PUT`s the file to `uploadUrl` with the same `Content-Type`
- Database save later verifies the stored object

### POST `/api/media/upload`

- Auth: `admin_session`
- Multipart: `file`, optional `scope` (`welcomeBg` or default image)
- Stores optimized bytes in legacy `Media`
- Success: `201 { id, mimeType, size }`

### GET `/assets/{mediaId}`

- Auth: none
- Returns stored bytes; supports `Range` requests
- Errors: `404`, `416`

### GET `/api/media/{mediaId}`

- Auth: none
- Returns stored bytes without range support
- Errors: `404`

---

## Branding

### GET `/api/admin/branding`

- Auth: `admin_session`
- Success: `200 { brandColors }`

### PUT `/api/admin/branding`

- Auth: `admin_session`
- Body: `{ brandColors }` — any JSON value, or `null`
- Success: `200 { brandColors }`

Restaurant logos, footer logos, welcome media, overlay, and contact links are saved through `PUT /api/admin/settings`.

---

## Themes

### GET `/api/admin/theme`

### GET `/api/{slug}/admin/theme`

- Auth: `admin_session`
- Success: `200 { theme }`

### PUT `/api/admin/theme`

### PUT `/api/{slug}/admin/theme`

- Auth: `admin_session`
- Body may include `appBg`, menu background R2 fields, and color fields listed in [CUSTOMIZATION_OPTIONS.md](./CUSTOMIZATION_OPTIONS.md)
- Success: `200 { theme }`
- Errors: `400 appBg must be a string`, `500 Unable to save theme`

### GET `/api/theme?slug=`

### GET `/data/theme?slug=`

- Auth: none
- Success: `200 { theme }`
- Missing or reserved slug returns the default theme, not 404
- Public cache ~30s

---

## UI settings

### GET `/api/admin/ui-settings`

- Auth: `admin_session`
- Success: `200 { uiSettings }`

### PUT `/api/admin/ui-settings`

- Auth: `admin_session`
- Body: size fields 1–200 and/or `currency` `IQD` \| `USD`
- Success: `200 { uiSettings }`

### GET `/api/ui-settings?slug=` or `?restaurantId=`

- Auth: none
- Success: UI settings plus `serviceChargePercent`, `headerFooterBgColor`, `glassTintColor`
- Errors: `400 slug or restaurantId is required`, `404`

### GET `/api/admin/template`

- Auth: `admin_session`
- Success: `200 { menuTemplateId }`

### PUT `/api/admin/template`

- Auth: `admin_session`
- Body: `{ menuTemplateId: "classic" | "luxury-editorial" }`
- Success: `200 { menuTemplateId }`

---

## Platform settings

### GET `/api/platform-settings`

- Auth: none
- Success: `200 { footerLogoR2Key, footerLogoR2Url }`
- Public cache ~30s

Super admin write access is documented under Super admin.

---

## Public welcome page

### GET `/api/restaurant/{slug}`

- Auth: none
- Success: `200` restaurant branding plus `media`, `theme`, `uiSettings`
- Public cache ~300s
- Errors: `404`

### GET `/data/restaurant?slug=`

- Auth: none
- Same payload as `/api/restaurant/{slug}`
- Public cache ~300s
- Errors: `404`

Welcome also uses `GET /api/platform-settings` and `POST /api/analytics/view`.

---

## Public menu

### GET `/api/{slug}/public/menu-bootstrap`

- Auth: none
- Success: `200 { restaurant, theme, sections, uiSettings, platform }`
- `sections` contain active categories only and no items
- If the restaurant has no footer logo URL, `restaurant.footerLogoR2Url` falls back to the platform footer URL
- Public cache ~30s
- Errors: `404`

### GET `/data/menu?slug=`

- Auth: none
- Success: `200 { sections }` full active tree including items
- Public cache ~30s
- Errors: `404`

### GET `/api/{slug}/public/menu-items?categoryId=` or `?sectionId=`

- Auth: none
- Exactly one of `categoryId` or `sectionId`
- Success: `200 { items }` active items only, each with `hasAdvancedOptions` and optional `advancedOptions`
- Errors: `400 Provide exactly one of categoryId or sectionId`, `404`

### GET `/api/{slug}/public/items/{itemId}/advanced-options`

- Auth: none
- Success: `200 { itemId, groups, levels }` for an active item in an active category/section
- Errors: `404`

---

## Feedback

### POST `/api/feedback`

- Auth: none
- Body: `{ restaurantSlug, staffRating, serviceRating, hygieneRating, satisfactionEmoji?, phoneNumber?, tableNumber?, comment? }`
- Ratings must be integers 1–5
- Success: `201 { ok: true, id }`
- Errors: `400`, `404`

---

## Analytics

### POST `/api/analytics/view`

- Auth: none
- Body: `{ slug, page: "welcome" | "menu" | "feedback" }`
- Success: `200 { ok: true, count }`
- Increments the UTC day counter for that restaurant and page
- Errors: `400`, `404`

---

## Debug

### GET `/api/debug/db?key=`

- Disabled unless `DEBUG_KEY` is set
- Production also requires `DEBUG_ALLOW_PRODUCTION=true`
- Not part of the frontend contract

---

## Example public bootstrap response

```json
{
  "restaurant": {
    "id": "rest_123",
    "slug": "demo-cafe",
    "nameEn": "Demo Cafe",
    "logoR2Url": "https://cdn.example/restaurants/rest_123/logo/....jpg",
    "menuTemplateId": "classic"
  },
  "theme": { "appBg": "#FFFFFF", "menuBackgroundR2Url": null },
  "sections": [
    {
      "id": "sec_1",
      "nameEn": "Mains",
      "categories": [{ "id": "cat_1", "nameEn": "Burgers", "imageR2Url": null }]
    }
  ],
  "uiSettings": { "currency": "IQD", "itemNameSize": 14 },
  "platform": { "footerLogoR2Key": null, "footerLogoR2Url": null }
}
```
