import * as dotenv from 'dotenv';
import * as path from 'path';
import * as crypto from 'crypto';
import { PrismaClient, Role, OrderStatus } from '@prisma/client';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { PrismaService } from '../src/prisma/prisma.service';
import { WalletService } from '../src/wallet/wallet.service';
import { GroundsService } from '../src/grounds/grounds.service';
import { MarketplaceService } from '../src/marketplace/marketplace.service';
import { AuthService } from '../src/auth/auth.service';
import { JwtStrategy } from '../src/auth/strategies/jwt.strategy';
import { ScoringService } from '../src/matches/scoring.service';

dotenv.config({ path: path.resolve(__dirname, '../.env') });

function getTestDatabaseUrl(): string {
  const raw = process.env.DATABASE_URL;
  if (!raw) throw new Error('DATABASE_URL is missing');
  const u = new URL(raw);
  u.pathname = '/playxera_test';
  return u.toString();
}

describe('Real MySQL Integration Suite (playxera_test)', () => {
  let prisma: PrismaClient;
  let walletService: WalletService;
  let groundsService: GroundsService;
  let marketplaceService: MarketplaceService;
  let authService: AuthService;
  let jwtStrategy: JwtStrategy;

  beforeAll(async () => {
    const testUrl = getTestDatabaseUrl();
    process.env.DATABASE_URL = testUrl;

    prisma = new PrismaClient({
      datasources: { db: { url: testUrl } },
    });
    await prisma.$connect();

    const dbRows: any[] = await prisma.$queryRawUnsafe('SELECT DATABASE() as db');
    if (dbRows[0]?.db !== 'playxera_test') {
      throw new Error(`SAFETY ABORT: Connected to '${dbRows[0]?.db}', expected 'playxera_test'`);
    }

    // Clean test tables in FK-safe order
    await prisma.$executeRawUnsafe('SET FOREIGN_KEY_CHECKS = 0');
    const tables: any[] = await prisma.$queryRawUnsafe(
      "SELECT table_name FROM information_schema.tables WHERE table_schema = 'playxera_test'",
    );
    for (const t of tables) {
      const name = t.table_name || t.TABLE_NAME;
      if (name && name !== '_prisma_migrations') {
        await prisma.$executeRawUnsafe(`TRUNCATE TABLE \`${name}\``);
      }
    }
    await prisma.$executeRawUnsafe('SET FOREIGN_KEY_CHECKS = 1');

    const prismaService = prisma as unknown as PrismaService;
    const notificationsStub = { createNotification: jest.fn().mockResolvedValue({}) } as any;
    const locationsStub = { isValidState: () => true, isValidDistrict: () => true } as any;
    const placesStub = {} as any;
    const jwtService = new JwtService({});
    const configService = new ConfigService({
      JWT_ACCESS_SECRET: 'test-access-secret-key-for-mysql-integration',
      JWT_REFRESH_SECRET: 'test-refresh-secret-key-for-mysql-integration',
      JWT_ACCESS_EXPIRES_IN: '15m',
      JWT_REFRESH_EXPIRES_IN: '30d',
    });

    walletService = new WalletService(prismaService);
    groundsService = new GroundsService(prismaService, notificationsStub, placesStub, walletService);
    marketplaceService = new MarketplaceService(prismaService);
    authService = new AuthService(prismaService, jwtService, configService, locationsStub);
    jwtStrategy = new JwtStrategy(configService, prismaService);
  });

  afterAll(async () => {
    await prisma.$disconnect();
  });

  it('FIN-01 & FIN-02: completes ground reservation -> wallet pay -> booking, prevents overlap & double payment, and refunds failed booking', async () => {
    const customer = await prisma.user.create({
      data: {
        name: 'Customer One',
        email: `cust_${Date.now()}@test.local`,
        passwordHash: 'hash',
        role: Role.PLAYER,
      },
    });
    const owner = await prisma.user.create({
      data: {
        name: 'Ground Owner',
        email: `owner_${Date.now()}@test.local`,
        passwordHash: 'hash',
        role: Role.GROUND_OWNER,
      },
    });
    await prisma.wallet.create({
      data: { userId: customer.id, balance: 5000, currency: 'INR' },
    });
    const ground = await prisma.ground.create({
      data: {
        name: 'Integration Turf',
        slug: `turf-${Date.now()}`,
        city: 'Jaipur',
        pricePerHour: 500,
        ownerId: owner.id,
        isActive: true,
        isVerified: true,
        verificationStatus: 'VERIFIED',
      },
    });

    const bookingDate = new Date(Date.now() + 3 * 86400_000).toISOString().slice(0, 10);
    const reservation = await groundsService.createReservation(customer.id, ground.id, {
      resourceId: `res_${ground.id}_main`,
      slots: [{ bookingDate, startTime: '08:00', endTime: '09:00' }],
    });
    expect(reservation.status).toBe('HELD');

    // Concurrent payFromWallet with DIFFERENT idempotency keys against the same reservation: only 1 succeeds
    const [p1, p2] = await Promise.allSettled([
      walletService.payFromWallet(customer.id, {
        amount: reservation.totalAmountPaise / 100,
        referenceId: reservation.id,
        referenceType: 'GROUND_BOOKING',
        idempotencyKey: `idem_a_${Date.now()}`,
      }),
      walletService.payFromWallet(customer.id, {
        amount: reservation.totalAmountPaise / 100,
        referenceId: reservation.id,
        referenceType: 'GROUND_BOOKING',
        idempotencyKey: `idem_b_${Date.now()}`,
      }),
    ]);

    const fulfilled = [p1, p2].filter((r) => r.status === 'fulfilled') as PromiseFulfilledResult<any>[];
    expect(fulfilled).toHaveLength(1);
    const paymentId = fulfilled[0].value.transactionId;

    const paidRes = await prisma.groundBookingReservation.findUnique({ where: { id: reservation.id } });
    expect(paidRes?.status).toBe('PAID_PENDING_CONFIRMATION');

    // Confirm booking via GroundsService
    const booked = await groundsService.createBooking(customer.id, ground.id, {
      reservationId: reservation.id,
      paymentId,
      resourceId: reservation.resourceId,
      dateSlots: [{ bookingDate, startTime: '08:00', endTime: '09:00' }],
    });
    expect(booked.bookings).toHaveLength(1);

    const consumedRes = await prisma.groundBookingReservation.findUnique({ where: { id: reservation.id } });
    expect(consumedRes?.status).toBe('CONSUMED');

    // Overlapping reservation on same slot must be rejected
    await expect(
      groundsService.createReservation(customer.id, ground.id, {
        resourceId: reservation.resourceId,
        slots: [{ bookingDate, startTime: '08:00', endTime: '09:00' }],
      }),
    ).rejects.toThrow();

    // Failed booking after payment triggers automatic refund exactly once
    const res2 = await groundsService.createReservation(customer.id, ground.id, {
      resourceId: reservation.resourceId,
      slots: [{ bookingDate, startTime: '10:00', endTime: '11:00' }],
    });
    const pay2 = await walletService.payFromWallet(customer.id, {
      amount: res2.totalAmountPaise / 100,
      referenceId: res2.id,
      referenceType: 'GROUND_BOOKING',
      idempotencyKey: `idem_fail_${Date.now()}`,
    });
    const balBeforeFail = (await prisma.wallet.findUnique({ where: { userId: customer.id } }))!.balance;

    await expect(
      groundsService.createBooking(customer.id, ground.id, {
        reservationId: res2.id,
        paymentId: pay2.transactionId,
        resourceId: res2.resourceId,
        dateSlots: [{ bookingDate, startTime: '11:00', endTime: '12:00' }], // mismatch!
      }),
    ).rejects.toThrow();

    const refundedRes = await prisma.groundBookingReservation.findUnique({ where: { id: res2.id } });
    expect(refundedRes?.status).toBe('REFUNDED');
    const balAfterRefund = (await prisma.wallet.findUnique({ where: { userId: customer.id } }))!.balance;
    expect(balAfterRefund).toBeCloseTo(balBeforeFail + res2.totalAmountPaise / 100, 2);
  });

  it('FIN-04 & Phase 7: enforces atomic PIN lockout and tracks partner refundLiabilityPaise without negative balance', async () => {
    const partner = await prisma.user.create({
      data: {
        name: 'Partner Two',
        email: `partner_${Date.now()}@test.local`,
        passwordHash: 'hash',
        role: Role.GROUND_OWNER,
      },
    });
    await prisma.wallet.create({
      data: { userId: partner.id, balance: 100, currency: 'INR' },
    });

    await walletService.setWalletPin(partner.id, { pin: '2468' });

    for (let i = 0; i < 5; i++) {
      await expect(
        walletService.verifyWalletPin(partner.id, { pin: '0000' }),
      ).rejects.toThrow();
    }
    await expect(
      walletService.verifyWalletPin(partner.id, { pin: '2468' }),
    ).rejects.toThrow('Wallet PIN temporarily locked');

    // Partner refund debit > balance creates refundLiabilityPaise instead of negative balance
    await walletService.debitPartnerCancellationRefund({
      ownerId: partner.id,
      refundAmountRupees: 250,
      cancellationId: `canc_${Date.now()}`,
      itemName: 'Turf Slot',
    });

    const wAfterDebit = await prisma.wallet.findUnique({ where: { userId: partner.id } });
    expect(wAfterDebit?.balance).toBe(0);
    expect(wAfterDebit?.refundLiabilityPaise).toBe(15000);

    // Subsequent earnings automatically offset refundLiabilityPaise
    await walletService.creditPartnerBookingEarnings({
      ownerId: partner.id,
      amount: 300,
      bookingId: `bkg_offset_${Date.now()}`,
      bookingType: 'GROUND',
      itemName: 'Turf Slot',
    });
    const wAfterCredit = await prisma.wallet.findUnique({ where: { userId: partner.id } });
    expect(wAfterCredit?.refundLiabilityPaise).toBe(0);
    expect(wAfterCredit?.balance).toBe(150);
  });

  it('Phase 8: binds access token to session (sid), performs atomic refresh rotation, and revokes on reuse/logout', async () => {
    const reg = await authService.register({
      name: 'Session User',
      email: `sess_${Date.now()}@test.local`,
      mobile: '9876543210',
      city: 'Jaipur',
      state: 'Rajasthan',
      password: 'Password123!',
      role: Role.PLAYER,
    });

    const jwtSvc = new JwtService({});
    const decoded: any = jwtSvc.decode(reg.accessToken);
    expect(decoded.sid).toBeDefined();

    // Valid session passes JwtStrategy.validate
    const validated = await jwtStrategy.validate(decoded);
    expect(validated.id).toBe(reg.user.id);

    // Rotate refresh token
    const rotated = await authService.refreshTokens({ refreshToken: reg.refreshToken });
    expect(rotated.accessToken).toBeDefined();

    // Old access token bound to revoked session is now rejected
    await expect(jwtStrategy.validate(decoded)).rejects.toThrow('Session has been revoked');

    // Reusing old refresh token revokes the entire session family
    await expect(
      authService.refreshTokens({ refreshToken: reg.refreshToken }),
    ).rejects.toThrow('Refresh token reuse detected');

    const newDecoded: any = jwtSvc.decode(rotated.accessToken);
    await expect(jwtStrategy.validate(newDecoded)).rejects.toThrow('Session has been revoked');
  });

  it('MKT-01 & MKT-02: isolates multi-seller fulfillment and refunds mixed-payment orders atomically', async () => {
    const buyer = await prisma.user.create({
      data: {
        name: 'Buyer One',
        email: `buyer_${Date.now()}@test.local`,
        passwordHash: 'hash',
        role: Role.PLAYER,
      },
    });
    await prisma.wallet.create({ data: { userId: buyer.id, balance: 100, currency: 'INR' } });

    const prodA = await prisma.product.create({
      data: { name: 'Bat A', category: 'Cricket', price: 1000, stock: 5, sellerId: 'seller-A' },
    });
    const prodB = await prisma.product.create({
      data: { name: 'Ball B', category: 'Cricket', price: 1000, stock: 5, sellerId: 'seller-B' },
    });

    const order = await prisma.order.create({
      data: {
        orderNumber: `ORD-INT-${Date.now()}`,
        userId: buyer.id,
        subtotal: 2000,
        walletAmountApplied: 500,
        totalAmount: 2000,
        status: OrderStatus.CONFIRMED,
        paymentMethod: 'RAZORPAY',
        paymentStatus: 'PAID',
        items: {
          create: [
            { productId: prodA.id, sellerId: 'seller-A', quantity: 1, unitPrice: 1000, price: 1000, fulfillmentStatus: OrderStatus.SHIPPED },
            { productId: prodB.id, sellerId: 'seller-B', quantity: 1, unitPrice: 1000, price: 1000, fulfillmentStatus: OrderStatus.CONFIRMED },
          ],
        },
      },
    });

    // Seller A delivers their item -> overall order remains PROCESSING, not DELIVERED
    const sellerRes = await marketplaceService.updateSellerOrderStatus('seller-A', order.id, {
      status: OrderStatus.DELIVERED,
    });
    expect(sellerRes.isMultiSeller).toBe(true);
    expect(sellerRes.data.status).toBe(OrderStatus.PROCESSING);

    // Mixed-payment cancel on a second order refunds wallet portion & records gateway pending
    const order2 = await prisma.order.create({
      data: {
        orderNumber: `ORD-MIX-${Date.now()}`,
        userId: buyer.id,
        subtotal: 2000,
        walletAmountApplied: 500,
        totalAmount: 2000,
        status: OrderStatus.CONFIRMED,
        paymentMethod: 'RAZORPAY',
        paymentStatus: 'PAID',
        items: {
          create: [{ productId: prodB.id, sellerId: 'seller-B', quantity: 2, unitPrice: 1000, price: 2000 }],
        },
      },
    });

    const cancelRes = await marketplaceService.cancelOrder(buyer.id, order2.id, 'Testing mixed refund');
    expect(cancelRes.data.refundAmount).toBe(2000);
    expect(cancelRes.data.refundStatus).toBe('GATEWAY_REFUND_PENDING');

    const buyerWallet = await prisma.wallet.findUnique({ where: { userId: buyer.id } });
    expect(buyerWallet?.balance).toBe(600); // 100 + 500 wallet portion refunded

    // Duplicate cancel is rejected and does not double-refund
    await expect(
      marketplaceService.cancelOrder(buyer.id, order2.id, 'Duplicate'),
    ).rejects.toThrow("Order cannot be cancelled in 'CANCELLED' status");
  });

  it('CONCURRENCY & IDEMPOTENCY: concurrent ground reservations, concurrent wallet payments, same key different payload, and ledger sum reconciliation', async () => {
    const u1 = await prisma.user.create({
      data: { name: 'Conc U1', email: `cu1_${Date.now()}@test.local`, passwordHash: 'hash', role: Role.PLAYER },
    });
    const u2 = await prisma.user.create({
      data: { name: 'Conc U2', email: `cu2_${Date.now()}@test.local`, passwordHash: 'hash', role: Role.PLAYER },
    });
    const owner = await prisma.user.create({
      data: { name: 'Conc Owner', email: `cown_${Date.now()}@test.local`, passwordHash: 'hash', role: Role.GROUND_OWNER },
    });
    const w1 = await prisma.wallet.create({ data: { userId: u1.id, balance: 3000, currency: 'INR' } });
    await prisma.wallet.create({ data: { userId: u2.id, balance: 3000, currency: 'INR' } });

    const ground = await prisma.ground.create({
      data: {
        name: 'Concurrency Turf',
        slug: `conc-turf-${Date.now()}`,
        city: 'Jaipur',
        pricePerHour: 600,
        ownerId: owner.id,
        isActive: true,
        isVerified: true,
        verificationStatus: 'VERIFIED',
      },
    });
    const bookingDate = new Date(Date.now() + 5 * 86400_000).toISOString().slice(0, 10);
    const resId = `res_${ground.id}_main`;

    // Concurrent ground reservations for same slot -> only 1 succeeds
    const rResults = await Promise.allSettled([
      groundsService.createReservation(u1.id, ground.id, {
        resourceId: resId,
        slots: [{ bookingDate, startTime: '14:00', endTime: '15:00' }],
      }),
      groundsService.createReservation(u2.id, ground.id, {
        resourceId: resId,
        slots: [{ bookingDate, startTime: '14:00', endTime: '15:00' }],
      }),
    ]);
    const rFulfilled = rResults.filter((r): r is PromiseFulfilledResult<any> => r.status === 'fulfilled');
    const rRejected = rResults.filter((r) => r.status === 'rejected');
    expect(rFulfilled.length).toBe(1);
    expect(rRejected.length).toBe(1);

    const winnerUserId = rFulfilled[0].value.userId;
    const winnerResId = rFulfilled[0].value.id;

    // Concurrent wallet payments with DIFFERENT idempotency keys on same reservation -> only 1 deducts
    const pResults = await Promise.allSettled([
      walletService.payFromWallet(winnerUserId, {
        referenceType: 'GROUND_RESERVATION',
        referenceId: winnerResId,
        idempotencyKey: `conc_pay_a_${Date.now()}`,
      }),
      walletService.payFromWallet(winnerUserId, {
        referenceType: 'GROUND_RESERVATION',
        referenceId: winnerResId,
        idempotencyKey: `conc_pay_b_${Date.now()}`,
      }),
    ]);
    expect(pResults.filter((r) => r.status === 'fulfilled').length).toBe(1);
    expect(pResults.filter((r) => r.status === 'rejected').length).toBe(1);

    // Same idempotency key with DIFFERENT payload rejects
    const usedKey = `reuse_key_${Date.now()}`;
    const anotherRes = await groundsService.createReservation(u1.id, ground.id, {
      resourceId: resId,
      slots: [{ bookingDate, startTime: '16:00', endTime: '17:00' }],
    });
    await walletService.payFromWallet(u1.id, {
      referenceType: 'GROUND_RESERVATION',
      referenceId: anotherRes.id,
      idempotencyKey: usedKey,
    });
    await expect(
      walletService.payFromWallet(u1.id, {
        referenceType: 'GROUND_RESERVATION',
        referenceId: winnerResId,
        idempotencyKey: usedKey,
      }),
    ).rejects.toThrow('different payment reference');

    // Ledger reconciliation: initial balance (3000) + CREDITs - DEBITs == current balance
    const u1Txns = await prisma.walletTransaction.findMany({
      where: { walletId: w1.id, status: 'SUCCESS' },
    });
    const netDelta = u1Txns.reduce(
      (sum, t) => sum + (t.type === 'CREDIT' ? t.amount : -t.amount),
      0,
    );
    const u1WalletNow = await prisma.wallet.findUnique({ where: { id: w1.id } });
    expect(Math.round((3000 + netDelta) * 100)).toBe(Math.round((u1WalletNow?.balance ?? 0) * 100));
  });

  it('WEBHOOKS & REFUND RECONCILIATION: duplicate payment.captured credits once; refund.processed reconciles marketplace GATEWAY_REFUND_PENDING', async () => {
    process.env.RAZORPAY_WEBHOOK_SECRET = 'test_webhook_secret_123';
    const buyer = await prisma.user.create({
      data: { name: 'WH Buyer', email: `wh_${Date.now()}@test.local`, passwordHash: 'hash', role: Role.PLAYER },
    });
    const wallet = await prisma.wallet.create({ data: { userId: buyer.id, balance: 0, currency: 'INR' } });
    await prisma.topupOrder.create({
      data: {
        orderId: 'order_wh_001',
        userId: buyer.id,
        walletId: wallet.id,
        amount: 250,
        status: 'PENDING',
      },
    });

    const captureBody = Buffer.from(
      JSON.stringify({
        event: 'payment.captured',
        payload: {
          payment: {
            entity: {
              id: 'pay_wh_001',
              order_id: 'order_wh_001',
              amount: 25000,
              currency: 'INR',
              status: 'captured',
            },
          },
        },
      }),
    );
    const captureSig = crypto
      .createHmac('sha256', process.env.RAZORPAY_WEBHOOK_SECRET)
      .update(captureBody)
      .digest('hex');

    await walletService.processRazorpayWebhook(captureBody, captureSig);
    await walletService.processRazorpayWebhook(captureBody, captureSig); // duplicate delivery

    const wAfter = await prisma.wallet.findUnique({ where: { id: wallet.id } });
    expect(wAfter?.balance).toBe(250);

    // Marketplace gateway refund webhook reconciliation
    const prod = await prisma.product.create({
      data: { name: 'WH Jersey', category: 'Apparel', price: 800, stock: 5, sellerId: 'seller-wh' },
    });
    const gwOrder = await prisma.order.create({
      data: {
        orderNumber: `ORD-WH-${Date.now()}`,
        userId: buyer.id,
        subtotal: 800,
        walletAmountApplied: 0,
        totalAmount: 800,
        status: OrderStatus.CONFIRMED,
        paymentMethod: 'RAZORPAY',
        paymentStatus: 'PAID',
        paymentId: 'pay_mkt_wh_001',
        items: {
          create: [{ productId: prod.id, sellerId: 'seller-wh', quantity: 1, unitPrice: 800, price: 800 }],
        },
      },
    });

    const cancelled = await marketplaceService.cancelOrder(buyer.id, gwOrder.id, 'Need refund');
    expect(cancelled.data.refundStatus).toBe('GATEWAY_REFUND_PENDING');

    const refundBody = Buffer.from(
      JSON.stringify({
        event: 'refund.processed',
        payload: {
          refund: {
            entity: {
              id: 'rfnd_001',
              payment_id: 'pay_mkt_wh_001',
              amount: 80000,
            },
          },
        },
      }),
    );
    const refundSig = crypto
      .createHmac('sha256', process.env.RAZORPAY_WEBHOOK_SECRET)
      .update(refundBody)
      .digest('hex');
    const whRes: any = await walletService.processRazorpayWebhook(refundBody, refundSig);
    expect(whRes.reconciledOrders).toBe(1);

    const reconciledOrder = await prisma.order.findUnique({ where: { id: gwOrder.id } });
    expect(reconciledOrder?.refundStatus).toBe('REFUNDED');
  });

  it('PIN SECURITY: concurrent wrong PIN attempts trigger atomic lockout, expired lockout resets, and legacy HMAC PIN upgrades to scrypt', async () => {
    const user = await prisma.user.create({
      data: { name: 'PIN User', email: `pin_${Date.now()}@test.local`, passwordHash: 'hash', role: Role.PLAYER },
    });
    const legacyHash = crypto
      .createHmac('sha256', `playxera_wallet_user_${user.id}_salt_secure`)
      .update('2468')
      .digest('hex');

    await prisma.wallet.create({
      data: { userId: user.id, balance: 1000, currency: 'INR', pinHash: legacyHash },
    });

    // Legacy HMAC PIN verifies and transparently upgrades to scrypt
    const verifiedLegacy = await walletService.verifyWalletPin(user.id, { pin: '2468' });
    expect(verifiedLegacy.verified).toBe(true);
    const upgradedWallet = await prisma.wallet.findUnique({ where: { userId: user.id } });
    expect(upgradedWallet?.pinHash?.startsWith('scrypt:')).toBe(true);

    // 5 concurrent wrong PIN attempts -> locks out atomically
    await Promise.allSettled(
      Array.from({ length: 5 }, () => walletService.verifyWalletPin(user.id, { pin: '0000' })),
    );
    const lockedWallet = await prisma.wallet.findUnique({ where: { userId: user.id } });
    expect(lockedWallet?.pinFailedAttempts).toBeGreaterThanOrEqual(5);
    expect(lockedWallet?.pinLockedUntil).not.toBeNull();

    await expect(walletService.verifyWalletPin(user.id, { pin: '2468' })).rejects.toThrow('locked');

    // Simulate lockout expiry -> valid PIN succeeds and resets pinFailedAttempts to 0
    await prisma.wallet.update({
      where: { userId: user.id },
      data: { pinLockedUntil: new Date(Date.now() - 1000) },
    });
    const postExpiry = await walletService.verifyWalletPin(user.id, { pin: '2468' });
    expect(postExpiry.verified).toBe(true);
    const resetWallet = await prisma.wallet.findUnique({ where: { userId: user.id } });
    expect(resetWallet?.pinFailedAttempts).toBe(0);
    expect(resetWallet?.pinLockedUntil).toBeNull();
  });

  it('AUTH CONCURRENCY: concurrent refresh token rotation allows only one winner', async () => {
    const reg = await authService.register({
      name: 'Conc Auth',
      email: `concauth_${Date.now()}@test.local`,
      mobile: '9876543211',
      city: 'Jaipur',
      state: 'Rajasthan',
      password: 'Password123!',
      role: Role.PLAYER,
    });

    const rotResults = await Promise.allSettled([
      authService.refreshTokens({ refreshToken: reg.refreshToken }),
      authService.refreshTokens({ refreshToken: reg.refreshToken }),
    ]);
    expect(rotResults.filter((r) => r.status === 'fulfilled').length).toBe(1);
    expect(rotResults.filter((r) => r.status === 'rejected').length).toBe(1);
  });

  it('SCORING PERSISTENCE: scoring events and active player state survive fresh ScoringService restart with empty memory/disk', async () => {
    const org = await prisma.user.create({
      data: { name: 'Scorer Org', email: `scorer_${Date.now()}@test.local`, passwordHash: 'hash', role: Role.PLAYER },
    });
    const sportSlug = `cricket-${Date.now()}`;
    const sport = await prisma.sport.create({ data: { name: `Cricket_${Date.now()}`, slug: sportSlug } });
    const teamA = await prisma.team.create({
      data: { name: 'Alpha XI', sportId: sport.id, organizerId: org.id },
    });
    const teamB = await prisma.team.create({
      data: { name: 'Beta XI', sportId: sport.id, organizerId: org.id },
    });
    const match = await prisma.match.create({
      data: {
        title: 'Restart Persistence Match',
        sportId: sport.id,
        organizerId: org.id,
        status: 'UPCOMING',
        scheduledAt: new Date(),
        matchTeams: {
          create: [{ teamId: teamA.id }, { teamId: teamB.id }],
        },
      },
    });
    const p1 = await prisma.user.create({
      data: { name: 'Striker', email: `p1_${Date.now()}@test.local`, passwordHash: 'hash', role: Role.PLAYER },
    });
    const p2 = await prisma.user.create({
      data: { name: 'NonStriker', email: `p2_${Date.now()}@test.local`, passwordHash: 'hash', role: Role.PLAYER },
    });
    const b1 = await prisma.user.create({
      data: { name: 'Bowler', email: `b1_${Date.now()}@test.local`, passwordHash: 'hash', role: Role.PLAYER },
    });
    const pl1 = await prisma.playerProfile.create({ data: { userId: p1.id } });
    const pl2 = await prisma.playerProfile.create({ data: { userId: p2.id } });
    const bl1 = await prisma.playerProfile.create({ data: { userId: b1.id } });

    const gatewayStub = { broadcastMatchScoreUpdated: jest.fn() } as any;
    const scoring1 = new ScoringService(prisma as unknown as PrismaService, gatewayStub);
    await scoring1.updateActivePlayers(
      match.id,
      {
        strikerId: pl1.id,
        nonStrikerId: pl2.id,
        bowlerId: bl1.id,
        innings: 'INNINGS_1',
        battingTeamId: teamA.id,
        bowlingTeamId: teamB.id,
        maxOvers: 10,
      },
      org.id,
      Role.PLAYER,
    );
    await scoring1.createScoringEvent(match.id, org.id, Role.PLAYER, {
      teamId: teamA.id,
      playerId: pl1.id,
      secondaryPlayerId: pl2.id,
      gameType: 'CRICKET',
      eventType: 'SIX',
      eventValue: 6,
      period: 'INNINGS_1',
      clientEventId: `evt_restart_${Date.now()}`,
      metadata: { strikerId: pl1.id, nonStrikerId: pl2.id, bowlerId: bl1.id },
    });

    // Simulate cold restart: brand-new ScoringService instance with cleared in-memory caches
    const dbEvents = await prisma.matchScoringEvent.findMany({ where: { matchId: match.id } });
    expect(dbEvents.length).toBe(1);

    const scoring2 = new ScoringService(prisma as unknown as PrismaService, gatewayStub);
    (scoring2 as any).matchEventsStore.clear();
    (scoring2 as any).activePlayerStateStore.clear();

    const scorecard = await scoring2.getLiveScorecard(match.id);
    const teamARuns =
      scorecard.teams[0]?.id === teamA.id
        ? scorecard.score.homeScore
        : scorecard.score.awayScore;
    expect(teamARuns).toBe(6);
    expect(scorecard.maxOvers).toBe(10);
    expect((scorecard.activeState as any).strikerId).toBe(pl1.id);
    expect((scorecard.activeState as any).bowlerId).toBe(bl1.id);
  });

  it('MKT-SETTLEMENT: credits seller wallet exactly once with 2% fee & proportional coupon discount on DELIVERED', async () => {
    const buyer = await prisma.user.create({
      data: { name: 'Settle Buyer', email: `sb_${Date.now()}@test.local`, passwordHash: 'hash', role: Role.PLAYER },
    });
    const sellerA = await prisma.user.create({
      data: { name: 'Seller A', email: `sa_${Date.now()}@test.local`, passwordHash: 'hash', role: Role.PLAYER },
    });
    const sellerB = await prisma.user.create({
      data: { name: 'Seller B', email: `sb2_${Date.now()}@test.local`, passwordHash: 'hash', role: Role.PLAYER },
    });
    await prisma.wallet.create({ data: { userId: sellerA.id, balance: 0, currency: 'INR' } });

    const prodA = await prisma.product.create({
      data: { name: 'Settle Bat', category: 'Cricket', price: 1000, stock: 5, sellerId: sellerA.id },
    });
    const prodB = await prisma.product.create({
      data: { name: 'Settle Shoes', category: 'Footwear', price: 1000, stock: 5, sellerId: sellerB.id },
    });

    const mktSvc = new MarketplaceService(prisma as unknown as PrismaService, walletService);
    const order = await prisma.order.create({
      data: {
        orderNumber: `ORD-SET-${Date.now()}`,
        userId: buyer.id,
        subtotal: 2000,
        couponDiscount: 200,
        walletAmountApplied: 0,
        totalAmount: 1800,
        status: OrderStatus.SHIPPED,
        paymentMethod: 'RAZORPAY',
        paymentStatus: 'PAID',
        items: {
          create: [
            { productId: prodA.id, sellerId: sellerA.id, quantity: 1, unitPrice: 1000, price: 1000, fulfillmentStatus: OrderStatus.SHIPPED },
            { productId: prodB.id, sellerId: sellerB.id, quantity: 1, unitPrice: 1000, price: 1000, fulfillmentStatus: OrderStatus.CONFIRMED },
          ],
        },
      },
    });

    await mktSvc.updateSellerOrderStatus(sellerA.id, order.id, { status: OrderStatus.DELIVERED });
    // Duplicate delivery status call must be idempotent
    await mktSvc.updateSellerOrderStatus(sellerA.id, order.id, { status: OrderStatus.DELIVERED });

    const wA = await prisma.wallet.findUnique({ where: { userId: sellerA.id } });
    expect(wA?.balance).toBe(882); // 1000 - 100 coupon share = 900; minus 2% (18) = 882
    const wB = await prisma.wallet.findUnique({ where: { userId: sellerB.id } });
    expect(wB).toBeNull(); // seller B has not delivered yet
  });
});
