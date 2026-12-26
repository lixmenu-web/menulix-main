import { notFound } from "next/navigation";
import { isReservedSlug, normalizeMenuLang } from "@menulix/shared";
import { TrackPageView } from "@/components/track-page-view";
import { getCustomerTemplate, resolveAppliedCustomerTemplate } from "@/lib/customer-templates";
import { kurdishMenuFont } from "@/lib/kurdish-menu-font";
import { getMenuPageData } from "@/lib/menu-server";
import { buildMenuThemeStyleTag } from "@/lib/menu-theme-css";
import type { MenuPageInitialData } from "@/lib/menu-types";
import { getCachedThemeForSlug, toMenuTheme } from "@/lib/theme-server";
import { LuxuryPublicThemeReset } from "../luxury-public-theme";
import { LuxuryMenuClient } from "./luxury-menu-client";
import { MenuPageClient } from "./menu-client";

export default async function MenuPage({
  params,
  searchParams,
}: {
  params: Promise<{ slug: string }>;
  searchParams: Promise<{ lang?: string }>;
}) {
  const { slug } = await params;
  const query = await searchParams;
  if (isReservedSlug(slug)) notFound();

  const initialLang = normalizeMenuLang(query.lang);
  const [menuData, themePayload] = await Promise.all([
    getMenuPageData(slug),
    getCachedThemeForSlug(slug),
  ]);

  if (!menuData) notFound();

  const { menuTemplateId, welcomeTextEn, ...menuPayload } = menuData;
  const template = getCustomerTemplate(resolveAppliedCustomerTemplate(menuTemplateId));

  if (template.id === "luxury-editorial") {
    const luxuryData: MenuPageInitialData = { ...menuPayload, theme: toMenuTheme(themePayload) };
    return (
      <div data-public-template="luxury-editorial">
        <LuxuryPublicThemeReset />
        <TrackPageView slug={slug} page="menu" />
        <LuxuryMenuClient
          slug={slug}
          initialLang={initialLang}
          initialData={luxuryData}
          tagline={welcomeTextEn}
        />
      </div>
    );
  }

  const initialData: MenuPageInitialData = { ...menuPayload, theme: toMenuTheme(themePayload) };
  const themeCss = buildMenuThemeStyleTag(initialData.theme, initialData.uiSettings);
  const backgroundUrl = initialData.theme?.menuBackgroundR2Url;

  return (
    <>
      <style dangerouslySetInnerHTML={{ __html: themeCss }} suppressHydrationWarning />
      {backgroundUrl ? <link rel="preload" as="image" href={backgroundUrl} fetchPriority="high" /> : null}
      <div className={kurdishMenuFont.variable}>
        <TrackPageView slug={slug} page="menu" />
        <MenuPageClient slug={slug} initialLang={initialLang} initialData={initialData} />
      </div>
    </>
  );
}
