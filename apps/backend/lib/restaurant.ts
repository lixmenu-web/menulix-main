import { prisma } from "@/lib/prisma";
import { isReservedSlug, normalizeMenuTemplate } from "@menulix/shared";
import { serializeTheme, serializeUiSettings } from "@/lib/defaults";

export async function findRestaurantBySlug(slug: string) {
  if (!slug || isReservedSlug(slug)) return null;
  return prisma.restaurant.findUnique({ where: { slug } });
}

export function serializeRestaurantBranding(restaurant: {
  id: string;
  slug: string;
  nameKu: string;
  nameEn: string;
  nameAr: string;
  logoMediaId: string | null;
  footerLogoMediaId: string | null;
  welcomeBackgroundMediaId: string | null;
  logoR2Key: string | null;
  logoR2Url: string | null;
  footerLogoR2Key: string | null;
  footerLogoR2Url: string | null;
  welcomeBgR2Key: string | null;
  welcomeBgR2Url: string | null;
  welcomeBgMimeType: string | null;
  welcomeOverlayColor: string;
  welcomeOverlayOpacity: number;
  welcomeTextEn: string | null;
  googleMapsUrl: string | null;
  phoneNumber: string | null;
  instagramUrl: string | null;
  snapchatUrl: string | null;
  tiktokUrl: string | null;
  serviceChargePercent: number | null;
  menuTemplateId: string;
  brandColors: unknown;
}) {
  return {
    id: restaurant.id,
    slug: restaurant.slug,
    nameKu: restaurant.nameKu,
    nameEn: restaurant.nameEn,
    nameAr: restaurant.nameAr,
    logoMediaId: restaurant.logoMediaId,
    footerLogoMediaId: restaurant.footerLogoMediaId,
    welcomeBackgroundMediaId: restaurant.welcomeBackgroundMediaId,
    logoR2Key: restaurant.logoR2Key,
    logoR2Url: restaurant.logoR2Url,
    footerLogoR2Key: restaurant.footerLogoR2Key,
    footerLogoR2Url: restaurant.footerLogoR2Url,
    welcomeBgR2Key: restaurant.welcomeBgR2Key,
    welcomeBgR2Url: restaurant.welcomeBgR2Url,
    welcomeBgMimeType: restaurant.welcomeBgMimeType,
    welcomeOverlayColor: restaurant.welcomeOverlayColor,
    welcomeOverlayOpacity: restaurant.welcomeOverlayOpacity,
    welcomeTextEn: restaurant.welcomeTextEn,
    googleMapsUrl: restaurant.googleMapsUrl,
    phoneNumber: restaurant.phoneNumber,
    instagramUrl: restaurant.instagramUrl,
    snapchatUrl: restaurant.snapchatUrl,
    tiktokUrl: restaurant.tiktokUrl,
    serviceChargePercent: restaurant.serviceChargePercent ?? 0,
    menuTemplateId: normalizeMenuTemplate(restaurant.menuTemplateId),
    brandColors: restaurant.brandColors ?? null,
  };
}

export async function getRestaurantBundle(slug: string) {
  const restaurant = await prisma.restaurant.findUnique({
    where: { slug },
    include: {
      theme: true,
      uiSettings: true,
      logo: { select: { id: true, mimeType: true, size: true } },
      footerLogo: { select: { id: true, mimeType: true, size: true } },
      welcomeBackground: { select: { id: true, mimeType: true, size: true } },
    },
  });
  if (!restaurant || isReservedSlug(slug)) return null;
  return restaurant;
}

export function serializeRestaurantPublic(restaurant: NonNullable<Awaited<ReturnType<typeof getRestaurantBundle>>>) {
  return {
    ...serializeRestaurantBranding(restaurant),
    media: {
      logo: restaurant.logo,
      footerLogo: restaurant.footerLogo,
      welcomeBackground: restaurant.welcomeBackground,
    },
    theme: serializeTheme(restaurant.theme),
    uiSettings: serializeUiSettings(restaurant.uiSettings),
  };
}

export async function ensureRestaurantLook(restaurantId: string) {
  const [uiSettings, theme] = await Promise.all([
    prisma.uiSettings.upsert({
      where: { restaurantId },
      update: {},
      create: { restaurantId },
    }),
    prisma.theme.upsert({
      where: { restaurantId },
      update: {},
      create: { restaurantId },
    }),
  ]);
  return { uiSettings, theme };
}

export async function getPlatformFooter() {
  const settings = await prisma.platformSettings.upsert({
    where: { id: "platform-1" },
    update: {},
    create: { id: "platform-1" },
  });
  return {
    footerLogoR2Key: settings.footerLogoR2Key,
    footerLogoR2Url: settings.footerLogoR2Url,
  };
}
