export type MenuLang = "ku" | "en" | "ar";
export type MenuTemplateId = "classic" | "luxury-editorial";
export type CurrencyCode = "IQD" | "USD";
export type AnalyticsPage = "welcome" | "menu" | "feedback";
export type SelectionMode = "single" | "multiple";
export type UploadScope =
  | "logo"
  | "footerLogo"
  | "welcomeBg"
  | "menuBg"
  | "itemImage"
  | "categoryImage"
  | "platformFooterLogo";

export type ApiErrorBody = {
  error: string;
};

export type OkResponse = {
  ok: true;
};

export type TranslationWarning = string | null;

export type RestaurantBranding = {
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
  serviceChargePercent: number;
  menuTemplateId: MenuTemplateId;
  brandColors: unknown;
};

export type SuperAdminRestaurant = RestaurantBranding & {
  createdAt: string;
  adminCount: number;
  itemCount: number;
  feedbackCount: number;
};

export type LegacyMediaMeta = {
  id: string;
  mimeType: string;
  size: number;
};

export type RestaurantPublic = RestaurantBranding & {
  media: {
    logo: LegacyMediaMeta | null;
    footerLogo: LegacyMediaMeta | null;
    welcomeBackground: LegacyMediaMeta | null;
  };
  theme: ThemeSettings;
  uiSettings: UiSettings;
};

export type ThemeSettings = {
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
};

export type UiSettings = {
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
  currency: CurrencyCode;
};

export type PublicUiSettings = UiSettings & {
  serviceChargePercent: number;
  headerFooterBgColor: string | null;
  glassTintColor: string | null;
};

export type PlatformSettings = {
  footerLogoR2Key: string | null;
  footerLogoR2Url: string | null;
};

export type PublicCategory = {
  id: string;
  sectionId: string;
  nameKu: string;
  nameEn: string;
  nameAr: string;
  imageMediaId: string | null;
  imageR2Key: string | null;
  imageR2Url: string | null;
  sortOrder: number;
  isActive: boolean;
  items?: PublicItem[];
};

export type PublicSection = {
  id: string;
  nameKu: string;
  nameEn: string;
  nameAr: string;
  sortOrder: number;
  isActive: boolean;
  categories: PublicCategory[];
};

export type PublicItem = {
  id: string;
  categoryId: string;
  nameKu: string;
  nameEn: string;
  nameAr: string;
  descriptionKu: string | null;
  descriptionEn: string | null;
  descriptionAr: string | null;
  price: number;
  imageMediaId: string | null;
  imageR2Key: string | null;
  imageR2Url: string | null;
  sortOrder: number;
  isActive: boolean;
};

export type PublicMenuItem = PublicItem & {
  hasAdvancedOptions: boolean;
  advancedOptions?: AdvancedOptionsPayload;
};

export type AdminSection = {
  id: string;
  restaurantId: string;
  nameKu: string;
  nameEn: string;
  nameAr: string;
  nameArManual: boolean;
  sortOrder: number;
  isActive: boolean;
  createdAt: string;
  updatedAt: string;
  categories?: AdminCategory[];
};

export type AdminCategory = {
  id: string;
  sectionId: string;
  restaurantId: string;
  nameKu: string;
  nameEn: string;
  nameAr: string;
  nameArManual: boolean;
  imageMediaId: string | null;
  imageR2Key: string | null;
  imageR2Url: string | null;
  sortOrder: number;
  isActive: boolean;
  createdAt: string;
  updatedAt: string;
  items?: AdminItem[];
};

export type AdminItem = {
  id: string;
  categoryId: string;
  restaurantId: string;
  nameKu: string;
  nameEn: string;
  nameAr: string;
  descriptionKu: string | null;
  descriptionEn: string | null;
  descriptionAr: string | null;
  nameArManual: boolean;
  descriptionArManual: boolean;
  price: number;
  imageMediaId: string | null;
  imageR2Key: string | null;
  imageR2Url: string | null;
  sortOrder: number;
  isActive: boolean;
  createdAt: string;
  updatedAt: string;
};

export type AdvancedOption = {
  id: string;
  groupId: string;
  restaurantId: string;
  nameKu: string;
  nameEn: string;
  nameAr: string;
  priceAdjustment: number | null;
  sortOrder: number;
  isActive: boolean;
  createdAt: string;
  updatedAt: string;
};

