# Asset Inventory

## Copied reusable UI assets

| Asset | Original path | Copied to | License |
| --- | --- | --- | --- |
| Cinzel latin | `legend/public/fonts/cinzel-latin.woff2` | `assets/fonts/cinzel-latin.woff2` | No LICENSE file in `public/`. Verify before redistribution. |
| Cormorant latin | `legend/public/fonts/cormorant-latin.woff2` | `assets/fonts/cormorant-latin.woff2` | Unverified |
| Lora latin | `legend/public/fonts/lora-latin.woff2` | `assets/fonts/lora-latin.woff2` | Unverified |
| Lora latin italic | `legend/public/fonts/lora-latin-italic.woff2` | `assets/fonts/lora-latin-italic.woff2` | Unverified |
| Jost latin | `legend/public/fonts/jost-latin.woff2` | `assets/fonts/jost-latin.woff2` | Unverified |
| Naskh arabic | `legend/public/fonts/naskh-arabic.woff2` | `assets/fonts/naskh-arabic.woff2` | Unverified |
| Rudaw regular | `legend/public/fonts/rudaw/rudawregular2.woff2` and `.ttf` | `assets/fonts/rudaw/` | Unverified |
| Rudaw bold | `legend/public/fonts/rudaw/rudawbold.woff2` and `.ttf` | `assets/fonts/rudaw/` | Unverified |
| Snapchat icon PNG | `legend/public/snapchat-icon.png` | `assets/icons/snapchat-icon.png` | Unverified. Classic welcome uses inline SVG Snapchat icon; this PNG is present in `public/` but the live classic welcome component uses the inline SVG. |

## Fonts loaded from Google in Legend

- Inter
- Bebas Neue (`--font-bebas`)

These are not local files.

## Inline SVG icons

Classic and luxury social/contact icons are inline SVG in:

- `components/social-media-icons.tsx`
- `templates/luxury-editorial/components/WelcomeSocialLinks.tsx`
- `templates/luxury-editorial/components/WelcomeContactLinks.tsx`

Lucide icons used by classic menu: Search, MessageSquare, Globe, Plus, Check, X, ChevronUp, ShoppingBasket, MapPin, Phone.

## Not copied

Private restaurant content was not copied:

- Restaurant logo
- Welcome background video
- Menu background image
- Item photographs
- Footer/platform logo files stored in R2 or the database

Those assets remain restaurant data and should be loaded later through Menulix media URLs.

No environment files, credentials, database dumps, or admin assets were copied.
