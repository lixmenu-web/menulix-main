# Responsive Design

Captured viewports: 390px, 768px, 1440px.

Legend does not define a custom breakpoint scale beyond Tailwind defaults and one luxury media query.

## Breakpoints found in source

- Tailwind `sm` and `md` on classic welcome text and classic menu spacing.
- Luxury CSS: `@media (min-width: 768px)` increases shell padding and image-modal max size.

## Classic welcome

- Full-viewport media at all widths.
- Welcome text grows `text-lg` → `sm:text-xl` → `md:text-2xl`.
- Language and contact controls render nearly full width because of the global `max-w-*` override.
- Desktop keeps the same bottom stack; controls stretch across the padded viewport.

## Classic menu

- Item grid remains `grid-cols-2` at 390, 768, and 1440.
- Gaps increase from `gap-1.5` to `sm:gap-3`.
- Header and action bar padding increase at `sm`.
- Bottom category chips scroll horizontally.
- Basket drawer is `max-w-md`.

## Luxury welcome

- Column max width `28rem`.
- Top padding increases at 768px.
- Language buttons stay in a 280px column.

## Luxury menu

- Content max width `42rem`, centered.
- At 768px, shell padding becomes 48px / 32px.
- Image modal max size increases at 768px.
- Bottom section nav remains full width.

## Safe areas

Luxury welcome, menu, sheets, and modals use `env(safe-area-inset-*)`. Classic bottom nav uses `env(safe-area-inset-bottom)`.
