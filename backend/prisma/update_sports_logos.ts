import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

const sportIcons: Record<string, string> = {
  football: '/public/sports/football.png',
  badminton: '/public/sports/badminton.png',
  cricket: '/public/sports/cricket.png',
  'box-cricket': '/public/sports/box_cricket.png',
  'tennis-ball-cricket': '/public/sports/box_cricket.png',
  'leather-ball-cricket': '/public/sports/cricket_nets.png',
  'cricket-nets': '/public/sports/cricket_nets.png',
  'table-tennis': '/public/sports/table_tennis.png',
  golf: '/public/sports/golf.png',
  squash: '/public/sports/squash.png',
  billiard: '/public/sports/billiard.png',
  snooker: '/public/sports/billiard.png',
  'motor-sport': '/public/sports/motor_sport.png',
  motorsport: '/public/sports/motor_sport.png',
  padel: '/public/sports/padel.png',
  pickleball: '/public/sports/pickleball.png',
  swimming: '/public/sports/swimming.png',
  basketball: '/public/sports/basketball.png',
  volleyball: '/public/sports/volleyball.png',
  tennis: '/public/sports/tennis.png',
  hockey: '/public/sports/hockey.png',
  kabaddi: '/public/sports/kabaddi.png',
  'kho-kho': '/public/sports/kho_kho.png',
  athletics: '/public/sports/athletics.png',
  boxing: '/public/sports/boxing.png',
  mma: '/public/sports/mma.png',
  wrestling: '/public/sports/wrestling.png',
  archery: '/public/sports/archery.png',
  shooting: '/public/sports/shooting.png',
  handball: '/public/sports/handball.png',
  rugby: '/public/sports/rugby.png',
  chess: '/public/sports/chess.png',
  cycling: '/public/sports/cycling.png',
  skating: '/public/sports/skating.png',
  esports: '/public/sports/esports.png',
  fitness: '/public/sports/fitness.png',
  yoga: '/public/sports/yoga.png',
};

async function main() {
  const sports = await prisma.sport.findMany();
  console.log(`Found ${sports.length} sports in database`);

  for (const s of sports) {
    const slug = s.slug.toLowerCase().trim();
    let logoPath = sportIcons[slug];

    if (!logoPath) {
      // Try partial match
      for (const [key, path] of Object.entries(sportIcons)) {
        if (slug.includes(key) || key.includes(slug)) {
          logoPath = path;
          break;
        }
      }
    }

    if (!logoPath) {
      logoPath = '/public/sports/custom_game.png';
    }

    const iconKey = slug.replace(/-/g, '_');
    await prisma.sport.update({
      where: { id: s.id },
      data: {
        icon: iconKey,
        imageUrl: logoPath,
      },
    });
    console.log(`Updated ${s.name} (${s.slug}) -> ${logoPath}`);
  }

  // Also check if Box Cricket, Billiards, Padel or Motor Sport exist, if not create or ensure they are present
  const neededSports = [
    { name: 'Box Cricket', slug: 'box-cricket', icon: 'box_cricket', imageUrl: '/public/sports/box_cricket.png', isTeamSport: true },
    { name: 'Cricket Nets', slug: 'cricket-nets', icon: 'cricket_nets', imageUrl: '/public/sports/cricket_nets.png', isTeamSport: true },
    { name: 'Billiard', slug: 'billiard', icon: 'billiard', imageUrl: '/public/sports/billiard.png', isTeamSport: false },
    { name: 'Motor Sport', slug: 'motor-sport', icon: 'motor_sport', imageUrl: '/public/sports/motor_sport.png', isTeamSport: false },
  ];

  for (const ns of neededSports) {
    const existing = await prisma.sport.findFirst({
      where: { OR: [{ slug: ns.slug }, { name: ns.name }] },
    });
    if (!existing) {
      await prisma.sport.create({
        data: {
          name: ns.name,
          slug: ns.slug,
          icon: ns.icon,
          imageUrl: ns.imageUrl,
          isTeamSport: ns.isTeamSport,
          description: `${ns.name} sports tournaments and venue bookings`,
        },
      });
      console.log(`Created sport: ${ns.name}`);
    }
  }

  console.log('All sports logos successfully updated!');
}

main()
  .catch((e) => console.error(e))
  .finally(() => prisma.$disconnect());
