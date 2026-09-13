import { PrismaClient, Role } from '@prisma/client';
import * as bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  console.log('Seeding Playxera database...');

  // 1. Seed Default Admin User
  const passwordHash = await bcrypt.hash('Admin@123456', 10);
  const adminUser = await prisma.user.upsert({
    where: { email: 'admin@playxera.com' },
    update: {
      passwordHash,
      role: Role.ADMIN,
      isActive: true,
      isVerified: true,
    },
    create: {
      name: 'System Admin',
      email: 'admin@playxera.com',
      mobile: '9999999999',
      passwordHash,
      role: Role.ADMIN,
      isActive: true,
      isVerified: true,
    },
  });

  console.log(`Default Admin created: ${adminUser.email}`);

  // 2. Seed Master Sports Data
  const sportsData = [
    {
      name: 'Cricket',
      slug: 'cricket',
      description: 'Bat-and-ball game played between two teams of eleven players.',
      icon: 'cricket-ball',
    },
    {
      name: 'Tennis',
      slug: 'tennis',
      description: 'Racket sport played individually against a single opponent or between two teams of two players.',
      icon: 'tennis-racket',
    },
    {
      name: 'Football',
      slug: 'football',
      description: 'Team sport played with a spherical ball between two teams of 11 players.',
      icon: 'soccer-ball',
    },
    {
      name: 'Badminton',
      slug: 'badminton',
      description: 'Racket sport played using racquets to hit a shuttlecock across a net.',
      icon: 'shuttlecock',
    },
    {
      name: 'Basketball',
      slug: 'basketball',
      description: 'Team sport in which two teams score points by throwing a ball through a hoop.',
      icon: 'basketball',
    },
    {
      name: 'Volleyball',
      slug: 'volleyball',
      description: 'Team sport in which two teams of six players are separated by a net.',
      icon: 'volleyball',
    },
    {
      name: 'Table Tennis',
      slug: 'table-tennis',
      description: 'Sport in which two or four players hit a lightweight ball back and forth across a table using small rackets.',
      icon: 'ping-pong',
    },
    {
      name: 'Hockey',
      slug: 'hockey',
      description: 'Sport in which two teams play against each other by trying to maneuver a ball or puck into the opponent goal.',
      icon: 'hockey-stick',
    },
    {
      name: 'Kabaddi',
      slug: 'kabaddi',
      description: 'Contact team sport played between two teams of seven players.',
      icon: 'kabaddi',
    },
  ];

  for (const s of sportsData) {
    await prisma.sport.upsert({
      where: { slug: s.slug },
      update: {
        name: s.name,
        description: s.description,
        icon: s.icon,
      },
      create: s,
    });
  }

  console.log(`Seeded ${sportsData.length} master sports successfully.`);
  console.log('Clean database seeding completed successfully.');
}

main()
  .catch((e) => {
    console.error('Error during seeding:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
