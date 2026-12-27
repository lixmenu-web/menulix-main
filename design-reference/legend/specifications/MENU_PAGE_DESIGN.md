# Menu Page Design

Source of truth: Legend customer route `/{slug}/menu?lang=ku|en|ar`.

Template selection uses `menuTemplateId`. Keep the two templates separate.

## Shared menu data

- Restaurant names and logo
- Sections and categories with `ku/en/ar` names, `sortOrder`, `isActive`
- Items with names, descriptions, price, image, `hasAdvancedOptions`
- Theme colors and menu background
- UI typography sizes and currency
- Footer logo URL, with platform footer fallback
- `serviceChargePercent` for the classic basket

Languages: `ku`, `en`, `ar`. Default `en`.

Currency:

- IQD: rounded integer, `en-US` grouping, trailing ` IQD`
- USD: `$` with two decimals

## Classic menu

Structure:

1. Optional full-page menu background image.
2. Sticky/glass header with centered logo sized by `--header-logo-size`.
3. Action bar: Search, Feedback, language globe.
4. Category sections with glass title bars.
5. Two-column item cards at every captured width, including 1440px.
6. Fixed bottom section tabs and horizontally scrollable category chips.
7. Scroll-to-top button.
8. Powered-by footer when a footer logo URL exists.

Item card:

- Square image or “No Image” placeholder.
- Localized name, price, plus button.
- “Customize” label when `hasAdvancedOptions` is true.
- Quantity badge after add.

Item modal:

- Image, name, price, description.
- Advanced option groups and dry/sweet level dots when present.
- Display only. Options are not selectable in the modal.

Search drawer matches localized item names only.

Basket is localStorage-scoped by slug. Service charge is applied in the drawer.

Classic language switching localizes text. Kurdish text nodes receive `lang=ckb` and `dir=rtl`, and Rudaw. The page chrome stays LTR. Arabic does not flip the classic page to RTL.

Feedback button navigates to `/{slug}/feedback`. The standalone feedback page is out of scope for this extraction; the button is part of the classic menu chrome.

## Luxury Editorial menu

Structure:

1. Optional menu background image at opacity `0.12`.
2. Globe language button, top-end.
3. Centered logo, localized restaurant name, tagline, ornament.
4. All | Categories controls.
5. Inline search field.
6. Editorial item rows: name, price, italic description.
7. Fixed bottom section navigation.
8. Category bottom sheet.
9. Image-only modal when an item has a photo.

Luxury does not show item cards, basket, advanced options, feedback, or powered-by footer.

Luxury applies `dir=rtl` for both Kurdish and Arabic.

Live Legend luxury menu currently passes `theme: null`, so restaurant theme colors and menu background are ignored and template defaults are used.

Search matches localized item names only.

## Screenshots

Live luxury:

- `screenshots/menu/live-luxury-menu-en-mobile-390.png`
- `screenshots/menu/live-luxury-menu-en-tablet-768.png`
- `screenshots/menu/live-luxury-menu-en-desktop-1440.png`
- `screenshots/menu/live-luxury-menu-category-sheet-mobile-390.png`
- `screenshots/menu/live-luxury-menu-image-modal-mobile-390.png`
- `screenshots/menu/live-luxury-menu-language-modal-mobile-390.png`
- `screenshots/menu/live-luxury-menu-ku-rtl-mobile-390.png`
- `screenshots/menu/live-luxury-menu-ar-rtl-mobile-390.png`

Forced classic in the isolated runtime, using live restaurant content:

- `screenshots/menu/forced-classic-menu-en-mobile-390.png`
- `screenshots/menu/forced-classic-menu-en-tablet-768.png`
- `screenshots/menu/forced-classic-menu-en-desktop-1440.png`
- `screenshots/menu/forced-classic-menu-item-modal-mobile-390.png`
- `screenshots/menu/forced-classic-menu-search-mobile-390.png`
- `screenshots/menu/forced-classic-menu-ku-mobile-390.png`

Basket drawer was not captured. Its layout is documented from `basket-drawer.tsx`.
