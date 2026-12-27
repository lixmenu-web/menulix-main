export const DEFAULT_THEME = {
  appBg: "#400810",
  menuBackgroundR2Key: null as string | null,
  menuBackgroundR2Url: null as string | null,
  itemNameTextColor: null as string | null,
  itemPriceTextColor: null as string | null,
  itemDescriptionTextColor: null as string | null,
  bottomNavSectionNameColor: null as string | null,
  categoryNameColor: null as string | null,
  headerFooterBgColor: null as string | null,
  glassTintColor: null as string | null,
};

export const DEFAULT_UI_SETTINGS = {
  sectionTitleSize: 22,
  categoryTitleSize: 16,
  itemNameSize: 14,
  itemDescriptionSize: 14,
  itemPriceSize: 16,
  headerLogoSize: 32,
  bottomNavSectionSize: 13,
  bottomNavCategorySize: 13,
  currency: "IQD",
};

export function serializeTheme(theme: {
  id?: string;
  restaurantId?: string;
  appBg: string;
  menuBackgroundR2Key: string | null;
  menuBackgroundR2Url: string | null;
  itemNameTextColor: string | null;
  itemPriceTextColor: string | null;
  itemDescriptionTextColor: string | null;
  bottomNavSectionNameColor: string | null;
  categoryNameColor: string | null;
  headerFooterBgColor: string | null;
  glassTintColor: string | null;
} | null) {
  if (!theme) return { ...DEFAULT_THEME };
  return {
    id: theme.id,
    restaurantId: theme.restaurantId,
    appBg: theme.appBg,
    menuBackgroundR2Key: theme.menuBackgroundR2Key,
    menuBackgroundR2Url: theme.menuBackgroundR2Url,
    itemNameTextColor: theme.itemNameTextColor,
    itemPriceTextColor: theme.itemPriceTextColor,
    itemDescriptionTextColor: theme.itemDescriptionTextColor,
    bottomNavSectionNameColor: theme.bottomNavSectionNameColor,
    categoryNameColor: theme.categoryNameColor,
    headerFooterBgColor: theme.headerFooterBgColor,
    glassTintColor: theme.glassTintColor,
  };
}

export function serializeUiSettings(
  ui: {
    id?: string;
    restaurantId?: string;
    sectionTitleSize: number;
    categoryTitleSize: number;
    itemNameSize: number;
    itemDescriptionSize: number;
    itemPriceSize: number;
    headerLogoSize: number;
    bottomNavSectionSize: number;
    bottomNavCategorySize: number;
    currency: string;
  } | null,
) {
  const source = ui ?? DEFAULT_UI_SETTINGS;
  return {
    id: ui?.id,
    restaurantId: ui?.restaurantId,
    sectionTitleSize: source.sectionTitleSize,
    categoryTitleSize: source.categoryTitleSize,
    itemNameSize: source.itemNameSize,
    itemDescriptionSize: source.itemDescriptionSize,
    itemPriceSize: source.itemPriceSize,
    headerLogoSize: source.headerLogoSize,
    bottomNavSectionSize: source.bottomNavSectionSize,
    bottomNavCategorySize: source.bottomNavCategorySize,
    currency: source.currency === "USD" ? "USD" : "IQD",
  };
}
