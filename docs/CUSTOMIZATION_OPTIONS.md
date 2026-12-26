# Customization options

Only capabilities that exist in the current schema and APIs are listed as supported.

## Supported

### Restaurant logos

- R2: `logoR2Key`, `logoR2Url`
- Legacy: `logoMediaId`
- Upload scope: `logo`
- Public fallback: R2 URL, else `/assets/{logoMediaId}`

### Footer logos

- Restaurant footer: `footerLogoR2Key`, `footerLogoR2Url`, `footerLogoMediaId`
- Platform footer: `platform.footerLogoR2Key`, `platform.footerLogoR2Url`
- If a restaurant has no footer logo URL, menu bootstrap copies the platform footer URL

### Welcome background images

- `welcomeBgR2Key`, `welcomeBgR2Url`, `welcomeBgMimeType`
- Legacy: `welcomeBackgroundMediaId`
- Overlay: `welcomeOverlayColor`, `welcomeOverlayOpacity` (0–1)
- Optional welcome copy: `welcomeTextEn`

### Welcome background videos

- Same welcome fields as images
- `welcomeBg` is the only scope that accepts `video/mp4`
- Store `welcomeBgMimeType: "video/mp4"` so the customer page can choose `<video>` over `<img>`

### Menu background images

- Theme fields: `menuBackgroundR2Key`, `menuBackgroundR2Url`
- Upload scope: `menuBg`

### Theme colors

Writable through `/api/admin/theme` and `/api/{slug}/admin/theme`:

- `appBg`
- `itemNameTextColor`
- `itemPriceTextColor`
- `itemDescriptionTextColor`
- `bottomNavSectionNameColor`
- `categoryNameColor`
- `headerFooterBgColor`
- `glassTintColor`

New restaurants are created with `appBg: "#FFFFFF"`. If a theme row is missing, public theme APIs fall back to `appBg: "#400810"`.

### Typography

Writable through `/api/admin/ui-settings`, integers 1–200:

- `sectionTitleSize`
- `categoryTitleSize`
- `itemNameSize`
- `itemDescriptionSize`
- `itemPriceSize`
- `headerLogoSize`
- `bottomNavSectionSize`
- `bottomNavCategorySize`

### Menu templates

- `menuTemplateId`: `classic` or `luxury-editorial`
- Saved through `/api/admin/template`
- Any other stored value is normalized to `classic` on read

### Layout options

Existing layout-related settings:

- Menu template
- Header logo size
- Bottom navigation section/category sizes
- Header/footer background color
- Glass tint color
- App background color
- Menu background image

There is no separate layout JSON or per-page layout API.

### Category styles

- Category names in `ku` / `en` / `ar`
- Category image
- `sortOrder`
- `isActive`
- Theme `categoryNameColor`
- UI `categoryTitleSize`

There is no per-category color, icon set, or card-style field.

### Item presentation

- Names and descriptions in `ku` / `en` / `ar`
- `price`
- Item image
- `sortOrder`
- `isActive`
- Advanced option groups (`single` or `multiple`) with optional `priceAdjustment`
- Item levels with `value` 1–5
- Theme item name/price/description colors
- UI item name/description/price sizes
- Currency `IQD` or `USD`
- Restaurant `serviceChargePercent`

### Visibility settings

- Section `isActive`
- Category `isActive`
- Item `isActive`
- Advanced option group / option / level `isActive`
- Public APIs return only active rows whose parents are also active
- Admin menu returns inactive rows too

### Advanced UI settings

- `brandColors` JSON on the restaurant, any JSON value
- Contact links: Google Maps, phone, Instagram, Snapchat, TikTok
- Restaurant names in three languages

### Other existing restaurant settings

- `slug` is set at creation and is not updated by the current admin settings API
- Super admin can create and delete restaurants and manage admin PINs

## Unsupported

These are not implemented by the current backend:

- Custom fonts or uploaded font files
- Per-category or per-item theme overrides
- Dark/light mode tokens beyond the stored color fields
- Animation, spacing, or border-radius settings
- Custom CSS upload
- Multi-currency beyond `IQD` and `USD`
- Localized welcome text for Kurdish or Arabic (`welcomeTextEn` only)
- Restaurant slug changes after creation
- Public fallback-restaurant API (`FallbackSettings` is seeded but has no HTTP endpoint)
- Image cropping, focal point, or gallery/multiple images per item
- Audio uploads
- Role-based admin permissions beyond restaurant admin vs super admin
