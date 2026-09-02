import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  console.log('Seeding Playxera database...');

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

  // Seed sample game rules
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

  const footballId = sportsMap.get('football');
  if (footballId) {
    const footballRules = [
      {
        title: 'Offside Rule',
        description: 'A player is in an offside position if they are nearer to their opponents goal line than both the ball and the second-last opponent when the ball is passed.',
        ruleType: 'FOUL_PENALTY',
      },
      {
        title: 'Substitution Limit',
        description: 'Each team is allowed up to 5 substitutions during regulation time.',
        ruleType: 'FORMAT',
      },
    ];

    for (const rule of footballRules) {
      const existing = await prisma.gameRule.findFirst({
        where: { sportId: footballId, title: rule.title },
      });
      if (!existing) {
        await prisma.gameRule.create({
          data: {
            sportId: footballId,
            ...rule,
          },
        });
      }
    }
  }

  // Seed sample achievements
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
      sportId: footballId,
      name: 'Hat-Trick Hero',
      description: 'Score 3 goals in a single football match.',
      criteriaType: 'GOALS',
      criteriaValue: 3,
      icon: 'achievement-hattrick',
    },
    {
      sportId: null, // Global achievement
      name: 'First Victory',
      description: 'Win your first match in Playxera.',
      criteriaType: 'MATCH_WIN',
      criteriaValue: 1,
      icon: 'achievement-win',
    },
    {
      sportId: null,
      name: 'Consistent Player',
      description: 'Play 10 matches on the platform.',
      criteriaType: 'MATCHES_PLAYED',
      criteriaValue: 10,
      icon: 'achievement-streak',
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

  console.log('Seeded game rules and achievements successfully.');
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