export type AdvancedOptionGroup = {
  id: string;
  itemId: string;
  restaurantId: string;
  nameKu: string;
  nameEn: string;
  nameAr: string;
  selectionMode: SelectionMode | string;
  sortOrder: number;
  isActive: boolean;
  createdAt: string;
  updatedAt: string;
  options: AdvancedOption[];
};

export type ItemLevel = {
  id: string;
  itemId: string;
  restaurantId: string;
  nameKu: string;
  nameEn: string;
  nameAr: string;
  value: number;
  sortOrder: number;
  isActive: boolean;
  createdAt: string;
  updatedAt: string;
};

export type AdvancedOptionsPayload = {
  groups: AdvancedOptionGroup[];
  levels: ItemLevel[];
};

export type MenuBootstrap = {
  restaurant: RestaurantBranding;
  theme: ThemeSettings;
  sections: PublicSection[];
  uiSettings: UiSettings;
  platform: PlatformSettings;
};

export type AdminBootstrap = {
  restaurant: RestaurantBranding;
  uiSettings: UiSettings;
  settings: RestaurantBranding;
  theme: ThemeSettings;
  menuStructure: AdminSection[];
};

export type FeedbackEntry = {
  id: string;
  restaurantId: string;
  staffRating: number;
  serviceRating: number;
  hygieneRating: number;
  satisfactionEmoji: string | null;
  phoneNumber: string | null;
  tableNumber: string | null;
  comment: string | null;
  createdAt: string;
};

export type RestaurantAdminAccount = {
  id: string;
  restaurantId: string;
  displayName: string;
  isActive: boolean;
  lastLoginAt: string | null;
  createdAt: string;
  updatedAt: string;
};

export type AdminLoginResponse = {
  ok: true;
  restaurantId: string;
  restaurantSlug: string;
  adminUserId: string;
};

export type AdminSessionResponse = {
  authenticated: true;
  restaurantId: string;
  restaurantSlug: string;
  adminUserId: string;
};

export type SuperAdminSessionResponse = {
  authenticated: true;
};

export type AdminStatistics = {
  linkOpens: number;
  menuOpens: number;
  feedbackOpens: number;
  funnel: {
    welcome: number;
    menu: number;
    feedback: number;
  };
  dailyOpens: Array<{ day: string; count: number }>;
  feedbackAverages: {
    count: number;
    staffRating: number | null;
    serviceRating: number | null;
    hygieneRating: number | null;
  };
  menuCounts: {
    sections: number;
    categories: number;
    items: number;
    activeItems: number;
  };
};

export type R2UploadResult = {
  key: string;
  publicUrl: string;
  contentType: string;
  originalSize: number;
  optimizedSize: number;
};

export type R2PresignResult = {
  uploadUrl: string;
  key: string;
  publicUrl: string;
};

export type LegacyMediaUploadResult = {
  id: string;
  mimeType: string;
  size: number;
};

export type ReorderItem = {
  id: string;
  sortOrder: number;
};

export type RestaurantSettingsUpdate = Partial<{
  nameKu: string;
  nameEn: string;
  nameAr: string;
  welcomeOverlayColor: string;
  welcomeOverlayOpacity: number;
  welcomeTextEn: string | null;
  googleMapsUrl: string | null;
  phoneNumber: string | null;
  instagramUrl: string | null;
  snapchatUrl: string | null;
  tiktokUrl: string | null;
  serviceChargePercent: number;
  logoR2Key: string | null;
  logoR2Url: string | null;
  footerLogoR2Key: string | null;
  footerLogoR2Url: string | null;
  welcomeBgR2Key: string | null;
  welcomeBgR2Url: string | null;
  welcomeBgMimeType: string | null;
  logoMediaId: string | null;
  footerLogoMediaId: string | null;
  welcomeBackgroundMediaId: string | null;
}>;

export type ThemeUpdate = Partial<{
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
}>;

export type UiSettingsUpdate = Partial<{
  sectionTitleSize: number;
  categoryTitleSize: number;
  itemNameSize: number;
  itemDescriptionSize: number;
  itemPriceSize: number;
  headerLogoSize: number;
  bottomNavSectionSize: number;
  bottomNavCategorySize: number;
  currency: CurrencyCode;
}>;
