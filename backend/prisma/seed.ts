try {
  // eslint-disable-next-line @typescript-eslint/no-var-requires
  require('dotenv').config({ path: require('path').resolve(__dirname, '../../.env') });
} catch (_) {}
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
        notIn: [
          'admin@playxera.com',
          'coach@playxera.com',
          'player@playxera.com',
          'groundowner@playxera.com',
          'academy.owner@playxera.com',
        ],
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
      mobile: process.env.ADMIN_MOBILE || '9999999999',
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

  // 1c. Seed Default Player User
  const playerPasswordHash = await bcrypt.hash('Player@123456', 10);
  const playerUser = await prisma.user.upsert({
    where: { email: 'player@playxera.com' },
    update: {
      passwordHash: playerPasswordHash,
      role: Role.PLAYER,
      isActive: true,
      isVerified: true,
    },
    create: {
      name: 'Rahul Sharma',
      email: 'player@playxera.com',
      mobile: '9876500001',
      passwordHash: playerPasswordHash,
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
  console.log(`Default Player created: ${playerUser.email}`);

  // 1d. Seed Default Ground Owner User
  const groundOwnerPasswordHash = await bcrypt.hash('Ground@123456', 10);
  const groundOwnerUser = await prisma.user.upsert({
    where: { email: 'groundowner@playxera.com' },
    update: {
      passwordHash: groundOwnerPasswordHash,
      role: Role.GROUND_OWNER,
      isActive: true,
      isVerified: true,
    },
    create: {
      name: 'Vikram Singh',
      email: 'groundowner@playxera.com',
      mobile: '9876500002',
      passwordHash: groundOwnerPasswordHash,
      role: Role.GROUND_OWNER,
      isActive: true,
      isVerified: true,
      onboardingCompleted: true,
      wallet: {
        create: {
          balance: 0,
          currency: 'INR',
        },
      },
    },
  });
  console.log(`Default Ground Owner created: ${groundOwnerUser.email}`);

  // 2. Seed Master Sports Data
  const sportsData = [
    { name: 'Cricket', slug: 'cricket', description: 'Bat-and-ball team sport with T20, ODI and Test formats.', icon: 'cricket-ball' },
    { name: 'Football', slug: 'football', description: 'Team sport played with a spherical ball on turfs or grass pitches.', icon: 'soccer-ball' },
    { name: 'Badminton', slug: 'badminton', description: 'Racket sport played using shuttlecocks on indoor wooden or synthetic courts.', icon: 'shuttlecock' },
    { name: 'Tennis', slug: 'tennis', description: 'Racket sport played individually or doubles on clay, hard or synthetic courts.', icon: 'tennis-racket' },
    { name: 'Basketball', slug: 'basketball', description: 'Fast-paced team sport shooting ball through hoops on indoor/outdoor courts.', icon: 'basketball' },
    { name: 'Volleyball', slug: 'volleyball', description: 'Team sport in which two teams are separated by a net on court or beach sand.', icon: 'volleyball' },
    { name: 'Table Tennis', slug: 'table-tennis', description: 'Indoor racket sport played across a divided table with lightweight ball.', icon: 'table-tennis' },
    { name: 'Kabaddi', slug: 'kabaddi', description: 'High-intensity contact team sport played on standard mat or circular field.', icon: 'kabaddi' },
    { name: 'Kho-Kho', slug: 'kho-kho', description: 'Traditional tag team sport played between two teams of 12 players (9 on field, 3 runners/chasers).', icon: 'directions_run' },
    { name: 'Hockey', slug: 'hockey', description: 'Field hockey played with sticks and ball on synthetic water-based turf.', icon: 'hockey-stick' },
    { name: 'Pickleball', slug: 'pickleball', description: 'Paddlesport combining tennis, badminton, and ping-pong on dedicated courts.', icon: 'pickleball' },
    { name: 'Squash', slug: 'squash', description: 'Four-walled indoor court racket sport with small hollow rubber ball.', icon: 'squash' },
    { name: 'Swimming', slug: 'swimming', description: 'Aquatic racing and leisure sport across standard 25m/50m lap pools.', icon: 'swimming' },
    { name: 'Athletics', slug: 'athletics', description: 'Track and field events including sprinting, middle-distance, relays and jumps.', icon: 'running' },
    { name: 'Boxing', slug: 'boxing', description: 'Combat sport of punches thrown inside a boxing ring in rounds.', icon: 'boxing' },
    { name: 'MMA', slug: 'mma', description: 'Mixed Martial Arts combining striking, wrestling and Brazilian Jiu-Jitsu.', icon: 'mma' },
    { name: 'Wrestling', slug: 'wrestling', description: 'Freestyle and Greco-Roman grappling combat on regulation mats.', icon: 'wrestling' },
    { name: 'Handball', slug: 'handball', description: 'Indoor 7v7 team ball passing and shooting sport.', icon: 'handball' },
    { name: 'Rugby', slug: 'rugby', description: 'Full-contact team sport with oval ball across 7s and 15s formats.', icon: 'rugby' },
    { name: 'Padel', slug: 'padel', description: 'Enclosed court racket sport with glass walls and perforated paddles.', icon: 'padel' },
    { name: 'Chess', slug: 'chess', description: 'Strategic board game of kings, tactics, Classical, Rapid and Blitz.', icon: 'chess' },
    { name: 'Cycling', slug: 'cycling', description: 'Road racing, Time Trials, Criteriums and Mountain Bike circuits.', icon: 'cycling' },
    { name: 'Skating', slug: 'skating', description: 'Inline speed skating, track racing and roller hockey on specialized rinks.', icon: 'skating' },
    { name: 'Archery', slug: 'archery', description: 'Precision target shooting with Recurve and Compound bows.', icon: 'archery' },
    { name: 'Shooting', slug: 'shooting', description: '10m Air Rifle and Pistol target precision shooting disciplines.', icon: 'shooting' },
    { name: 'Snooker', slug: 'snooker', description: 'Cue sports played on green baize tables including Snooker and 8-Ball Pool.', icon: 'snooker' },
    { name: 'Golf', slug: 'golf', description: 'Club-and-ball sport played across 9-hole and 18-hole courses.', icon: 'golf' },
    { name: 'Gymnastics', slug: 'gymnastics', description: 'Artistic, rhythmic and acrobatic physical agility routines.', icon: 'gymnastics' },
    { name: 'Esports', slug: 'esports', description: 'Competitive gaming across Battle Royale, Tactical FPS, MOBAs and Console.', icon: 'esports' },
    { name: 'Fitness', slug: 'fitness', description: 'CrossFit, Functional Fitness WODs, Powerlifting and Strongman challenges.', icon: 'fitness' },
    { name: 'Yoga', slug: 'yoga', description: 'Asana championships, posture holds, flexibility and artistic pair yoga.', icon: 'yoga' },
    { name: 'Multi-Sport', slug: 'multi-sport', description: 'Multi-discipline athletic complexes and modular stadiums.', icon: 'multi-sport' },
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
      name: 'Jaipur Box Cricket Club & Turf',
      slug: 'jaipur-box-cricket-club-turf',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Near Galaxy Cinema, Sector 3, Mansarovar, Jaipur 302020',
      latitude: 26.8550,
      longitude: 75.7650,
      groundType: 'BOX_CRICKET_TURF',
      sports: ['Box Cricket', 'Cricket'],
      pricePerHour: 800,
      description: 'High-density European artificial turf with night floodlights, netting on all sides, and live video recording for box cricket tournaments.',
      facilities: ['Floodlights', 'Cricket Kit', 'Live Scoring', 'Changing Room', 'Parking'],
      images: [
        'https://images.unsplash.com/photo-1531415074968-036ba1b575da?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.8,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Apex Box Cricket Arena',
      slug: 'apex-box-cricket-arena',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Pradhan Marg, Malviya Nagar, Jaipur 302017',
      latitude: 26.8510,
      longitude: 75.8150,
      groundType: 'BOX_CRICKET_TURF',
      sports: ['Box Cricket', 'Cricket'],
      pricePerHour: 900,
      description: 'Premium enclosed box turf with shock-absorbent base, LED glare-free lights, dugout seating, and commentary box.',
      facilities: ['Astro Turf', 'Night Lights', 'Dugout', 'Cafeteria', 'Parking'],
      images: [
        'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.7,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Sawai Mansingh Cricket Ground',
      slug: 'sawai-mansingh-cricket-ground',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Janpath, Lal Kothi, Jaipur, Rajasthan 302005',
      latitude: 26.8920,
      longitude: 75.8050,
      groundType: 'LEATHER_CRICKET_GROUND',
      sports: ['Leather Cricket', 'Cricket'],
      pricePerHour: 1500,
      description: 'International quality cricket stadium with natural grass outfield, curated clay turf pitch, pavilion, and BCCI standard floodlights.',
      facilities: ['Floodlights', 'Pavilion', 'Turf Pitch', 'Dressing Room', 'Parking'],
      images: [
        'https://images.unsplash.com/photo-1587385789097-0197a7fbd179?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.9,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'KL Saini Leather Cricket Stadium',
      slug: 'kl-saini-leather-cricket-stadium',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Sector 8, Mansarovar, Jaipur 302020',
      latitude: 26.8620,
      longitude: 75.7710,
      groundType: 'LEATHER_CRICKET_GROUND',
      sports: ['Leather Cricket', 'Cricket'],
      pricePerHour: 1800,
      description: 'Ranji Trophy host ground featuring lush green outfield, 3 practice turf wickets, digital scoreboard and player pavilions.',
      facilities: ['Turf Pitch', 'Practice Nets', 'Pavilion', 'Floodlights', 'Parking'],
      images: [
        'https://images.unsplash.com/photo-1624526267942-ab0ff8a3e972?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.8,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Sanganer Tennis Cricket Grounds',
      slug: 'sanganer-tennis-cricket-grounds',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Stadium Road, Sanganer, Jaipur 302029',
      latitude: 26.8150,
      longitude: 75.7850,
      groundType: 'TENNIS_CRICKET_GROUND',
      sports: ['Tennis Cricket', 'Cricket'],
      pricePerHour: 600,
      description: 'Spacious dedicated tennis-ball cricket ground with firm hard-packed pitch, clear boundary markings, and shaded seating.',
      facilities: ['Matting Pitch', 'Boundary Ropes', 'Commentary Box', 'Parking', 'Drinking Water'],
      images: [
        'https://images.unsplash.com/photo-1531415074968-036ba1b575da?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.5,
      isVerified: true,
      verificationStatus: 'VERIFIED',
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
      groundType: 'FOOTBALL_TURF',
      sports: ['Football', 'Futsal'],
      pricePerHour: 1000,
      description: '5-a-side and 7-a-side FIFA approved synthetic turf football arena open 24x7 with powerful night lighting and top netting.',
      facilities: ['FIFA Approved Turf', 'Night Floodlights', 'Snack Bar', 'Locker Rooms', 'Bibs & Balls'],
      images: [
        'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1511886929837-354d827aae26?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.7,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Pink City Football Arena',
      slug: 'pink-city-football-arena',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'JLN Marg, Near Jawahar Kala Kendra, Jaipur 302004',
      latitude: 26.8720,
      longitude: 75.8120,
      groundType: 'FOOTBALL_TURF',
      sports: ['Football', 'Futsal'],
      pricePerHour: 1100,
      description: 'Modern 7v7 football turf with rubber infill, perimeter fencing, player dugouts, and tournament grade lighting.',
      facilities: ['Synthetic Turf', 'Floodlights', 'Bibs & Balls', 'Shower Rooms', 'Cafeteria'],
      images: [
        'https://images.unsplash.com/photo-1511886929837-354d827aae26?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.6,
      isVerified: true,
      verificationStatus: 'VERIFIED',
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
      groundType: 'BADMINTON_COURT',
      sports: ['Badminton'],
      pricePerHour: 500,
      description: '4 indoor teakwood and BWF certified synthetic mat badminton courts with anti-glare vertical LED lighting and air handling system.',
      facilities: ['Indoor Wooden Floor', 'A/C Lounge', 'Shower Rooms', 'Equipment Rental', 'Pro Shop'],
      images: [
        'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1613918108466-292b78a8ef95?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.9,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Royal Smash Badminton Academy & Courts',
      slug: 'royal-smash-badminton-academy',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Amrapali Circle, Vaishali Nagar, Jaipur 302021',
      latitude: 26.9020,
      longitude: 75.7480,
      groundType: 'BADMINTON_COURT',
      sports: ['Badminton'],
      pricePerHour: 550,
      description: 'Dedicated air-conditioned indoor badminton facility with 6 Yonex court mats, coaching programs, and shoe rentals.',
      facilities: ['Synthetic Yonex Mats', 'LED Glare-free Lighting', 'Racket Stringing', 'Air Conditioned'],
      images: [
        'https://images.unsplash.com/photo-1613918108466-292b78a8ef95?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.8,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Jaipur Club Lawn Tennis Courts',
      slug: 'jaipur-club-lawn-tennis-courts',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Jacob Road, Civil Lines, Jaipur 302006',
      latitude: 26.9090,
      longitude: 75.7890,
      groundType: 'TENNIS_COURT',
      sports: ['Tennis'],
      pricePerHour: 700,
      description: 'Heritage tennis complex featuring 3 well-maintained red clay courts and 2 synthetic acrylic hard courts with night floodlights.',
      facilities: ['Clay Courts', 'Floodlights', 'Ball Boy Facility', 'Pro Shop', 'Changing Rooms'],
      images: [
        'https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1554068865-24cecd4e34b8?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.8,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Ace Grand Slam Tennis Arena',
      slug: 'ace-grand-slam-tennis-arena',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Mahal Road, Jagatpura, Jaipur 302017',
      latitude: 26.8220,
      longitude: 75.8450,
      groundType: 'TENNIS_COURT',
      sports: ['Tennis'],
      pricePerHour: 750,
      description: 'ITF certified 8-layer acrylic cushioned hard courts with LED lighting, practice backboard wall, and expert coaching.',
      facilities: ['Hard Synthetic Courts', 'Night Floodlights', 'Coaching Available', 'Locker Room'],
      images: [
        'https://images.unsplash.com/photo-1554068865-24cecd4e34b8?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.7,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Vidyadhar Nagar Basketball Complex',
      slug: 'vidyadhar-nagar-basketball-complex',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Sector 2, Vidhyadhar Nagar, Jaipur 302039',
      latitude: 26.9600,
      longitude: 75.7780,
      groundType: 'BASKETBALL_COURT',
      sports: ['Basketball'],
      pricePerHour: 600,
      description: 'FIBA regulation outdoor basketball court with premium acrylic cushioned surface, tempered glass backboards, and breakaway rims.',
      facilities: ['Acrylic Cushioned Flooring', 'Breakaway Rims', 'Floodlights', 'Seating Bleachers', 'Water Cooler'],
      images: [
        'https://images.unsplash.com/photo-1546519638-68e109498ffc?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1519861531473-9200262188bf?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.6,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Spikers Beach & Hard Court Volleyball Arena',
      slug: 'spikers-volleyball-arena',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Near Haldighati Marg, Pratap Nagar, Jaipur 302033',
      latitude: 26.8020,
      longitude: 75.8190,
      groundType: 'VOLLEYBALL_COURT',
      sports: ['Volleyball'],
      pricePerHour: 500,
      description: 'Dual court facility offering professional beach sand volleyball court and tournament synthetic hard court with night illumination.',
      facilities: ['Sand Court', 'Synthetic Hard Court', 'Night Lighting', 'Scoreboard', 'Showers'],
      images: [
        'https://images.unsplash.com/photo-1612872087720-bb876e2e67d1?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1592656094267-764a45160876?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.5,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Dink & Smash Pickleball Club',
      slug: 'dink-smash-pickleball-club',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Subhash Marg, C-Scheme, Jaipur 302001',
      latitude: 26.9110,
      longitude: 75.7950,
      groundType: 'PICKLEBALL_COURT',
      sports: ['Pickleball'],
      pricePerHour: 600,
      description: '3 dedicated USAPA standard pickleball courts with tournament nets, high-traction acrylic surface, paddle rentals, and chilled café lounge.',
      facilities: ['USA Pickleball Standard Courts', 'Paddles & Balls Rental', 'Cafeteria', 'A/C Lounge', 'Parking'],
      images: [
        'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1622163642998-1ea32b0bbc67?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.9,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'AquaZone Olympic & Lap Pool',
      slug: 'aquazone-olympic-lap-pool',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Near Gandhi Nagar Station, Tonk Road, Jaipur 302015',
      latitude: 26.8650,
      longitude: 75.8010,
      groundType: 'SWIMMING_POOL',
      sports: ['Swimming'],
      pricePerHour: 400,
      description: '50-meter 8-lane semi-Olympic swimming pool with ozonated filtration system, temperature control, dedicated certified lifeguards, and steam/sauna.',
      facilities: ['Temperature Controlled', 'Lifeguards on Duty', 'Showers & Sauna', 'Lockers', 'Spectator Stand'],
      images: [
        'https://images.unsplash.com/photo-1530549387789-4c1017266635?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1576013551627-0cc20b96c2a7?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.8,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'TopSpin Table Tennis Arena',
      slug: 'topspin-table-tennis-arena',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Lane 4, Raja Park, Jaipur 302004',
      latitude: 26.8980,
      longitude: 75.8290,
      groundType: 'TABLE_TENNIS_ARENA',
      sports: ['Table Tennis'],
      pricePerHour: 350,
      description: 'Indoor table tennis club equipped with 8 ITTF approved Stag & Stiga tables, Gerflor sports flooring, ball feeding robots, and air conditioning.',
      facilities: ['Stiga & Stag Tables', 'Air Conditioned', 'Robot Practice Machine', 'Non-marking Flooring'],
      images: [
        'https://images.unsplash.com/photo-1609710228159-0fa9bd7c0827?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1534158914592-062992fbe900?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.7,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Veer Maratha Kabaddi Akhada & Mat Ground',
      slug: 'veer-maratha-kabaddi-ground',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Airport Circle, Sanganer, Jaipur 302029',
      latitude: 26.8180,
      longitude: 75.7720,
      groundType: 'KABADDI_GROUND',
      sports: ['Kabaddi'],
      pricePerHour: 400,
      description: 'Pro Kabaddi League specification interlock foam mats arena with perimeter safety padding, first aid physiotherapist room, and floodlit practice area.',
      facilities: ['Pro Kabaddi Approved Mats', 'First Aid & Physiotherapy', 'Shower Rooms', 'Locker Room'],
      images: [
        'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.8,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Rajasthan Kho-Kho Arena',
      slug: 'rajasthan-kho-kho-arena',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Kaveri Path, Mansarovar, Jaipur 302020',
      latitude: 26.8480,
      longitude: 75.7620,
      groundType: 'KHO_KHO_GROUND',
      sports: ['Kho-Kho'],
      pricePerHour: 350,
      description: 'Official national federation standard Kho-Kho clay ground with regulation wooden posts, safety boundary runoff, and high-mast night lights.',
      facilities: ['Levelled Sand & Clay Ground', 'Poles & Markings', 'Floodlights', 'Water Station', 'Changing Rooms'],
      images: [
        'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.6,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Jaipur Squash Academy & Glass Courts',
      slug: 'jaipur-squash-academy',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Hawa Sadak, Civil Lines, Jaipur 302019',
      latitude: 26.9080,
      longitude: 75.7820,
      groundType: 'SQUASH_COURT',
      sports: ['Squash'],
      pricePerHour: 650,
      description: 'World Squash Federation certified glass back courts with Junckers beech sprung wood flooring, air conditioning, and equipment rental.',
      facilities: ['ASB Glass Back Courts', 'Maple Wood Flooring', 'Air Conditioned', 'Pro Shop', 'Lockers'],
      images: [
        'https://images.unsplash.com/photo-1558365849-6ebd8b0454b2?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.8,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Dhyan Chand Astroturf Hockey Stadium',
      slug: 'dhyan-chand-astroturf-hockey-stadium',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'SMS Stadium Complex, Lal Kothi, Jaipur 302005',
      latitude: 26.8890,
      longitude: 75.8030,
      groundType: 'HOCKEY_TURF',
      sports: ['Hockey'],
      pricePerHour: 1200,
      description: 'FIH Global category water-based synthetic turf hockey ground with computer-controlled sprinklers, high-lux floodlighting, and electronic score tower.',
      facilities: ['Water-based Poligras Turf', 'Sprinklers', 'Floodlights', 'Team Dugouts', 'Pavilion'],
      images: [
        'https://images.unsplash.com/photo-1580748141549-71748dbe0bdc?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.9,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'SMS Athletics Synthetic Track',
      slug: 'sms-athletics-synthetic-track',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Janpath, Lal Kothi, Jaipur 302005',
      latitude: 26.8930,
      longitude: 75.8070,
      groundType: 'ATHLETICS_TRACK',
      sports: ['Athletics'],
      pricePerHour: 300,
      description: 'World Athletics certified 400m 8-lane polyurethane running track with synthetic long jump, high jump runways, and electronic lap timing.',
      facilities: ['8-Lane 400m Synthetic Track', 'Timing Systems', 'Jump Pits', 'Medical Station', 'Warm-up Lane'],
      images: [
        'https://images.unsplash.com/photo-1552674605-db6ffd4facb5?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.9,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
    {
      name: 'Jaipur Multi-Sport Hub & Dome',
      slug: 'jaipur-multi-sport-hub-dome',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      address: 'Kings Road, Nirman Nagar, Jaipur 302019',
      latitude: 26.8920,
      longitude: 75.7380,
      groundType: 'MULTI_SPORT_ARENA',
      sports: ['Multi-Sport', 'Football', 'Basketball', 'Badminton'],
      pricePerHour: 1400,
      description: 'Giant multi-sport indoor dome with convertible flooring suitable for futsal, basketball, volleyball, badminton, and corporate sports events.',
      facilities: ['Modular Courts', 'Indoor Dome', 'LED Floodlights', 'Cafeteria', 'Parking', 'A/C Lounge'],
      images: [
        'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80'
      ],
      ratingFloat: 4.8,
      isVerified: true,
      verificationStatus: 'VERIFIED',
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
      groundType: 'ATHLETICS_TRACK',
      sports: ['Athletics', 'Football'],
      pricePerHour: 2000,
      description: 'Multi-purpose stadium featuring synthetic athletics track and football ground.',
      facilities: ['Synthetic Track', 'VIP Lounge', 'Security', 'Press Box'],
      images: ['https://images.unsplash.com/photo-1579952363873-27f3bade9f55?auto=format&fit=crop&w=800&q=80'],
      ratingFloat: 4.8,
      isVerified: true,
      verificationStatus: 'VERIFIED',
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
      groundType: 'LEATHER_CRICKET_GROUND',
      sports: ['Leather Cricket', 'Cricket'],
      pricePerHour: 2500,
      description: 'Iconic sports venue in South Mumbai.',
      facilities: ['Turf Pitch', 'Floodlights', 'Medical Room', 'Cafeteria'],
      images: ['https://images.unsplash.com/photo-1531415074968-036ba1b575da?auto=format&fit=crop&w=800&q=80'],
      ratingFloat: 4.9,
      isVerified: true,
      verificationStatus: 'VERIFIED',
      isActive: true,
    },
  ];

  for (const g of groundsData) {
    await prisma.ground.upsert({
      where: { slug: g.slug },
      update: g as any,
      create: g as any,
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

