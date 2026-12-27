# Welcome Page Design

Source of truth: Legend customer route `/{slug}`.

Legend selects the welcome layout from `restaurant.menuTemplateId`:

- `classic` (display name **Original**, default)
- `luxury-editorial` (display name **Luxury Editorial**)

The two welcome designs are separate. Do not merge them.

## Shared welcome data

Both templates read:

- `nameKu`, `nameEn`, `nameAr`
- `logoR2Url` or `logoMediaId`
- `welcomeBgR2Url` or `welcomeBackgroundMediaId`
- `welcomeBgMimeType`
- `welcomeOverlayColor` default `#000000`
- `welcomeOverlayOpacity` default `0.5`
- `welcomeTextEn`
- `googleMapsUrl`, `phoneNumber`
- `instagramUrl`, `snapchatUrl`, `tiktokUrl`

Language buttons: English, کوردی, العربية. Selecting a language stores `localStorage.language` and navigates to `/{slug}/menu?lang=...` through the logo-fill transition.

## Classic welcome

Layout:

1. Full-viewport background image or muted looping video, `object-cover`.
2. Overlay using restaurant overlay color and opacity.
3. Logo centered near the top (`top-16`, height `h-16`).
4. Content stacked at the bottom (`justify-end`, `p-6 pb-24`).
5. Welcome text, if present: Bebas Neue, uppercase, lighting glow, max width 280px.
6. Three glass language buttons.
7. Location and Call buttons when URLs exist.
8. Instagram, Snapchat, TikTok icon buttons when URLs exist.

Background behavior:

- No media: solid `var(--app-bg, #000000)`.
- Image: `<img>` cover.
- Video: `<video>` cover, muted, playsInline, autoPlay, loop. Programmatic `play()` for iOS.
- `prefers-reduced-motion: reduce`: video is not shown; the same URL is rendered as an image.

Classic welcome always uses English chrome. Restaurant name is not shown as text; the logo is the brand mark.

Declared language/contact max width is `113px`, but `globals.css` rule `[class*="max-w-"] { max-width: 100vw }` overrides that. Rendered classic screenshots show nearly full-width controls.

Transition: welcome fades out, logo appears, logo fills left-to-right, then menu opens. App background for the transition comes from the restaurant theme `appBg`.

## Luxury Editorial welcome

Layout:

1. Full-viewport image or video.
2. Overlay only when a background URL exists.
3. Centered column, max width `28rem`.
4. Logo, localized restaurant name, English tagline `welcomeTextEn`.
5. Diamond ornament.
6. Spacer.
7. “Select language” heading and three outlined buttons.
8. Separator and icon-only social/contact links.

Luxury welcome currently passes `theme: null` and `language = 'en'`, so the live page uses template defaults and the English restaurant name.

If the logo fails to load, it is hidden. If the background image fails, it is hidden.

Reduced motion: video is replaced by an image of the same URL.

Transition uses luxury public background `#0E0E0D`.

## Loading and fallback

- Classic logo is omitted when no logo URL exists.
- Classic welcome text is omitted when `welcomeTextEn` is empty.
- Contact and social blocks are omitted when no corresponding URLs exist.
- Luxury contact links require an `http(s)` maps URL and a present phone number.

## Screenshots

Live luxury welcome with video:

- `screenshots/welcome/live-luxury-welcome-video-mobile-390.png`
- `screenshots/welcome/live-luxury-welcome-video-tablet-768.png`
- `screenshots/welcome/live-luxury-welcome-video-desktop-1440.png`

Classic welcome captured by forcing `classic` in the isolated screenshot runtime, using the live restaurant media:

- `screenshots/welcome/forced-classic-welcome-video-mobile-390.png`
- `screenshots/welcome/forced-classic-welcome-video-tablet-768.png`
- `screenshots/welcome/forced-classic-welcome-video-desktop-1440.png`

The live restaurant uses a welcome video, so a still-image welcome background was not captured. Image fallback is documented from source.
