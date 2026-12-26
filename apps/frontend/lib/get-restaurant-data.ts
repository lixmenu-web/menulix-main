import type { RestaurantPublic } from "@menulix/types";
import { getServerApiClient, isNotFoundError } from "@/lib/customer-api";

export interface RestaurantData {
  id: string;
  nameKu: string;
  nameEn: string;
  nameAr: string;
  logoMediaId: string | null;
  logo: {
    id: string;
    mimeType: string;
    size: number;
  } | null;
  footerLogoMediaId: string | null;
  footerLogo: {
    id: string;
    mimeType: string;
    size: number;
  } | null;
  welcomeBackgroundMediaId: string | null;
  welcomeBackground: {
    id: string;
    mimeType: string;
    size: number;
  } | null;
  logoR2Key?: string | null;
  logoR2Url?: string | null;
  footerLogoR2Key?: string | null;
  footerLogoR2Url?: string | null;
  welcomeBgR2Key?: string | null;
  welcomeBgR2Url?: string | null;
  welcomeBgMimeType?: string | null;
  welcomeOverlayColor: string;
  welcomeOverlayOpacity: number;
  welcomeTextEn: string | null;
  googleMapsUrl: string | null;
  phoneNumber: string | null;
  instagramUrl: string | null;
  snapchatUrl: string | null;
  tiktokUrl: string | null;
  serviceChargePercent: number | null;
  brandColors: unknown;
  updatedAt: Date;
  menuTemplateId?: string | null;
  headerLogoSize?: number;
}

export function mapRestaurantPublic(restaurant: RestaurantPublic): RestaurantData {
  return {
    id: restaurant.id,
    nameKu: restaurant.nameKu,
    nameEn: restaurant.nameEn,
    nameAr: restaurant.nameAr,
    logoMediaId: restaurant.logoMediaId,
    logo: restaurant.media.logo,
    footerLogoMediaId: restaurant.footerLogoMediaId,
    footerLogo: restaurant.media.footerLogo,
    welcomeBackgroundMediaId: restaurant.welcomeBackgroundMediaId,
    welcomeBackground: restaurant.media.welcomeBackground,
    logoR2Key: restaurant.logoR2Key,
    logoR2Url: restaurant.logoR2Url,
    footerLogoR2Key: restaurant.footerLogoR2Key,
    footerLogoR2Url: restaurant.footerLogoR2Url,
    welcomeBgR2Key: restaurant.welcomeBgR2Key,
    welcomeBgR2Url: restaurant.welcomeBgR2Url,
    welcomeBgMimeType: restaurant.welcomeBgMimeType,
    welcomeOverlayColor: restaurant.welcomeOverlayColor || "#000000",
    welcomeOverlayOpacity: restaurant.welcomeOverlayOpacity ?? 0.5,
    welcomeTextEn: restaurant.welcomeTextEn,
    googleMapsUrl: restaurant.googleMapsUrl,
    phoneNumber: restaurant.phoneNumber,
    instagramUrl: restaurant.instagramUrl,
    snapchatUrl: restaurant.snapchatUrl,
    tiktokUrl: restaurant.tiktokUrl,
    serviceChargePercent: restaurant.serviceChargePercent ?? 0,
    brandColors: restaurant.brandColors ?? null,
    updatedAt: new Date(),
    menuTemplateId: restaurant.menuTemplateId,
    headerLogoSize: restaurant.uiSettings.headerLogoSize,
  };
}

export async function getRestaurantData(slug: string): Promise<RestaurantData | null> {
  try {
    const restaurant = await getServerApiClient().public.getRestaurant(slug);
    return mapRestaurantPublic(restaurant);
  } catch (error) {
    if (isNotFoundError(error)) return null;
    throw error;
  }
}
