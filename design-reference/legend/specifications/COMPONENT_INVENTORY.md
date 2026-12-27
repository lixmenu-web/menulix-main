# Component Inventory

Reusable customer-facing pieces required by the Welcome and Menu pages.

## Shared

| Component | Role |
| --- | --- |
| `MenuLogoTransitionProvider` | Welcome-to-menu logo fill transition |
| `WelcomeMenuPrefetch` | Prefetches menu routes and payloads |
| `SocialMediaIcons` | Classic Instagram / Snapchat / TikTok buttons |
| i18n helpers | `ku/en/ar` names and descriptions |
| `formatPrice` | IQD / USD presentation |
| Kurdish/Arabic script helpers | Display normalization and RTL text attributes |

## Classic welcome

| Component | Role |
| --- | --- |
| `WelcomeClient` | Overlay and bottom-stacked shell |
| `WelcomeBackground` | Image, video, reduced-motion, no-media fallback |
| `WelcomeLogo` | Top logo |
| `WelcomeText` | English welcome copy |
| `WelcomeLanguageButtons` | Language entry controls |
| `WelcomeContact` | Location and Call |
| `SocialMediaIcons` | Social links |

## Classic menu

| Component | Role |
| --- | --- |
| `MenuPageClient` | Page state, section loading, basket, scroll |
| `MenuHeader` | Centered logo |
| `FloatingActionBar` | Search, feedback, language |
| `LanguageSwitcher` | Globe dropdown |
| `ItemCard` | Two-column glass card |
| `ItemModal` | Item details and advanced options |
| `SearchDrawer` | Name search |
| `BasketDrawer` | Local basket and service charge |
| `AnimatedBasketIcon` | Basket affordance |
| `PoweredByFooter` | Platform footer logo |
| `MenuItemSkeleton` and related skeletons | Loading placeholders |
| `OptimizedImage` | Image helper |

## Luxury Editorial

| Component | Role |
| --- | --- |
| `LuxuryEditorialWelcome` | Welcome shell |
| `WelcomeRestaurantBranding` | Logo, name, tagline |
| `WelcomeLanguageSelector` | Language buttons |
| `WelcomeSocialLinks` | Social icons |
| `WelcomeContactLinks` | Location and phone icons |
| `LuxuryEditorialTemplate` | Menu shell |
| `RestaurantHeader` | Logo, name, tagline, ornament |
| `UpperNav` | All / Categories |
| `SearchField` | Inline search |
| `CategorySection` | Category heading and items |
| `ItemRow` | Editorial item row |
| `BottomNav` | Section navigation |
| `CategorySheet` | Category picker |
| `ImageModal` | Item photograph |
| `MenuLanguageSwitcher` | Globe + language modal |
| `RestaurantLogoLoader` | Logo fill loader |
| appearance adapters | Theme and welcome mapping |

## Preview reuse

These presentational components can later be driven by a shared view-model for Flutter live preview:

- Classic: `WelcomeBackground`, `WelcomeLogo`, `WelcomeText`, `WelcomeLanguageButtons`, `ItemCard`, `ItemModal`
- Luxury: `LuxuryEditorialWelcome`, `LuxuryEditorialTemplate`

Keep data fetching outside those presentational components.
