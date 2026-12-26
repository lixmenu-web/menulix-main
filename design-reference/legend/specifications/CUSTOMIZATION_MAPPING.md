# Customization Mapping

Legend configuration fields mapped to the current Menulix backend. No backend, schema, or API changes were made.

Status key:

- Fully supported: field exists and public APIs already return it.
- Requires frontend implementation: data exists; the customer website still needs to render it.
- Requires backend changes: API contract is missing or incomplete for the original UI.
- Requires database changes: schema field does not exist.
- Unsupported: original UI used a value that Menulix does not store.

## Restaurant branding and welcome

| Original field | Default | Available values | Affected component | Visual effect | Menulix field | Menulix API | Status |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `nameKu/En/Ar` | required | strings | Luxury welcome/menu name; classic uses logo | Localized restaurant name | same | `GET /api/restaurant/{slug}`, `GET /api/{slug}/public/menu-bootstrap` | Fully supported |
| `logoR2Url` / `logoMediaId` | null | URL or media id | Welcome logo, classic header, luxury header | Brand mark | same | same + `/assets/{mediaId}` | Fully supported |
| `welcomeBgR2Url` / `welcomeBackgroundMediaId` | null | image or mp4 URL | Welcome background | Full-bleed media | same | same | Fully supported |
| `welcomeBgMimeType` | null | `image/*` or `video/mp4` | Welcome background | Chooses `<video>` vs `<img>` | same | same | Fully supported |
| `welcomeOverlayColor` | `#000000` | CSS color | Welcome overlay | Overlay tint | same | same | Fully supported |
| `welcomeOverlayOpacity` | `0.5` | 0–1 | Welcome overlay | Overlay strength | same | same | Fully supported |
| `welcomeTextEn` | null | English string | Classic welcome text; luxury tagline | Welcome copy | same | same | Fully supported |
| `googleMapsUrl` | null | URL | Welcome contact | Location link | same | same | Fully supported |
| `phoneNumber` | null | string | Welcome contact | Call link | same | same | Fully supported |
| `instagramUrl` / `snapchatUrl` / `tiktokUrl` | null | URL | Welcome social | Social links | same | same | Fully supported |
| `menuTemplateId` | `classic` | `classic`, `luxury-editorial` | Entire welcome and menu | Selects template | same | public restaurant payload; admin `PUT /api/admin/template` | Fully supported |
| `footerLogoR2Url` / platform footer | null | URL | Classic powered-by footer | Footer logo | restaurant + platform | menu-bootstrap copies platform footer when restaurant footer is empty | Fully supported |
| `serviceChargePercent` | `0` | number | Classic basket | Service charge line | same | restaurant + ui-settings | Fully supported |
| `brandColors` | null | JSON | Admin branding only in Legend | Not used by live customer pages | same | restaurant payload | Fully supported as stored data; unused by original customer UI |

## Theme

| Original field | Default | Affected component | Visual effect | Menulix field | Menulix API | Status |
| --- | --- | --- | --- | --- | --- | --- |
| `theme.appBg` | Legend missing-theme `#000000`; classic menu CSS fallback `#400810` | Classic page background, auto colors, luxury background when theme is passed | Page color | `Theme.appBg` | `GET /api/theme?slug=`, restaurant public, menu-bootstrap | Fully supported |
| `theme.menuBackgroundR2Url` | null | Classic menu background; luxury menu background at 0.12 opacity | Background image | same | same | Fully supported |
| `itemNameTextColor` | null | Item names | Text color | same | same | Fully supported |
| `itemPriceTextColor` | null | Prices | Text color | same | same | Fully supported |
| `itemDescriptionTextColor` | null | Descriptions | Text color | same | same | Fully supported |
| `bottomNavSectionNameColor` | null | Classic bottom nav; luxury active nav | Text color | same | same | Fully supported |
| `categoryNameColor` | null | Category titles | Text color | same | same | Fully supported |
| `headerFooterBgColor` | null | Classic header; luxury bottom nav | Surface color | same | same | Fully supported |
| `glassTintColor` | null | Classic cards/nav; luxury secondary/search surfaces | Solid vs glass | same | same | Fully supported |

Live Legend luxury pages currently ignore theme because clients pass `theme: null`. Menulix already returns theme, so the future frontend can pass it through.

## UI settings

| Original field | Legend default | Affected component | Menulix field | Menulix API | Status |
| --- | --- | --- | --- | --- | --- |
| `sectionTitleSize` | 22 | Luxury section heading size token | same | `GET /api/ui-settings?slug=` | Fully supported |
| `categoryTitleSize` | 16 | Category titles | same | same | Fully supported |
| `itemNameSize` | 14 in schema; luxury template fallback 18 | Item names | same | same | Fully supported |
| `itemDescriptionSize` | 14 | Descriptions | same | same | Fully supported |
| `itemPriceSize` | 16 | Prices | same | same | Fully supported |
| `headerLogoSize` | 32 in schema; luxury welcome fallback 48 | Classic header logo; luxury logo max height | same | same | Fully supported |
| `bottomNavSectionSize` | 13; luxury template fallback 12 | Bottom section labels | same | same | Fully supported |
| `bottomNavCategorySize` | 13 | Classic category chips | same | same | Fully supported |
| `currency` | `IQD` | Prices | same | same | Fully supported |

## Menu content

| Original field | Affected component | Menulix API | Status |
| --- | --- | --- | --- |
| Section/category/item names and descriptions | Menu lists | `GET /api/{slug}/public/menu-bootstrap`, `GET /api/{slug}/public/menu-items` | Fully supported |
| Item price and image | Cards, rows, modals | same | Fully supported |
| Category image | Stored, not rendered by either live template | bootstrap includes category image fields | Fully supported as data; original UI does not display it |
| `hasAdvancedOptions` and option groups/levels | Classic card label and item modal | `GET /api/{slug}/public/menu-items`, `GET /api/{slug}/public/items/{itemId}/advanced-options` | Fully supported |
| `isActive` / `sortOrder` | Visibility and order | public menu APIs | Fully supported |

## Frontend-only behavior

These exist in Legend UI and have no dedicated backend fields:

- Language selection and `?lang=`
- Basket contents in localStorage
- Logo-fill transition timings
- Search query
- Template-specific layout, animation, and RTL rules

Status: Requires frontend implementation.

## Gaps

| Item | Status | Notes |
| --- | --- | --- |
| Localized welcome text for ku/ar | Unsupported | Only `welcomeTextEn` exists |
| Custom uploaded fonts | Unsupported | Fonts are bundled |
| Animation/spacing/radius settings | Unsupported | Fixed in CSS |
| Menu-bootstrap item `hasAdvancedOptions` | Requires frontend implementation | Bootstrap tree omits items; fetch items per section or category, which already include the flag |
| Luxury live theme application | Requires frontend implementation | Menulix returns theme; Legend luxury clients currently discard it |
