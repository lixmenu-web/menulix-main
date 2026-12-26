import { notFound } from "next/navigation";
import { isReservedSlug } from "@menulix/shared";
import { TrackPageView } from "@/components/track-page-view";
import { SocialMediaIcons } from "@/components/social-media-icons";
import { getCustomerTemplate, resolveAppliedCustomerTemplate } from "@/lib/customer-templates";
import { getRestaurantData } from "@/lib/get-restaurant-data";
import { getCachedThemeForSlug, DEFAULT_THEME } from "@/lib/theme-server";
import type { WelcomeRestaurantFields } from "@/templates/luxury-editorial/types/menu-types";
import { LuxuryPublicThemeReset } from "./luxury-public-theme";
import { LuxuryWelcomeClient } from "./luxury-welcome-client";
import { WelcomeClient } from "./welcome-client";
import { WelcomeContact } from "./welcome-contact";
import { WelcomeLanguageButtons } from "./welcome-language-buttons";
import { WelcomeLogo } from "./welcome-logo";
import { WelcomeMenuPrefetch } from "./welcome-menu-prefetch";
import { WelcomeText } from "./welcome-text";

export default async function WelcomePage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  if (isReservedSlug(slug)) notFound();

  const restaurant = await getRestaurantData(slug);
  if (!restaurant) notFound();

  const templateId = resolveAppliedCustomerTemplate(restaurant.menuTemplateId);
  const template = getCustomerTemplate(templateId);

  if (template.id === "luxury-editorial") {
    const luxuryRestaurant: WelcomeRestaurantFields = {
      id: restaurant.id,
      nameKu: restaurant.nameKu,
      nameEn: restaurant.nameEn,
      nameAr: restaurant.nameAr,
      logoMediaId: restaurant.logoMediaId,
      logo: restaurant.logo,
      footerLogoMediaId: restaurant.footerLogoMediaId,
      footerLogo: restaurant.footerLogo,
      welcomeBackgroundMediaId: restaurant.welcomeBackgroundMediaId,
      welcomeBackground: restaurant.welcomeBackground,
      logoR2Key: restaurant.logoR2Key ?? null,
      logoR2Url: restaurant.logoR2Url ?? null,
      footerLogoR2Key: restaurant.footerLogoR2Key ?? null,
      footerLogoR2Url: restaurant.footerLogoR2Url ?? null,
      welcomeBgR2Key: restaurant.welcomeBgR2Key ?? null,
      welcomeBgR2Url: restaurant.welcomeBgR2Url ?? null,
      welcomeBgMimeType: restaurant.welcomeBgMimeType ?? null,
      welcomeOverlayColor: restaurant.welcomeOverlayColor,
      welcomeOverlayOpacity: restaurant.welcomeOverlayOpacity,
      welcomeTextEn: restaurant.welcomeTextEn,
      googleMapsUrl: restaurant.googleMapsUrl,
      phoneNumber: restaurant.phoneNumber,
      instagramUrl: restaurant.instagramUrl,
      snapchatUrl: restaurant.snapchatUrl,
      tiktokUrl: restaurant.tiktokUrl,
      serviceChargePercent: restaurant.serviceChargePercent ?? 0,
      brandColors:
        restaurant.brandColors && typeof restaurant.brandColors === "object"
          ? (restaurant.brandColors as Record<string, unknown>)
          : null,
      updatedAt: restaurant.updatedAt,
    };

    return (
      <>
        <LuxuryPublicThemeReset />
        <TrackPageView slug={slug} page="welcome" />
        <WelcomeMenuPrefetch slug={slug} template="luxury-editorial" />
        <LuxuryWelcomeClient
          slug={slug}
          restaurant={luxuryRestaurant}
          headerLogoSize={restaurant.headerLogoSize ?? 48}
        />
      </>
    );
  }

  const logoUrl =
    restaurant.logoR2Url || (restaurant.logoMediaId ? `/assets/${restaurant.logoMediaId}` : null);
  const themePayload = await getCachedThemeForSlug(slug);
  const appBg = themePayload?.theme.appBg || DEFAULT_THEME.appBg;

  return (
    <WelcomeClient restaurant={restaurant}>
      <WelcomeMenuPrefetch slug={slug} template="classic" />
      <TrackPageView slug={slug} page="welcome" />
      <WelcomeLogo restaurant={restaurant} isLoaded={true} />
      <WelcomeText restaurant={restaurant} isLoaded={true} />
      <WelcomeLanguageButtons slug={slug} logoUrl={logoUrl} appBg={appBg} isLoaded={true} />
      <WelcomeContact restaurant={restaurant} isLoaded={true} />
      <SocialMediaIcons restaurant={restaurant} isLoaded={true} />
    </WelcomeClient>
  );
}
