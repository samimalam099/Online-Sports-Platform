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

  console.log('Seeding completed.');
}

main()
  .catch((e) => {
    console.error('Error during seeding:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
