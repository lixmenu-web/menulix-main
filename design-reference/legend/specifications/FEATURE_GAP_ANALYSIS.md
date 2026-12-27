# Feature Gap Analysis

This phase extracted design only. The Menulix customer routes still render placeholders.

## Already available in Menulix

- Restaurant branding, welcome media, overlay, contact, social links
- Theme colors and menu background
- UI typography sizes and currency
- Template id `classic` | `luxury-editorial`
- Public menu tree, items, advanced options
- Media URL helper: R2 URL, else `/assets/{mediaId}`
- Frontend-safe types and API client

## Missing customer website implementation

- Classic welcome page
- Luxury welcome page
- Classic menu page
- Luxury menu page
- Logo-fill transition
- Language persistence and `?lang=`
- Classic basket, search drawer, item modal
- Luxury category sheet, search, image modal, RTL
- Font loading for Inter, Bebas Neue, Cinzel, Cormorant, Lora, Jost, Naskh, Rudaw

## Behavior differences to preserve or decide later

1. Legend luxury live pages ignore restaurant theme because they pass `theme: null`. The extracted template adapters already know how to apply theme. Recommended: pass Menulix theme through, matching the adapter design rather than the live luxury bug.
2. Classic welcome source declares `max-w-[113px]`, but rendered pages are nearly full width because of the global CSS override. Preserve the rendered appearance unless a later design decision restores 113px.
3. Classic menu keeps a Feedback button that opens the standalone feedback page. That page is out of scope for this extraction. Decide later whether the button remains.
4. Category images exist in data and are unused by both templates.
5. `brandColors` is stored and unused by the live customer pages.

## Backend compatibility

The current Menulix public APIs can supply the data required by both original templates. No Prisma, Neon, R2, or API contract changes are required for a faithful first implementation.

Frontend work still needs to:

- Call `getRestaurant` or `getMenuBootstrap` plus `getMenuItems` for classic advanced-option flags
- Resolve media with existing `resolveMediaUrl`
- Keep admin placeholder routes and backend admin APIs untouched

## Out of scope and not extracted

- Super admin
- Restaurant admin portal
- Creating app
- Admin login
- Standalone feedback page
- Administrative authentication
