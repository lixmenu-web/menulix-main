-- CreateTable
CREATE TABLE "Restaurant" (
    "id" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "nameKu" TEXT NOT NULL,
    "nameEn" TEXT NOT NULL,
    "nameAr" TEXT NOT NULL,
    "logoMediaId" TEXT,
    "footerLogoMediaId" TEXT,
    "welcomeBackgroundMediaId" TEXT,
    "logoR2Key" TEXT,
    "logoR2Url" TEXT,
    "footerLogoR2Key" TEXT,
    "footerLogoR2Url" TEXT,
    "welcomeBgR2Key" TEXT,
    "welcomeBgR2Url" TEXT,
    "welcomeBgMimeType" TEXT,
    "welcomeOverlayColor" TEXT NOT NULL DEFAULT '#000000',
    "welcomeOverlayOpacity" DOUBLE PRECISION NOT NULL DEFAULT 0.5,
    "welcomeTextEn" TEXT,
    "googleMapsUrl" TEXT,
    "phoneNumber" TEXT,
    "instagramUrl" TEXT,
    "snapchatUrl" TEXT,
    "tiktokUrl" TEXT,
    "service_charge_percent" DOUBLE PRECISION DEFAULT 0,
    "menuTemplateId" TEXT NOT NULL DEFAULT 'classic',
    "brandColors" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Restaurant_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PageView" (
    "id" TEXT NOT NULL,
    "restaurantId" TEXT NOT NULL,
    "page" TEXT NOT NULL,
    "day" DATE NOT NULL,
    "count" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "PageView_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Section" (
    "id" TEXT NOT NULL,
    "restaurantId" TEXT NOT NULL,
    "nameKu" TEXT NOT NULL,
    "nameEn" TEXT NOT NULL,
    "nameAr" TEXT NOT NULL,
    "nameArManual" BOOLEAN NOT NULL DEFAULT true,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Section_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Category" (
    "id" TEXT NOT NULL,
    "sectionId" TEXT NOT NULL,
    "restaurantId" TEXT NOT NULL,
    "nameKu" TEXT NOT NULL,
    "nameEn" TEXT NOT NULL,
    "nameAr" TEXT NOT NULL,
    "nameArManual" BOOLEAN NOT NULL DEFAULT true,
    "imageMediaId" TEXT,
    "imageR2Key" TEXT,
    "imageR2Url" TEXT,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Category_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Item" (
    "id" TEXT NOT NULL,
    "categoryId" TEXT NOT NULL,
    "restaurantId" TEXT NOT NULL,
    "nameKu" TEXT NOT NULL,
    "nameEn" TEXT NOT NULL,
    "nameAr" TEXT NOT NULL,
    "descriptionKu" TEXT,
    "descriptionEn" TEXT,
    "descriptionAr" TEXT,
    "nameArManual" BOOLEAN NOT NULL DEFAULT true,
    "descriptionArManual" BOOLEAN NOT NULL DEFAULT true,
    "price" DOUBLE PRECISION NOT NULL,
    "imageMediaId" TEXT,
    "imageR2Key" TEXT,
    "imageR2Url" TEXT,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Item_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AdvancedOptionGroup" (
    "id" TEXT NOT NULL,
    "itemId" TEXT NOT NULL,
    "restaurantId" TEXT NOT NULL,
    "nameKu" TEXT NOT NULL,
    "nameEn" TEXT NOT NULL,
    "nameAr" TEXT NOT NULL,
    "selectionMode" TEXT NOT NULL DEFAULT 'single',
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AdvancedOptionGroup_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AdvancedOption" (
    "id" TEXT NOT NULL,
    "groupId" TEXT NOT NULL,
    "restaurantId" TEXT NOT NULL,
    "nameKu" TEXT NOT NULL,
    "nameEn" TEXT NOT NULL,
    "nameAr" TEXT NOT NULL,
    "priceAdjustment" DOUBLE PRECISION,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AdvancedOption_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ItemLevel" (
    "id" TEXT NOT NULL,
    "itemId" TEXT NOT NULL,
    "restaurantId" TEXT NOT NULL,
    "nameKu" TEXT NOT NULL,
    "nameEn" TEXT NOT NULL,
    "nameAr" TEXT NOT NULL,
    "value" INTEGER NOT NULL,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ItemLevel_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Feedback" (
    "id" TEXT NOT NULL,
    "restaurantId" TEXT NOT NULL,
    "staffRating" INTEGER NOT NULL,
    "serviceRating" INTEGER NOT NULL,
    "hygieneRating" INTEGER NOT NULL,
    "satisfactionEmoji" TEXT,
    "phoneNumber" TEXT,
    "tableNumber" TEXT,
    "comment" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Feedback_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Media" (
    "id" TEXT NOT NULL,
    "mimeType" TEXT NOT NULL,
    "bytes" BYTEA NOT NULL,
    "size" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "restaurantId" TEXT,

    CONSTRAINT "Media_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "UiSettings" (
    "id" TEXT NOT NULL,
    "restaurantId" TEXT NOT NULL,
    "sectionTitleSize" INTEGER NOT NULL DEFAULT 22,
    "categoryTitleSize" INTEGER NOT NULL DEFAULT 16,
    "itemNameSize" INTEGER NOT NULL DEFAULT 14,
    "itemDescriptionSize" INTEGER NOT NULL DEFAULT 14,
    "itemPriceSize" INTEGER NOT NULL DEFAULT 16,
    "headerLogoSize" INTEGER NOT NULL DEFAULT 32,
    "bottomNavSectionSize" INTEGER NOT NULL DEFAULT 13,
    "bottomNavCategorySize" INTEGER NOT NULL DEFAULT 13,
    "currency" TEXT NOT NULL DEFAULT 'IQD',

    CONSTRAINT "UiSettings_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Theme" (
    "id" TEXT NOT NULL,
    "restaurantId" TEXT NOT NULL,
    "appBg" TEXT NOT NULL DEFAULT '#400810',
    "menu_background_r2_key" TEXT,
    "menu_background_r2_url" TEXT,
    "item_name_text_color" TEXT,
    "item_price_text_color" TEXT,
    "item_description_text_color" TEXT,
    "bottom_nav_section_name_color" TEXT,
    "category_name_color" TEXT,
    "header_footer_bg_color" TEXT,
    "glass_tint_color" TEXT,

    CONSTRAINT "Theme_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "FallbackSettings" (
    "id" TEXT NOT NULL DEFAULT 'fallback-1',
    "nameKu" TEXT NOT NULL DEFAULT '',
    "nameEn" TEXT NOT NULL DEFAULT 'Restaurant',
    "nameAr" TEXT NOT NULL DEFAULT '',
    "logoR2Url" TEXT,
    "welcomeBgR2Url" TEXT,
    "welcomeOverlayColor" TEXT NOT NULL DEFAULT '#000000',
    "welcomeOverlayOpacity" DOUBLE PRECISION NOT NULL DEFAULT 0.5,
    "welcomeTextEn" TEXT,
    "menuTemplateId" TEXT NOT NULL DEFAULT 'classic',
    "appBg" TEXT NOT NULL DEFAULT '#400810',
    "sectionTitleSize" INTEGER NOT NULL DEFAULT 22,
    "categoryTitleSize" INTEGER NOT NULL DEFAULT 16,
    "itemNameSize" INTEGER NOT NULL DEFAULT 14,
    "itemDescriptionSize" INTEGER NOT NULL DEFAULT 14,
    "itemPriceSize" INTEGER NOT NULL DEFAULT 16,
    "headerLogoSize" INTEGER NOT NULL DEFAULT 32,
    "bottomNavSectionSize" INTEGER NOT NULL DEFAULT 13,
    "bottomNavCategorySize" INTEGER NOT NULL DEFAULT 13,
    "currency" TEXT NOT NULL DEFAULT 'IQD',

    CONSTRAINT "FallbackSettings_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "admin_users" (
    "id" TEXT NOT NULL,
    "pin_hash" TEXT NOT NULL,
    "last_login_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,
    "restaurant_id" TEXT NOT NULL,
    "display_name" TEXT NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "admin_users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RestaurantAdmin" (
    "id" TEXT NOT NULL,
    "restaurantId" TEXT NOT NULL,
    "pinHash" TEXT NOT NULL,
    "name" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "lastLoginAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "RestaurantAdmin_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "platform_settings" (
    "id" TEXT NOT NULL DEFAULT 'platform-1',
    "footer_logo_r2_key" TEXT,
    "footer_logo_r2_url" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "platform_settings_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Restaurant_slug_key" ON "Restaurant"("slug");

-- CreateIndex
CREATE INDEX "PageView_restaurantId_day_idx" ON "PageView"("restaurantId", "day");

-- CreateIndex
CREATE UNIQUE INDEX "PageView_restaurantId_page_day_key" ON "PageView"("restaurantId", "page", "day");

-- CreateIndex
CREATE INDEX "Section_restaurantId_idx" ON "Section"("restaurantId");

-- CreateIndex
CREATE INDEX "Section_restaurantId_isActive_idx" ON "Section"("restaurantId", "isActive");

-- CreateIndex
CREATE INDEX "Category_restaurantId_idx" ON "Category"("restaurantId");

-- CreateIndex
CREATE INDEX "Category_sectionId_idx" ON "Category"("sectionId");

-- CreateIndex
CREATE INDEX "Category_sectionId_isActive_idx" ON "Category"("sectionId", "isActive");

-- CreateIndex
CREATE INDEX "Item_categoryId_idx" ON "Item"("categoryId");

-- CreateIndex
CREATE INDEX "Item_restaurantId_idx" ON "Item"("restaurantId");

-- CreateIndex
CREATE INDEX "AdvancedOptionGroup_itemId_idx" ON "AdvancedOptionGroup"("itemId");

-- CreateIndex
CREATE INDEX "AdvancedOptionGroup_restaurantId_idx" ON "AdvancedOptionGroup"("restaurantId");

-- CreateIndex
CREATE INDEX "AdvancedOptionGroup_itemId_isActive_sortOrder_idx" ON "AdvancedOptionGroup"("itemId", "isActive", "sortOrder");

-- CreateIndex
CREATE INDEX "AdvancedOption_groupId_idx" ON "AdvancedOption"("groupId");

-- CreateIndex
CREATE INDEX "AdvancedOption_restaurantId_idx" ON "AdvancedOption"("restaurantId");

-- CreateIndex
CREATE INDEX "AdvancedOption_groupId_isActive_sortOrder_idx" ON "AdvancedOption"("groupId", "isActive", "sortOrder");

-- CreateIndex
CREATE INDEX "ItemLevel_itemId_idx" ON "ItemLevel"("itemId");

-- CreateIndex
CREATE INDEX "ItemLevel_restaurantId_idx" ON "ItemLevel"("restaurantId");

-- CreateIndex
CREATE INDEX "ItemLevel_itemId_isActive_sortOrder_idx" ON "ItemLevel"("itemId", "isActive", "sortOrder");

-- CreateIndex
CREATE INDEX "Feedback_restaurantId_idx" ON "Feedback"("restaurantId");

-- CreateIndex
CREATE UNIQUE INDEX "UiSettings_restaurantId_key" ON "UiSettings"("restaurantId");

-- CreateIndex
CREATE UNIQUE INDEX "Theme_restaurantId_key" ON "Theme"("restaurantId");

-- CreateIndex
CREATE INDEX "admin_users_restaurant_id_idx" ON "admin_users"("restaurant_id");

-- CreateIndex
CREATE INDEX "RestaurantAdmin_restaurantId_idx" ON "RestaurantAdmin"("restaurantId");

-- AddForeignKey
ALTER TABLE "Restaurant" ADD CONSTRAINT "Restaurant_logoMediaId_fkey" FOREIGN KEY ("logoMediaId") REFERENCES "Media"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Restaurant" ADD CONSTRAINT "Restaurant_footerLogoMediaId_fkey" FOREIGN KEY ("footerLogoMediaId") REFERENCES "Media"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Restaurant" ADD CONSTRAINT "Restaurant_welcomeBackgroundMediaId_fkey" FOREIGN KEY ("welcomeBackgroundMediaId") REFERENCES "Media"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PageView" ADD CONSTRAINT "PageView_restaurantId_fkey" FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Section" ADD CONSTRAINT "Section_restaurantId_fkey" FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Category" ADD CONSTRAINT "Category_sectionId_fkey" FOREIGN KEY ("sectionId") REFERENCES "Section"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Category" ADD CONSTRAINT "Category_restaurantId_fkey" FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Category" ADD CONSTRAINT "Category_imageMediaId_fkey" FOREIGN KEY ("imageMediaId") REFERENCES "Media"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Item" ADD CONSTRAINT "Item_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "Category"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Item" ADD CONSTRAINT "Item_restaurantId_fkey" FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Item" ADD CONSTRAINT "Item_imageMediaId_fkey" FOREIGN KEY ("imageMediaId") REFERENCES "Media"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AdvancedOptionGroup" ADD CONSTRAINT "AdvancedOptionGroup_itemId_fkey" FOREIGN KEY ("itemId") REFERENCES "Item"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AdvancedOptionGroup" ADD CONSTRAINT "AdvancedOptionGroup_restaurantId_fkey" FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AdvancedOption" ADD CONSTRAINT "AdvancedOption_groupId_fkey" FOREIGN KEY ("groupId") REFERENCES "AdvancedOptionGroup"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AdvancedOption" ADD CONSTRAINT "AdvancedOption_restaurantId_fkey" FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ItemLevel" ADD CONSTRAINT "ItemLevel_itemId_fkey" FOREIGN KEY ("itemId") REFERENCES "Item"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ItemLevel" ADD CONSTRAINT "ItemLevel_restaurantId_fkey" FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Feedback" ADD CONSTRAINT "Feedback_restaurantId_fkey" FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Media" ADD CONSTRAINT "Media_restaurantId_fkey" FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "UiSettings" ADD CONSTRAINT "UiSettings_restaurantId_fkey" FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Theme" ADD CONSTRAINT "Theme_restaurantId_fkey" FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "admin_users" ADD CONSTRAINT "admin_users_restaurant_id_fkey" FOREIGN KEY ("restaurant_id") REFERENCES "Restaurant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RestaurantAdmin" ADD CONSTRAINT "RestaurantAdmin_restaurantId_fkey" FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id") ON DELETE CASCADE ON UPDATE CASCADE;
