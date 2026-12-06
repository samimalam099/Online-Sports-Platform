try {
  require('dotenv').config({ path: require('path').resolve(__dirname, '../../.env') });
} catch (_) {}
const { PrismaClient, Role } = require('@prisma/client');
const bcrypt = require('bcryptjs');

const prisma = new PrismaClient();

async function main() {
  const newPassword = process.argv[2];
  const identifier = (process.argv[3] || 'admin@playxera.com').trim();

  if (!newPassword || newPassword.length < 8) {
    console.error('Usage: node scripts/reset_admin_password.js <newPassword-min-8-chars> [emailOrMobile]');
    process.exit(1);
  }

  const passwordHash = await bcrypt.hash(newPassword, 10);
  const existing = await prisma.user.findFirst({
    where: {
      role: Role.ADMIN,
      OR: [{ email: identifier }, { mobile: identifier }],
    },
  });

  if (!existing) {
    console.error(`No ADMIN user found matching "${identifier}".`);
    process.exit(1);
  }

  await prisma.user.update({
    where: { id: existing.id },
    data: { passwordHash, isActive: true, isVerified: true },
  });

  console.log(`Password updated for ADMIN account: ${existing.email || existing.mobile}`);
}

main()
  .catch((err) => {
    console.error(err);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
