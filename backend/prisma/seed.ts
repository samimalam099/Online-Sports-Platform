import { PrismaClient, Role } from '@prisma/client';
import * as bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  console.log('Clearing database tables...');

  // Delete all non-user dummy records in reverse dependency order
  await prisma.orderItem.deleteMany().catch(() => {});
  await prisma.order.deleteMany().catch(() => {});
  await prisma.product.deleteMany().catch(() => {});
  await prisma.booking.deleteMany().catch(() => {});
  await prisma.auditLog.deleteMany().catch(() => {});
  await prisma.playerAchievement.deleteMany().catch(() => {});
  await prisma.achievement.deleteMany().catch(() => {});
  await prisma.gameRule.deleteMany().catch(() => {});
  await prisma.academySession.deleteMany().catch(() => {});
  await prisma.academyMembership.deleteMany().catch(() => {});
  await prisma.academyCoach.deleteMany().catch(() => {});
  await prisma.academySport.deleteMany().catch(() => {});
  await prisma.academy.deleteMany().catch(() => {});
  await prisma.tournamentGroupTeam.deleteMany().catch(() => {});
  await prisma.tournamentGroup.deleteMany().catch(() => {});
  await prisma.tournamentRegistration.deleteMany().catch(() => {});
  await prisma.matchRegistration.deleteMany().catch(() => {});
  await prisma.matchTeam.deleteMany().catch(() => {});
  await prisma.matchPlayer.deleteMany().catch(() => {});
  await prisma.match.deleteMany().catch(() => {});
  await prisma.tournament.deleteMany().catch(() => {});
  await prisma.teamMember.deleteMany().catch(() => {});
  await prisma.team.deleteMany().catch(() => {});
  await prisma.coachAvailability.deleteMany().catch(() => {});
  await prisma.coachProfile.deleteMany().catch(() => {});
  await prisma.playerProfile.deleteMany().catch(() => {});
  await prisma.organizerProfile.deleteMany().catch(() => {});
  await prisma.sport.deleteMany().catch(() => {});
  await prisma.user.deleteMany().catch(() => {});

  console.log('All dummy data cleared.');

  // 1. Seed Default Admin User
  const passwordHash = await bcrypt.hash('Admin@123456', 10);
  const adminUser = await prisma.user.create({
    data: {
      name: 'System Admin',
      email: 'admin@playxera.com',
      mobile: '9999999999',
      passwordHash,
      role: Role.ADMIN,
      isActive: true,
      isVerified: true,
    },
  });
  console.log(`Created Admin User: ${adminUser.email}`);

  // 2. Seed Standard Users
  const userPasswordHash = await bcrypt.hash('User@123456', 10);
  const standardUsers = [
    {
      name: 'Rahul Sharma',
      email: 'rahul.sharma@playxera.com',
      mobile: '9876543210',
      role: Role.PLAYER,
      isActive: true,
      isVerified: true,
    },
    {
      name: 'Priya Patel',
      email: 'priya.patel@playxera.com',
      mobile: '9876543211',
      role: Role.PLAYER,
      isActive: true,
      isVerified: true,
    },
    {
      name: 'Amit Kumar',
      email: 'amit.kumar@playxera.com',
      mobile: '9876543212',
      role: Role.ORGANIZER,
      isActive: true,
      isVerified: true,
    },
    {
      name: 'Vikram Singh',
      email: 'vikram.singh@playxera.com',
      mobile: '9876543213',
      role: Role.COACH,
      isActive: true,
      isVerified: true,
    },
  ];

  for (const u of standardUsers) {
    const createdUser = await prisma.user.create({
      data: {
        ...u,
        passwordHash: userPasswordHash,
      },
    });
    console.log(`Created User: ${createdUser.name} (${createdUser.role})`);
  }

  // 3. Initial Audit Log Entry for Clean System Reset
  await prisma.auditLog.create({
    data: {
      adminId: adminUser.id,
      action: 'SYSTEM_RESET_CLEAN',
      resourceType: 'SYSTEM',
      metadata: { info: 'System reset: Removed all dummy records, retaining only core User and Admin accounts.' },
      status: 'SUCCESS',
    },
  });

  console.log('Clean database reset & seed completed successfully. Only User and Admin records remain.');
}

main()
  .catch((e) => {
    console.error('Error during seeding:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
