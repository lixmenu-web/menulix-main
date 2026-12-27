# Next.js Migration Guide

Do not implement this yet. This is the specification for a later approved build.

## Target stack

- Next.js 16 App Router
- React 19
- TypeScript
- `@menulix/api-client`
- `@menulix/types`
- `@menulix/shared`
- Existing media helper `resolveMediaUrl`

Read the installed Next.js 16 docs under `node_modules/next/dist/docs/` before writing pages. Current Menulix frontend already uses async `params` and `searchParams`.

## Routes to preserve

- `/{slug}` welcome
- `/{slug}/menu?lang=ku|en|ar`

Do not remove existing admin placeholder routes in this phase.

## Data loading

Welcome page server component:

1. Reject reserved slugs.
2. `api.public.getRestaurant(slug)` or `getRestaurantData(slug)`.
3. Branch on `menuTemplateId`.

Menu page server component:

1. Resolve language with existing `normalizeMenuLang`.
2. `api.public.getMenuBootstrap(slug)`.
3. Load items with `getMenuItems` per section or category so classic cards receive `hasAdvancedOptions`.
4. Pass theme and uiSettings through. Do not hardcode restaurant content.

Use existing cache headers from the backend. Do not add a new public contract.

## Component architecture

Keep two template trees:

```
components/customer/classic/welcome/*
components/customer/classic/menu/*
components/customer/luxury-editorial/*
components/customer/shared/*
```

Presentational components should accept a view-model, not fetch data. That same view-model can later feed a Flutter live preview.

Suggested view-models:

- `WelcomeViewModel`: restaurant, media URLs, overlay, links, template, logo size
- `MenuViewModel`: restaurant, theme, uiSettings, sections, items, language, currency, footer logo

## Styling

- Port classic tokens from `globals.css` and theme CSS variables.
- Port luxury tokens and `luxury-editorial.css` unchanged.
- Load local fonts with `next/font/local`.
- Load Inter and Bebas Neue with `next/font/google`.
- Preserve rendered classic welcome control widths unless a later decision restores the unused 113px max width.

## Media

- Welcome video only when mime type starts with `video/`.
- Honor `prefers-reduced-motion`.
- Use `resolveMediaUrl({ r2Url, mediaId })`.
- Do not hardcode restaurant images.

## Language and direction

- Persist language in `localStorage` as Legend does.
- Classic: localize text; Kurdish text helpers only.
- Luxury: `dir=rtl` for `ku` and `ar`.

## What not to do in the first implementation

- Do not redesign either template.
- Do not merge templates.
- Do not implement Flutter.
- Do not change backend contracts.
- Do not copy Legend Prisma or auth code into the running app.
- Source-reference files stay read-only references.
