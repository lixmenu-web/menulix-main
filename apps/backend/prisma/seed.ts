import { PrismaClient } from "@prisma/client";

const prisma = new PrismaClient();

async function main() {
  await prisma.platformSettings.upsert({
    where: { id: "platform-1" },
    update: {},
    create: { id: "platform-1" },
  });

  await prisma.fallbackSettings.upsert({
    where: { id: "fallback-1" },
    update: {},
    create: { id: "fallback-1" },
  });
}

main()
  .then(async () => {
    await prisma.$disconnect();
  })
  .catch(async (error) => {
    console.error(error);
    await prisma.$disconnect();
    process.exit(1);
  });
