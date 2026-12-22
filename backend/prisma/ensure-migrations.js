/* eslint-disable no-console */
const fs = require('fs');
const path = require('path');
const envPath = [
  path.resolve(__dirname, '../../.env'),
  path.resolve(__dirname, '../.env'),
].find((p) => fs.existsSync(p));
if (envPath) require('dotenv').config({ path: envPath });
const { PrismaClient } = require('@prisma/client');

async function hasTable(prisma, schema, table) {
  const rows = await prisma.$queryRawUnsafe(
    'SELECT COUNT(*) as cnt FROM information_schema.TABLES WHERE TABLE_SCHEMA = ? AND TABLE_NAME = ?',
    schema,
    table,
  );
  return Number(rows[0]?.cnt || 0) > 0;
}

async function hasColumn(prisma, schema, table, column) {
  const rows = await prisma.$queryRawUnsafe(
    'SELECT COUNT(*) as cnt FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = ? AND TABLE_NAME = ? AND COLUMN_NAME = ?',
    schema,
    table,
    column,
  );
  return Number(rows[0]?.cnt || 0) > 0;
}

async function applySqlFile(prisma, relPath) {
  const sqlPath = path.resolve(__dirname, 'migrations', relPath);
  const sql = fs.readFileSync(sqlPath, 'utf8').replace(/^--.*$/gm, '');
  const statements = sql
    .split(';')
    .map((s) => s.trim())
    .filter((s) => s.length > 0);

  for (const stmt of statements) {
    try {
      await prisma.$executeRawUnsafe(stmt);
    } catch (err) {
      const msg = String(err?.message || '');
      if (
        msg.includes('Duplicate column') ||
        msg.includes('Duplicate key name') ||
        msg.includes('already exists') ||
        msg.includes('Duplicate foreign key')
      ) {
        continue;
      }
      throw err;
    }
  }
}

async function main() {
  const prisma = new PrismaClient();
  try {
    const dbRows = await prisma.$queryRawUnsafe('SELECT DATABASE() as db');
    const schema = dbRows[0]?.db;
    if (!schema) {
      throw new Error('Could not determine active MySQL database from DATABASE_URL');
    }

    const checks = [
      {
        name: '20261204203000_harden_ground_booking_payment',
        file: '20261204203000_harden_ground_booking_payment/migration.sql',
        isApplied: async () =>
          (await hasColumn(prisma, schema, 'bookings', 'resourceId')) &&
          (await hasTable(prisma, schema, 'ground_booking_reservations')),
      },
      {
        name: '20261205000000_wallet_pin_lockout_and_idempotency',
        file: '20261205000000_wallet_pin_lockout_and_idempotency/migration.sql',
        isApplied: async () =>
          (await hasColumn(prisma, schema, 'wallets', 'pinFailedAttempts')) &&
          (await hasColumn(prisma, schema, 'wallets', 'pinLockedUntil')) &&
          (await hasColumn(prisma, schema, 'wallets', 'refundLiabilityPaise')) &&
          (await hasColumn(prisma, schema, 'wallet_transactions', 'idempotencyKey')) &&
          (await hasColumn(prisma, schema, 'order_items', 'fulfillmentStatus')),
        repair: async () => {
          if (!(await hasColumn(prisma, schema, 'wallets', 'pinFailedAttempts'))) {
            await prisma.$executeRawUnsafe(
              'ALTER TABLE `wallets` ADD COLUMN `pinFailedAttempts` INT NOT NULL DEFAULT 0',
            );
          }
          if (!(await hasColumn(prisma, schema, 'wallets', 'refundLiabilityPaise'))) {
            await prisma.$executeRawUnsafe(
              'ALTER TABLE `wallets` ADD COLUMN `refundLiabilityPaise` INT NOT NULL DEFAULT 0',
            );
          }
          if (!(await hasColumn(prisma, schema, 'wallets', 'pinLockedUntil'))) {
            await prisma.$executeRawUnsafe(
              'ALTER TABLE `wallets` ADD COLUMN `pinLockedUntil` DATETIME(3) NULL',
            );
          }
        },
      },
      {
        name: '20261205010000_scoring_persistence_tables',
        file: '20261205010000_scoring_persistence_tables/migration.sql',
        isApplied: async () =>
          (await hasTable(prisma, schema, 'match_scoring_events')) &&
          (await hasTable(prisma, schema, 'match_active_player_states')),
      },
      {
        name: '20261205020000_marketplace_gateway_order_ids',
        file: '20261205020000_marketplace_gateway_order_ids/migration.sql',
        isApplied: async () =>
          await hasColumn(prisma, schema, 'orders', 'gatewayOrderId'),
      },
      {
        name: '20261207010000_otp_codes',
        file: '20261207010000_otp_codes/migration.sql',
        isApplied: async () => await hasTable(prisma, schema, 'otp_codes'),
      },
    ];

    for (const m of checks) {
      const applied = await m.isApplied();
      if (applied) {
        console.log(`[ensure-migrations] ${m.name}: already present`);
      } else {
        console.log(`[ensure-migrations] Applying ${m.name}...`);
        if (m.repair) {
          await m.repair();
        }
        await applySqlFile(prisma, m.file);
        console.log(`[ensure-migrations] ${m.name}: applied successfully`);
      }
    }
  } finally {
    await prisma.$disconnect();
  }
}

main().catch((err) => {
  console.error('[ensure-migrations] Failed:', err);
  process.exit(1);
});
