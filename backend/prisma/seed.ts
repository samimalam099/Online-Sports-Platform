import { PrismaClient, Role } from '@prisma/client';
import * as bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  console.log('Cleaning existing demo data from database...');
  await prisma.tournamentRegistration.deleteMany({});
  await prisma.match.deleteMany({});
  await prisma.tournament.deleteMany({});
  await prisma.academyCoach.deleteMany({});
  await prisma.academySession.deleteMany({});
  await prisma.academyMembership.deleteMany({});
  await prisma.academySport.deleteMany({});
  await prisma.academy.deleteMany({});
  await prisma.ground.deleteMany({});
  await prisma.product.deleteMany({});
  await prisma.booking.deleteMany({});
  await prisma.notification.deleteMany({});
  await prisma.auditLog.deleteMany({});
  await prisma.coachProfile.deleteMany({});
  await prisma.playerProfile.deleteMany({});
  await prisma.organizerProfile.deleteMany({});
  await prisma.user.deleteMany({
    where: {
      email: {
        not: 'admin@playxera.com',
      },
    },
  });
  console.log('Database tables cleared of demo records.');

  console.log('Seeding Playxera database (Clean Production Mode)...');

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

  // 1b. Seed Default Coach User
  const coachPasswordHash = await bcrypt.hash('Coach@123456', 10);
  const coachUser = await prisma.user.upsert({
    where: { email: 'coach@playxera.com' },
    update: {
      passwordHash: coachPasswordHash,
      role: Role.COACH,
      isActive: true,
      isVerified: true,
    },
    create: {
      name: 'Alex Vance',
      email: 'coach@playxera.com',
      mobile: '9876543210',
      passwordHash: coachPasswordHash,
      role: Role.COACH,
      isActive: true,
      isVerified: true,
    },
  });

  await prisma.coachProfile.upsert({
    where: { userId: coachUser.id },
    update: {},
    create: {
      userId: coachUser.id,
      specialization: 'Badminton & Fitness',
      bio: 'Professional certified sports coach with 8+ years of coaching experience.',
      qualification: 'BWF Level 2 Certified Coach',
      experienceYears: 8,
      hourlyRate: 800,
      mode: 'BOTH',
      verificationStatus: 'VERIFIED',
      ratingAverage: 4.9,
      totalReviews: 24,
    },
  });

  console.log(`Default Coach created: ${coachUser.email}`);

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
      description: 'Racket sport played individually or doubles.',
      icon: 'tennis-racket',
    },
    {
      name: 'Football',
      slug: 'football',
      description: 'Team sport played with a spherical ball.',
      icon: 'soccer-ball',
    },
    {
      name: 'Badminton',
      slug: 'badminton',
      description: 'Racket sport played using shuttlecocks.',
      icon: 'shuttlecock',
    },
    {
      name: 'Basketball',
      slug: 'basketball',
      description: 'Team sport throwing ball through hoop.',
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
      description: 'Sport in which two or four players hit a lightweight ball back and forth.',
      icon: 'table-tennis',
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
  console.log(`Master sports seeded successfully.`);

  // 3. Seed Verified Sports Grounds with Real Coordinates
  const groundsData = [
    {
      name: 'Sawai Mansingh Cricket Ground',
      slug: 'sawai-mansingh-cricket-ground',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Janpath, Lal Kothi, Jaipur, Rajasthan 302005',
      latitude: 26.8920,
      longitude: 75.8050,
      groundType: 'OUTDOOR',
      pricePerHour: 1200,
      description: 'International quality cricket stadium with Floodlights, Turf pitch & Pavilion.',
      facilities: ['Floodlights', 'Parking', 'Changing Room', 'Turf Pitch', 'Pavilion'],
      images: ['https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?auto=format&fit=crop&w=600&q=80'],
      isActive: true,
    },
    {
      name: 'Jaipur Badminton & Turf Hub',
      slug: 'jaipur-badminton-turf-hub',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'C-Scheme, Ashok Nagar, Jaipur, Rajasthan 302001',
      latitude: 26.9124,
      longitude: 75.7873,
      groundType: 'INDOOR',
      pricePerHour: 600,
      description: 'Wooden floor badminton courts with BWF approved lighting and air ventilation.',
      facilities: ['Indoor Wooden Floor', 'A/C Lounge', 'Shower Rooms', 'Equipment Rental'],
      images: ['https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=600&q=80'],
      isActive: true,
    },
    {
      name: 'Chitrakoot Football & Turf Arena',
      slug: 'chitrakoot-football-turf-arena',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Sector 5, Chitrakoot, Vaishali Nagar, Jaipur 302021',
      latitude: 26.8850,
      longitude: 75.7420,
      groundType: 'OUTDOOR',
      pricePerHour: 1000,
      description: '5-a-side synthetic turf football arena open 24x7 with night lighting.',
      facilities: ['FIFA Approved Turf', 'Night Floodlights', 'Snack Bar', 'Locker Rooms'],
      images: ['https://images.unsplash.com/photo-1511886929837-354d827aae26?auto=format&fit=crop&w=600&q=80'],
      isActive: true,
    },
    {
      name: 'Jawaharlal Nehru Stadium',
      slug: 'jawaharlal-nehru-stadium-delhi',
      city: 'Delhi',
      state: 'Delhi',
      country: 'India',
      address: 'Pragati Vihar, New Delhi, Delhi 110003',
      latitude: 28.5828,
      longitude: 77.2344,
      groundType: 'OUTDOOR',
      pricePerHour: 2000,
      description: 'Multi-purpose stadium featuring synthetic athletics track and football ground.',
      facilities: ['Synthetic Track', 'VIP Lounge', 'Security', 'Press Box'],
      images: ['https://images.unsplash.com/photo-1508098682722-e99c43a406b2?auto=format&fit=crop&w=600&q=80'],
      isActive: true,
    },
    {
      name: 'Wankhede Sports Complex',
      slug: 'wankhede-sports-complex-mumbai',
      city: 'Mumbai',
      state: 'Maharashtra',
      country: 'India',
      address: 'Churchgate, Mumbai, Maharashtra 400020',
      latitude: 18.9389,
      longitude: 72.8258,
      groundType: 'OUTDOOR',
      pricePerHour: 2500,
      description: 'Iconic sports venue in South Mumbai.',
      facilities: ['Turf Pitch', 'Floodlights', 'Medical Room', 'Cafeteria'],
      images: ['https://images.unsplash.com/photo-1531415074968-036ba1b575da?auto=format&fit=crop&w=600&q=80'],
      isActive: true,
    },
  ];

  for (const g of groundsData) {
    await prisma.ground.upsert({
      where: { slug: g.slug },
      update: g,
      create: g,
    });
  }
  console.log(`Sports grounds seeded successfully.`);

  // 4. Seed Verified Academies with Real Coordinates
  const academyUser = await prisma.user.upsert({
    where: { email: 'academy.owner@playxera.com' },
    update: {},
    create: {
      name: 'Jaipur Sports Academy Owner',
      email: 'academy.owner@playxera.com',
      mobile: '9829012345',
      passwordHash,
      role: Role.ORGANIZER,
      isActive: true,
      isVerified: true,
    },
  });

  const academiesData = [
    {
      ownerId: academyUser.id,
      academyName: 'SMS Cricket Excellence Academy',
      slug: 'sms-cricket-excellence-academy',
      description: 'Professional cricket academy providing video analysis, turf net practice, and certified coaches.',
      phone: '9829012345',
      email: 'contact@smsacademy.in',
      address: 'SMS Stadium Complex, Jaipur, Rajasthan',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      postalCode: '302005',
      latitude: 26.8920,
      longitude: 75.8050,
      openingTime: '06:00',
      closingTime: '20:00',
      verificationStatus: 'VERIFIED' as const,
      isActive: true,
    },
    {
      ownerId: academyUser.id,
      academyName: 'Royal Rajasthan Badminton Academy',
      slug: 'royal-rajasthan-badminton-academy',
      description: 'Premier indoor badminton academy with national level coaches and BWF synthetic courts.',
      phone: '9829054321',
      email: 'info@rrba.in',
      address: 'C-Scheme, Ashok Nagar, Jaipur, Rajasthan',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      postalCode: '302001',
      latitude: 26.9124,
      longitude: 75.7873,
      openingTime: '06:00',
      closingTime: '22:00',
      verificationStatus: 'VERIFIED' as const,
      isActive: true,
    },
  ];

  for (const ac of academiesData) {
    await prisma.academy.upsert({
      where: { slug: ac.slug },
      update: ac,
      create: ac,
    });
  }
  console.log(`Academies seeded successfully.`);

  console.log('Clean database seeding successfully completed!');
}

main()
  .catch((e) => {
    console.error('Error during seeding:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });

