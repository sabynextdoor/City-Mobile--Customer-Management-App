import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  await prisma.shopSettings.upsert({
    where: { id: '1' },
    update: {},
    create: {
      id: '1',
      shopName: 'CITY MOBILE',
      ownerName: 'Shop Owner',
      phoneNumber: '9876543210',
      address: 'Main Market, Example City',
      email: 'shop@citymobile.example',
      upiId: 'citymobile@upi',
      gstin: 'GSTIN0000000',
    },
  });
  console.log('✓ Shop settings seeded');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
