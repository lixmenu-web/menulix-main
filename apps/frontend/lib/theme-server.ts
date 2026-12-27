import { cache } from "react";
import type { MenuTheme } from "@/lib/menu-types";
import { getServerApiClient, isNotFoundError } from "@/lib/customer-api";

export const DEFAULT_THEME = {
  appBg: "#000000",
  menuBackgroundR2Key: null,
  menuBackgroundR2Url: null,
  itemNameTextColor: null,
  itemPriceTextColor: null,
  itemDescriptionTextColor: null,
  bottomNavSectionNameColor: null,
  categoryNameColor: null,
  headerFooterBgColor: null,
  glassTintColor: null,
} as const;

export type PublicTheme = {
  id?: string;
  appBg: string;
  menuBackgroundR2Key?: string | null;
  menuBackgroundR2Url?: string | null;
  itemNameTextColor?: string | null;
  itemPriceTextColor?: string | null;
  itemDescriptionTextColor?: string | null;
  bottomNavSectionNameColor?: string | null;
  categoryNameColor?: string | null;
  headerFooterBgColor?: string | null;
  glassTintColor?: string | null;
  restaurantId?: string;
};

export type ThemePayload = {
  theme: PublicTheme;
};

export const getCachedThemeForSlug = cache(async (slug: string): Promise<ThemePayload | null> => {
  try {
    const restaurant = await getServerApiClient().public.getRestaurant(slug);
    const theme = restaurant.theme;
    return {
      theme: {
        id: theme.id,
        appBg: theme.appBg || DEFAULT_THEME.appBg,
        menuBackgroundR2Key: theme.menuBackgroundR2Key,
        menuBackgroundR2Url: theme.menuBackgroundR2Url,
        itemNameTextColor: theme.itemNameTextColor,
        itemPriceTextColor: theme.itemPriceTextColor,
        itemDescriptionTextColor: theme.itemDescriptionTextColor,
        bottomNavSectionNameColor: theme.bottomNavSectionNameColor,
        categoryNameColor: theme.categoryNameColor,
        headerFooterBgColor: theme.headerFooterBgColor,
        glassTintColor: theme.glassTintColor,
        restaurantId: theme.restaurantId,
      },
    };
  } catch (error) {
    if (isNotFoundError(error)) return null;
    throw error;
  }
});

export function toMenuTheme(payload: ThemePayload | null): MenuTheme | null {
  const theme = payload?.theme;
  if (!theme) return null;

  return {
    appBg: theme.appBg,
    menuBackgroundR2Url: theme.menuBackgroundR2Url ?? null,
    headerFooterBgColor: theme.headerFooterBgColor ?? null,
    glassTintColor: theme.glassTintColor ?? null,
    itemNameTextColor: theme.itemNameTextColor ?? null,
    itemPriceTextColor: theme.itemPriceTextColor ?? null,
    itemDescriptionTextColor: theme.itemDescriptionTextColor ?? null,
    bottomNavSectionNameColor: theme.bottomNavSectionNameColor ?? null,
    categoryNameColor: theme.categoryNameColor ?? null,
  };
}
