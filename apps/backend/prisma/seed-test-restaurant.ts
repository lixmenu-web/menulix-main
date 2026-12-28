import bcrypt from "bcryptjs";
import { PrismaClient } from "@prisma/client";

const TEST_RESTAURANT_SLUG = "menulix-test";
const TEST_RESTAURANT_NAME = "Menulix Test Restaurant";
const TEST_ADMIN_DISPLAY_NAME = "Menulix Test Admin";
const TEST_ADMIN_PIN = "1234";
const BCRYPT_SALT_ROUNDS = 10;

const prisma = new PrismaClient();

async function main() {
  if (process.env.NODE_ENV === "production" && process.env.ALLOW_TEST_SEED !== "true") {
    throw new Error(
      "Refusing to run test seed in production. Set ALLOW_TEST_SEED=true only if you explicitly intend to seed this database.",
    );
  }

  const restaurant = await prisma.restaurant.upsert({
    where: { slug: TEST_RESTAURANT_SLUG },
    update: {},
    create: {
      slug: TEST_RESTAURANT_SLUG,
      nameEn: TEST_RESTAURANT_NAME,
      nameKu: TEST_RESTAURANT_NAME,
      nameAr: TEST_RESTAURANT_NAME,
    },
    select: { id: true, slug: true, nameEn: true },
  });

  await Promise.all([
    prisma.uiSettings.upsert({
      where: { restaurantId: restaurant.id },
      update: {},
      create: { restaurantId: restaurant.id },
    }),
    prisma.theme.upsert({
      where: { restaurantId: restaurant.id },
      update: {},
      create: { restaurantId: restaurant.id },
    }),
  ]);

  const pinHash = await bcrypt.hash(TEST_ADMIN_PIN, BCRYPT_SALT_ROUNDS);
  const existingAdmin = await prisma.adminUser.findFirst({
    where: {
      restaurantId: restaurant.id,
      displayName: TEST_ADMIN_DISPLAY_NAME,
    },
    select: { id: true },
  });

  const admin = existingAdmin
    ? await prisma.adminUser.update({
      where: { id: existingAdmin.id },
      data: { pinHash, isActive: true },
      select: { id: true, displayName: true, isActive: true },
    })
    : await prisma.adminUser.create({
      data: {
        restaurantId: restaurant.id,
        displayName: TEST_ADMIN_DISPLAY_NAME,
        pinHash,
        isActive: true,
      },
      select: { id: true, displayName: true, isActive: true },
    });

  const pinVerified = await bcrypt.compare(TEST_ADMIN_PIN, pinHash);
  if (!pinVerified) {
    throw new Error("Bcrypt hash verification failed.");
  }

  console.log("Test restaurant seed completed:", {
    restaurantId: restaurant.id,
    slug: restaurant.slug,
    nameEn: restaurant.nameEn,
    adminId: admin.id,
    adminDisplayName: admin.displayName,
    adminIsActive: admin.isActive,
    action: existingAdmin ? "updated" : "created",
  });
}

main()
  .then(async () => {
    await prisma.$disconnect();
  })
  .catch(async (error) => {
    console.error("Test restaurant seed failed:", error);
    await prisma.$disconnect();
    process.exit(1);
  });
