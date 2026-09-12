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

  // 2. Seed Sports Data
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

  const sportsMap = new Map<string, string>();

  for (const s of sportsData) {
    const sport = await prisma.sport.upsert({
      where: { slug: s.slug },
      update: {
        name: s.name,
        description: s.description,
        icon: s.icon,
      },
      create: s,
    });
    sportsMap.set(s.slug, sport.id);
  }

  console.log(`Seeded ${sportsData.length} sports successfully.`);

  // 3. Seed Sample Game Rules
  const cricketId = sportsMap.get('cricket');
  if (cricketId) {
    const cricketRules = [
      {
        title: 'LBW (Leg Before Wicket)',
        description: 'A batsman is out LBW if the ball pitched in line or outside off-stump and would hit the wickets.',
        ruleType: 'FOUL_PENALTY',
      },
      {
        title: 'Powerplay Format',
        description: 'Mandatory fielding restrictions during the first 6 overs in T20 matches.',
        ruleType: 'FORMAT',
      },
    ];

    for (const rule of cricketRules) {
      const existing = await prisma.gameRule.findFirst({
        where: { sportId: cricketId, title: rule.title },
      });
      if (!existing) {
        await prisma.gameRule.create({
          data: {
            sportId: cricketId,
            ...rule,
          },
        });
      }
    }
  }

  // 4. Seed Sample Achievements
  const sampleAchievements = [
    {
      sportId: cricketId,
      name: 'Century Striker',
      description: 'Score 100 runs in a single cricket match.',
      criteriaType: 'RUNS',
      criteriaValue: 100,
      icon: 'achievement-century',
    },
    {
      sportId: cricketId,
      name: 'Five-Wicket Haul',
      description: 'Take 5 wickets in a single cricket match.',
      criteriaType: 'WICKETS',
      criteriaValue: 5,
      icon: 'achievement-wicket',
    },
    {
      sportId: null,
      name: 'First Victory',
      description: 'Win your first match in Playxera.',
      criteriaType: 'MATCH_WIN',
      criteriaValue: 1,
      icon: 'achievement-win',
    },
  ];

  for (const ach of sampleAchievements) {
    const existing = await prisma.achievement.findFirst({
      where: { name: ach.name },
    });
    if (!existing) {
      await prisma.achievement.create({
        data: ach,
      });
    }
  }

  // 5. Seed Sample Bookings
  const sampleBookings = [
    {
      userId: adminUser.id,
      bookingType: 'GROUND' as const,
      title: 'Turf Cricket Ground Slot #1',
      venueName: 'Playxera Arena Turf A',
      city: 'Mumbai',
      bookingDate: new Date(),
      startTime: '06:00 PM',
      endTime: '08:00 PM',
      amount: 1500,
      status: 'CONFIRMED' as const,
    },
    {
      userId: adminUser.id,
      bookingType: 'ACADEMY_SESSION' as const,
      title: 'Pro Cricket Coaching Session',
      venueName: 'National Cricket Academy',
      city: 'Delhi',
      bookingDate: new Date(),
      startTime: '07:00 AM',
      endTime: '09:00 AM',
      amount: 2500,
      status: 'CONFIRMED' as const,
    },
  ];

  for (const b of sampleBookings) {
    const existing = await prisma.booking.findFirst({ where: { title: b.title } });
    if (!existing) {
      await prisma.booking.create({ data: b });
    }
  }

  // 6. Seed Sample Marketplace Products
  const sampleProducts = [
    {
      name: 'Kookaburra Willow Cricket Bat',
      category: 'Cricket',
      price: 4999,
      stock: 15,
      imageUrl: 'https://images.unsplash.com/photo-1531415074968-036ba1b575da?w=500',
      description: 'Grade 1 English Willow cricket bat with premium rubber grip.',
      status: 'ACTIVE' as const,
    },
    {
      name: 'Wilson Pro Tennis Racket',
      category: 'Tennis',
      price: 8999,
      stock: 8,
      imageUrl: 'https://images.unsplash.com/photo-1622279457486-62dcc4a431d6?w=500',
      description: 'Professional graphite tennis racquet engineered for precision spin.',
      status: 'ACTIVE' as const,
    },
  ];

  for (const p of sampleProducts) {
    const existing = await prisma.product.findFirst({ where: { name: p.name } });
    if (!existing) {
      await prisma.product.create({ data: p });
    }
  }

  // 7. Seed Additional Roles (Organizer, Coach, Player)
  const organizerUser = await prisma.user.upsert({
    where: { email: 'organizer@playxera.com' },
    update: { isActive: true, isVerified: true },
    create: {
      name: 'Pro Event Organizer',
      email: 'organizer@playxera.com',
      mobile: '9876543210',
      passwordHash,
      role: Role.ORGANIZER,
      isActive: true,
      isVerified: true,
      organizerProfile: {
        create: {
          organizationName: 'Playxera Arena League Ltd',
          city: 'Mumbai',
          state: 'Maharashtra',
          country: 'India',
          description: 'Official sports event organizer in Mumbai.',
          verificationStatus: 'VERIFIED',
        },
      },
    },
  });

  const coachUser = await prisma.user.upsert({
    where: { email: 'coach.rahul@playxera.com' },
    update: { isActive: true, isVerified: true },
    create: {
      name: 'Rahul Sharma',
      email: 'coach.rahul@playxera.com',
      mobile: '9876543211',
      passwordHash,
      role: Role.COACH,
      isActive: true,
      isVerified: true,
      coachProfile: {
        create: {
          specialization: 'Cricket & Batting Technique',
          experienceYears: 8,
          qualification: 'BCCI Level 2 Certified Coach',
          city: 'Mumbai',
          state: 'Maharashtra',
          country: 'India',
          bio: 'Ex-first class cricketer specializing in junior and senior elite batting.',
          ratingAverage: 4.9,
          totalReviews: 42,
          isAvailable: true,
          verificationStatus: 'VERIFIED',
        },
      },
    },
  });

  const playerUser = await prisma.user.upsert({
    where: { email: 'player.virat@playxera.com' },
    update: { isActive: true, isVerified: true },
    create: {
      name: 'Virat Player',
      email: 'player.virat@playxera.com',
      mobile: '9876543212',
      passwordHash,
      role: Role.PLAYER,
      isActive: true,
      isVerified: true,
      playerProfile: {
        create: {
          gender: 'Male',
          city: 'Mumbai',
          state: 'Maharashtra',
          country: 'India',
          preferredSport: 'Cricket',
          experience: 'Advanced',
          bio: 'Top order batsman and athletic fielder.',
        },
      },
    },
  });

  // 8. Seed Academy Data
  const existingAcademy = await prisma.academy.findFirst({ where: { slug: 'royal-sports-academy' } });
  if (!existingAcademy) {
    await prisma.academy.create({
      data: {
        ownerId: organizerUser.id,
        academyName: 'Royal Sports Academy',
        slug: 'royal-sports-academy',
        description: 'State of the art multisport training facility with floodlights and turf courts.',
        phone: '02228990011',
        email: 'info@royalsports.com',
        address: 'Bandra West Sports Complex',
        city: 'Mumbai',
        state: 'Maharashtra',
        country: 'India',
        verificationStatus: 'VERIFIED',
        isActive: true,
      },
    });
  }

  // 9. Seed Match & Tournament Data
  const existingMatch = await prisma.match.findFirst({ where: { title: 'Mumbai T20 Super Clash' } });
  if (!existingMatch && cricketId) {
    await prisma.match.create({
      data: {
        sportId: cricketId,
        organizerId: organizerUser.id,
        title: 'Mumbai T20 Super Clash',
        description: 'Weekend high stakes T20 tournament match.',
        matchType: 'TOURNAMENT',
        venue: 'Wankhede Turf Ground',
        city: 'Mumbai',
        scheduledAt: new Date(Date.now() + 86400000 * 3),
        maxPlayers: 22,
        status: 'UPCOMING',
      },
    });
  }

  const existingTournament = await prisma.tournament.findFirst({ where: { slug: 'playxera-premier-cup-2026' } });
  if (!existingTournament && cricketId) {
    await prisma.tournament.create({
      data: {
        name: 'Playxera Premier Cup 2026',
        slug: 'playxera-premier-cup-2026',
        description: 'Annual corporate and open cricket championship.',
        sportId: cricketId,
        organizerId: organizerUser.id,
        city: 'Mumbai',
        location: 'Mumbai Sports Hub',
        startDate: new Date(Date.now() + 86400000 * 7),
        endDate: new Date(Date.now() + 86400000 * 14),
        maxTeams: 16,
        entryFee: 5000,
        format: 'KNOCKOUT',
        status: 'REGISTRATION_OPEN',
      },
    });
  }

  // 10. Seed Sample Audit Logs
  const existingAudit = await prisma.auditLog.findFirst({ where: { action: 'SYSTEM_INITIALIZED' } });
  if (!existingAudit) {
    await prisma.auditLog.create({
      data: {
        adminId: adminUser.id,
        action: 'SYSTEM_INITIALIZED',
        resourceType: 'SYSTEM',
        metadata: { info: 'Playxera Admin Platform Database Initialized' },
        status: 'SUCCESS',
      },
    });
  }

  console.log('Comprehensive database seeding completed successfully.');
}

main()
  .catch((e) => {
    console.error('Error during seeding:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
