const { PrismaClient, Role } = require('@prisma/client');
const bcrypt = require('bcryptjs');

const prisma = new PrismaClient();

async function main() {
  const playerPass = await bcrypt.hash('Player@123456', 10);
  const groundPass = await bcrypt.hash('Ground@123456', 10);

  const player = await prisma.user.upsert({
    where: { email: 'player@playxera.com' },
    update: {
      passwordHash: playerPass,
      isActive: true,
      isVerified: true,
      role: Role.PLAYER,
    },
    create: {
      name: 'Rahul Sharma',
      email: 'player@playxera.com',
      mobile: '9876500001',
      passwordHash: playerPass,
      role: Role.PLAYER,
      isActive: true,
      isVerified: true,
      onboardingCompleted: true,
      preferredSports: ['Cricket', 'Football'],
      playerProfile: {
        create: {
          city: 'Jaipur',
          state: 'Rajasthan',
          country: 'India',
          preferredSport: 'Cricket',
          primaryPosition: 'Batsman',
        },
      },
      wallet: {
        create: {
          balance: 5000,
          currency: 'INR',
        },
      },
    },
  });
  console.log('Player user ready:', player.email);

  const groundOwner = await prisma.user.upsert({
    where: { email: 'groundowner@playxera.com' },
    update: {
      passwordHash: groundPass,
      isActive: true,
      isVerified: true,
      role: Role.GROUND_OWNER,
    },
    create: {
      name: 'Vikram Singh',
      email: 'groundowner@playxera.com',
      mobile: '9876500002',
      passwordHash: groundPass,
      role: Role.GROUND_OWNER,
      isActive: true,
      isVerified: true,
      onboardingCompleted: true,
      wallet: {
        create: {
          balance: 10000,
          currency: 'INR',
        },
      },
    },
  });
  console.log('Ground Owner user ready:', groundOwner.email);

  const kPass = await bcrypt.hash('.', 10);
  const kUser = await prisma.user.upsert({
    where: { email: 'k@gmail.com' },
    update: {
      passwordHash: kPass,
      isActive: true,
      isVerified: true,
      role: Role.PLAYER,
    },
    create: {
      name: 'Player K',
      email: 'k@gmail.com',
      mobile: '9876599999',
      passwordHash: kPass,
      role: Role.PLAYER,
      isActive: true,
      isVerified: true,
      onboardingCompleted: true,
      preferredSports: ['Cricket', 'Football'],
      playerProfile: {
        create: {
          city: 'Jaipur',
          state: 'Rajasthan',
          country: 'India',
          preferredSport: 'Cricket',
          primaryPosition: 'All-Rounder',
        },
      },
      wallet: {
        create: {
          balance: 5000,
          currency: 'INR',
        },
      },
    },
  });
  console.log('User k@gmail.com ready:', kUser.email);

  console.log('All demo accounts seeded successfully!');
}

main()
  .catch((e) => {
    console.error('Error seeding demo accounts:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
