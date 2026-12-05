import * as dotenv from 'dotenv';
import * as path from 'path';
import { PrismaClient, Role, OrderStatus } from '@prisma/client';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { PrismaService } from '../src/prisma/prisma.service';
import { WalletService } from '../src/wallet/wallet.service';
import { GroundsService } from '../src/grounds/grounds.service';
import { MarketplaceService } from '../src/marketplace/marketplace.service';
import { AuthService } from '../src/auth/auth.service';
import { JwtStrategy } from '../src/auth/strategies/jwt.strategy';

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
});
