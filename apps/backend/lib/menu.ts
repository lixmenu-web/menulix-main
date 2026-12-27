import { prisma } from "@/lib/prisma";

const sortByOrder = { sortOrder: "asc" as const };

export async function getPublicMenuTree(restaurantId: string, includeItems: boolean) {
  const sections = await prisma.section.findMany({
    where: { restaurantId, isActive: true },
    orderBy: sortByOrder,
    include: {
      categories: {
        where: { isActive: true },
        orderBy: sortByOrder,
        include: includeItems
          ? {
              items: {
                where: { isActive: true },
                orderBy: sortByOrder,
              },
            }
          : undefined,
      },
    },
  });

  return sections.map((section) => ({
    id: section.id,
    nameKu: section.nameKu,
    nameEn: section.nameEn,
    nameAr: section.nameAr,
    sortOrder: section.sortOrder,
    isActive: section.isActive,
    categories: section.categories.map((category) => ({
      id: category.id,
      sectionId: category.sectionId,
      nameKu: category.nameKu,
      nameEn: category.nameEn,
      nameAr: category.nameAr,
      imageMediaId: category.imageMediaId,
      imageR2Key: category.imageR2Key,
      imageR2Url: category.imageR2Url,
      sortOrder: category.sortOrder,
      isActive: category.isActive,
      ...("items" in category
        ? {
            items: (category.items as Array<{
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
            }>).map(serializePublicItem),
          }
        : {}),
    })),
  }));
}

export function serializePublicItem(item: {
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
}) {
  return {
    id: item.id,
    categoryId: item.categoryId,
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
  };
}

export async function getAdminMenuTree(restaurantId: string) {
  const sections = await prisma.section.findMany({
    where: { restaurantId },
    orderBy: sortByOrder,
    include: {
      categories: {
        orderBy: sortByOrder,
        include: {
          items: { orderBy: sortByOrder },
        },
      },
    },
  });
  return sections;
}

export async function getItemAdvancedOptions(itemId: string, restaurantId: string, activeOnly: boolean) {
  const groups = await prisma.advancedOptionGroup.findMany({
    where: {
      itemId,
      restaurantId,
      ...(activeOnly ? { isActive: true } : {}),
    },
    orderBy: sortByOrder,
    include: {
      options: {
        where: activeOnly ? { isActive: true } : undefined,
        orderBy: sortByOrder,
      },
    },
  });
  const levels = await prisma.itemLevel.findMany({
    where: {
      itemId,
      restaurantId,
      ...(activeOnly ? { isActive: true } : {}),
    },
    orderBy: sortByOrder,
  });
  return { groups, levels };
}

export async function itemHasAdvancedOptions(itemId: string, restaurantId: string) {
  const [groups, levels] = await Promise.all([
    prisma.advancedOptionGroup.count({ where: { itemId, restaurantId, isActive: true } }),
    prisma.itemLevel.count({ where: { itemId, restaurantId, isActive: true } }),
  ]);
  return groups + levels > 0;
}

export async function nextSortOrder(
  model: "section" | "category" | "item" | "group" | "option" | "level",
  where: Record<string, string>,
) {
  if (model === "section") {
    const last = await prisma.section.findFirst({ where, orderBy: { sortOrder: "desc" } });
    return (last?.sortOrder ?? -1) + 1;
  }
  if (model === "category") {
    const last = await prisma.category.findFirst({ where, orderBy: { sortOrder: "desc" } });
    return (last?.sortOrder ?? -1) + 1;
  }
  if (model === "item") {
    const last = await prisma.item.findFirst({ where, orderBy: { sortOrder: "desc" } });
    return (last?.sortOrder ?? -1) + 1;
  }
  if (model === "group") {
    const last = await prisma.advancedOptionGroup.findFirst({ where, orderBy: { sortOrder: "desc" } });
    return (last?.sortOrder ?? -1) + 1;
  }
  if (model === "option") {
    const last = await prisma.advancedOption.findFirst({ where, orderBy: { sortOrder: "desc" } });
    return (last?.sortOrder ?? -1) + 1;
  }
  const last = await prisma.itemLevel.findFirst({ where, orderBy: { sortOrder: "desc" } });
  return (last?.sortOrder ?? -1) + 1;
}

export function requireNames(body: Record<string, unknown>, fields: string[]) {
  for (const field of fields) {
    if (typeof body[field] !== "string" || !(body[field] as string).trim()) {
      return `${field} is required`;
    }
  }
  return null;
}
