import type { PublicMenuItem, PublicSection } from "@menulix/types";
import { parseMenuTemplateId, type MenuTemplateId } from "@/lib/menu-template";
import {
  groupItemsByCategory,
  pickDefaultCategory,
  pickDefaultSection,
  type MenuItem,
  type MenuPageInitialData,
  type MenuSection,
  type MenuUiSettings,
} from "@/lib/menu-types";
import { getServerApiClient, isNotFoundError } from "@/lib/customer-api";

export type MenuPageData = Omit<MenuPageInitialData, "theme"> & {
  menuTemplateId: MenuTemplateId;
  welcomeTextEn: string | null;
};

function mapUiSettings(uiSettings: {
  sectionTitleSize: number;
  categoryTitleSize: number;
  itemNameSize: number;
  itemDescriptionSize: number;
  itemPriceSize: number;
  headerLogoSize: number;
  bottomNavSectionSize: number;
  bottomNavCategorySize: number;
  currency: string;
}): MenuUiSettings {
  return {
    sectionTitleSize: uiSettings.sectionTitleSize,
    categoryTitleSize: uiSettings.categoryTitleSize,
    itemNameSize: uiSettings.itemNameSize,
    itemDescriptionSize: uiSettings.itemDescriptionSize,
    itemPriceSize: uiSettings.itemPriceSize,
    headerLogoSize: uiSettings.headerLogoSize,
    bottomNavSectionSize: uiSettings.bottomNavSectionSize,
    bottomNavCategorySize: uiSettings.bottomNavCategorySize,
    currency: uiSettings.currency === "USD" ? "USD" : "IQD",
  };
}

function mapSections(sections: PublicSection[]): MenuSection[] {
  return sections
    .filter((section) => section.isActive)
    .sort((a, b) => (a.sortOrder || 0) - (b.sortOrder || 0))
    .map((section) => ({
      id: section.id,
      nameKu: section.nameKu,
      nameEn: section.nameEn,
      nameAr: section.nameAr,
      sortOrder: section.sortOrder,
      isActive: section.isActive,
      categories: section.categories
        .filter((category) => category.isActive)
        .sort((a, b) => (a.sortOrder || 0) - (b.sortOrder || 0))
        .map((category) => ({
          id: category.id,
          nameKu: category.nameKu,
          nameEn: category.nameEn,
          nameAr: category.nameAr,
          imageMediaId: category.imageMediaId,
          imageR2Key: category.imageR2Key,
          imageR2Url: category.imageR2Url,
          sortOrder: category.sortOrder,
          isActive: category.isActive,
          items: [],
        })),
    }));
}

function mapItem(item: PublicMenuItem): MenuItem {
  return {
    id: item.id,
    nameKu: item.nameKu,
    nameEn: item.nameEn,
    nameAr: item.nameAr,
    descriptionKu: item.descriptionKu,
    descriptionEn: item.descriptionEn,
    descriptionAr: item.descriptionAr,
    price: item.price,
    imageMediaId: item.imageMediaId,
    imageR2Key: item.imageR2Key,
    imageR2Url: item.imageR2Url,
    sortOrder: item.sortOrder,
    isActive: item.isActive,
    categoryId: item.categoryId,
    hasAdvancedOptions: item.hasAdvancedOptions,
    advancedOptions: item.advancedOptions
      ? {
          groups: item.advancedOptions.groups.map((group) => ({
            id: group.id,
            nameKu: group.nameKu,
            nameEn: group.nameEn,
            nameAr: group.nameAr,
            selectionMode: group.selectionMode === "multiple" ? "multiple" : "single",
            sortOrder: group.sortOrder,
            options: group.options.map((option) => ({
              id: option.id,
              nameKu: option.nameKu,
              nameEn: option.nameEn,
              nameAr: option.nameAr,
              priceAdjustment: option.priceAdjustment,
              sortOrder: option.sortOrder,
            })),
          })),
          levels: item.advancedOptions.levels.map((level) => ({
            id: level.id,
            nameKu: level.nameKu,
            nameEn: level.nameEn,
            nameAr: level.nameAr,
            value: level.value,
            sortOrder: level.sortOrder,
          })),
        }
      : undefined,
  };
}

export async function getMenuPageData(slug: string): Promise<MenuPageData | null> {
  const api = getServerApiClient();

  try {
    const bootstrap = await api.public.getMenuBootstrap(slug);
    const sections = mapSections(bootstrap.sections);
    const sectionItems = await Promise.all(
      sections.map((section) => api.public.getMenuItems(slug, { sectionId: section.id })),
    );
    const initialAllItems = sectionItems.flatMap((payload) => payload.items.map(mapItem));
    const defaultSection = pickDefaultSection(sections);
    const defaultCategory = pickDefaultCategory(defaultSection);

    return {
      restaurant: {
        id: bootstrap.restaurant.id,
        nameKu: bootstrap.restaurant.nameKu,
        nameEn: bootstrap.restaurant.nameEn,
        nameAr: bootstrap.restaurant.nameAr,
        logoR2Url: bootstrap.restaurant.logoR2Url,
        logoMediaId: bootstrap.restaurant.logoMediaId,
        serviceChargePercent: bootstrap.restaurant.serviceChargePercent ?? 0,
      },
      sections,
      uiSettings: mapUiSettings(bootstrap.uiSettings),
      footerLogoUrl:
        bootstrap.restaurant.footerLogoR2Url || bootstrap.platform.footerLogoR2Url || null,
      initialSectionId: defaultSection?.id ?? null,
      initialCategoryId: defaultCategory?.id ?? null,
      initialCategoryItems: groupItemsByCategory(initialAllItems),
      initialAllItems,
      initialLoadedSectionIds: sections.map((section) => section.id),
      menuTemplateId: parseMenuTemplateId(bootstrap.restaurant.menuTemplateId),
      welcomeTextEn: bootstrap.restaurant.welcomeTextEn,
    };
  } catch (error) {
    if (isNotFoundError(error)) return null;
    throw error;
  }
}
