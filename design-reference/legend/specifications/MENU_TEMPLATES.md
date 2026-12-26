# Menu Templates

Legend defines exactly two customer templates in `lib/menu-template.ts`.

| id | display name | default |
| --- | --- | --- |
| `classic` | Original | yes |
| `luxury-editorial` | Luxury Editorial | no |

Unknown or missing values resolve to `classic`.

## classic / Original

Welcome: full-bleed media, overlay, top logo, bottom language/contact stack, glass controls.

Menu: glass header, search/feedback/language bar, two-column image cards, bottom section and category navigation, item modal with advanced options, basket, powered-by footer.

RTL: Kurdish text only. Page chrome remains LTR.

## luxury-editorial / Luxury Editorial

Welcome: editorial branding, ornament, outlined language buttons, icon-only social/contact row.

Menu: editorial rows, All/Categories, inline search, category sheet, image modal, bottom section nav.

RTL: Kurdish and Arabic flip the template with `dir=rtl`.

## Unused classic navigation leftovers

These files exist in Legend but are not imported by the live classic menu page:

- `components/category-row.tsx`
- `components/section-tabs.tsx`
- `components/menu-navigation.tsx`

They are copied as `unused-*.tsx` for historical reference only. The live classic menu uses the bottom section/category box in `menu-client.tsx`.

## Category images

Category records include `imageR2Url` / `imageMediaId`, but neither live customer menu template renders category images.
