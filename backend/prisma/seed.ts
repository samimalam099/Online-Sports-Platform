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

  // 3. Seed Grounds
  const groundsData = [
    {
      name: 'Apex Sports Turf',
      slug: 'apex-sports-turf',
      city: 'Mumbai',
      state: 'Maharashtra',
      address: 'Andheri East, Mumbai, Maharashtra 400069',
      groundType: 'OUTDOOR',
      pricePerHour: 1200.0,
      description: 'Premium FIFA-standard synthetic turf ground for football and Box Cricket.',
      facilities: ['Floodlights', 'Changing Rooms', 'Drinking Water', 'Parking'],
    },
    {
      name: 'Metro Badminton Hub',
      slug: 'metro-badminton-hub',
      city: 'Mumbai',
      state: 'Maharashtra',
      address: 'Bandra West, Mumbai, Maharashtra 400050',
      groundType: 'INDOOR',
      pricePerHour: 600.0,
      description: 'Air-conditioned wooden indoor badminton courts with BWF approved flooring.',
      facilities: ['AC', 'Locker Rooms', 'Pro Shop', 'Cafe'],
    },
    {
      name: 'Bengaluru Sports Complex',
      slug: 'bengaluru-sports-complex',
      city: 'Bengaluru',
      state: 'Karnataka',
      address: 'Koramangala 4th Block, Bengaluru, Karnataka 560034',
      groundType: 'OUTDOOR',
      pricePerHour: 1500.0,
      description: 'Multi-sport turf arena with cricket pitch nets and football turf.',
      facilities: ['Floodlights', 'Shower', 'Equipment Rental'],
    },
  ];

  for (const g of groundsData) {
    await prisma.ground.upsert({
      where: { slug: g.slug },
      update: {
        name: g.name,
        city: g.city,
        state: g.state,
        pricePerHour: g.pricePerHour,
      },
      create: g,
    });
  }

  // 4. Seed Academies
  const academyData = {
    academyName: 'Playxera Champion Academy',
    slug: 'playxera-champion-academy',
    description: 'Premier sports academy offering professional coaching in Cricket & Football.',
    phone: '9876543210',
    email: 'academy@playxera.com',
    address: 'Bandra Sports Complex, Mumbai',
    city: 'Mumbai',
    state: 'Maharashtra',
    country: 'India',
    openingTime: '06:00 AM',
    closingTime: '09:00 PM',
    verificationStatus: 'VERIFIED' as const,
    requiresApproval: false,
    isActive: true,
    ownerId: adminUser.id,
  };

  await prisma.academy.upsert({
    where: { slug: academyData.slug },
    update: {
      academyName: academyData.academyName,
      verificationStatus: academyData.verificationStatus,
    },
    create: academyData,
  });

  console.log(`Seeded master sports, grounds, and academy data successfully.`);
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
