const { PrismaClient } = require('@prisma/client');

const rawTarget = (process.env.ADMIN_MOBILE || process.argv[2] || '').replace(/\D/g, '');
const TARGET_MOBILE = rawTarget.length >= 10 ? rawTarget.slice(-10) : '';

async function main() {
  if (!TARGET_MOBILE) {
    console.error('Usage: node scripts/set_admin_phone.js <10-digit-mobile> (or set ADMIN_MOBILE env var)');
    process.exit(1);
  }

  const prisma = new PrismaClient();
  try {
    const conflictingUsers = await prisma.user.findMany({
      where: {
        mobile: { in: [TARGET_MOBILE, `+91${TARGET_MOBILE}`] },
        role: { not: 'ADMIN' },
      },
      select: { id: true, email: true, role: true },
    });

    for (const u of conflictingUsers) {
      await prisma.user.delete({ where: { id: u.id } });
      console.log(`Removed non-admin user ${u.id} (${u.email}, role=${u.role})`);
    }

    const admin = await prisma.user.findFirst({
      where: { role: 'ADMIN' },
      orderBy: { createdAt: 'asc' },
      select: { id: true, email: true },
    });

    if (!admin) {
      console.log('No ADMIN user found in database.');
      return;
    }

    await prisma.user.update({
      where: { id: admin.id },
      data: { mobile: TARGET_MOBILE },
    });
    console.log(`Updated ADMIN mobile for ${admin.email}`);
  } finally {
    await prisma.$disconnect();
  }
}

main().catch((err) => {
  console.error('Failed to update admin mobile:', err);
  process.exit(1);
});
