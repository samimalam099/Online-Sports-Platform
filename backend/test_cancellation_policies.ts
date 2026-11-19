import { PrismaClient, Role } from '@prisma/client';
import { CancellationRefundService } from './src/cancellation/cancellation-refund.service';
import { PoliciesService } from './src/policies/policies.service';
import * as assert from 'assert';

async function runTests() {
  console.log('--- STARTING PLAYXERA POLICY & REFUND ENGINE TESTS ---');
  const prisma = new PrismaClient();
  await prisma.$connect();
  console.log('Connected to MySQL playxera_db.');

  const policiesService = new PoliciesService(prisma as any);
  const mockWalletService = { processRefundToWallet: async () => ({}) };
  const cancellationService = new CancellationRefundService(prisma as any, mockWalletService as any);

  // 0. Seed initial policies if not already present
  await policiesService.seedInitialPolicies();
  const allPolicies = await policiesService.getAllPublishedPolicies();
  console.log(`Found ${allPolicies.length} published policies in database.`);
  assert.ok(allPolicies.length >= 11, 'Expected at least 11 published policies in database');

  // Verify policy acceptance recording
  const testUser = await prisma.user.findFirst();
  assert.ok(testUser, 'Must have at least one user in database');
  const refundPolicy = await policiesService.getPolicyByType('REFUND_CANCELLATION');
  assert.ok(refundPolicy, 'REFUND_CANCELLATION policy must exist');

  const acceptanceResult = await policiesService.recordUserAcceptance(
    testUser.id,
    refundPolicy.versionId,
    '127.0.0.1',
    'TestRunner',
  );
  console.log('Policy acceptance recorded:', acceptanceResult.message);
  assert.strictEqual(acceptanceResult.policyType, 'REFUND_CANCELLATION');

  // Setup test ground and dummy user bookings
  let ground = await prisma.ground.findFirst();
  if (!ground) {
    ground = await prisma.ground.create({
      data: {
        name: 'Wankhede Test Turf',
        slug: `test-turf-${Date.now()}`,
        city: 'Mumbai',
        pricePerHour: 1000,
        ownerId: testUser.id,
      },
    });
  }

  const otherUser = await prisma.user.findFirst({
    where: { id: { not: testUser.id } },
  }) || await prisma.user.create({
    data: {
      name: 'Other Player',
      email: `other_${Date.now()}@test.com`,
      passwordHash: 'dummy',
      role: Role.PLAYER,
    },
  });

  const now = new Date();

  // SCENARIO 1: Cancellation 48 hours before start -> 100% refund (Rule A)
  const d48 = new Date(now.getTime() + 48 * 60 * 60 * 1000 + 60000);
  const bk48 = await prisma.booking.create({
    data: {
      userId: testUser.id,
      groundId: ground.id,
      venueName: ground.name,
      title: 'Ground Booking 48h',
      bookingDate: d48,
      startTime: `${d48.getHours().toString().padStart(2, '0')}:${d48.getMinutes().toString().padStart(2, '0')}`,
      endTime: `${(d48.getHours() + 1).toString().padStart(2, '0')}:${d48.getMinutes().toString().padStart(2, '0')}`,
      amount: 1000,
    },
  });
  const quote1 = await cancellationService.calculateCancellationQuote(bk48.id, testUser.id, Role.PLAYER);
  assert.strictEqual(quote1.refundPercentage, 100, 'Scenario 1: 48h must give 100% refund');
  assert.strictEqual(quote1.applicableRule, 'RULE_A_100_PERCENT');
  assert.strictEqual(quote1.refundAmountPaise, 100000);
  console.log('✅ Scenario 1 Passed: 48h cancellation = 100% refund (Rule A)');

  // SCENARIO 2: Cancellation exactly 24 hours before start -> 100% refund (Rule A)
  const d24 = new Date(now.getTime() + 24 * 60 * 60 * 1000 + 60000); // 24h + 1m
  const bk24 = await prisma.booking.create({
    data: {
      userId: testUser.id,
      groundId: ground.id,
      venueName: ground.name,
      title: 'Ground Booking 24h',
      bookingDate: d24,
      startTime: `${d24.getHours().toString().padStart(2, '0')}:${d24.getMinutes().toString().padStart(2, '0')}`,
      endTime: `${(d24.getHours() + 1).toString().padStart(2, '0')}:${d24.getMinutes().toString().padStart(2, '0')}`,
      amount: 1000,
    },
  });
  const quote2 = await cancellationService.calculateCancellationQuote(bk24.id, testUser.id, Role.PLAYER);
  assert.strictEqual(quote2.refundPercentage, 100, 'Scenario 2: 24h must give 100% refund');
  assert.strictEqual(quote2.applicableRule, 'RULE_A_100_PERCENT');
  console.log('✅ Scenario 2 Passed: 24h cancellation = 100% refund (Rule A)');

  // SCENARIO 3: Cancellation 18 hours before start -> 50% refund (Rule B)
  const d18 = new Date(now.getTime() + 18 * 60 * 60 * 1000 + 60000);
  const bk18 = await prisma.booking.create({
    data: {
      userId: testUser.id,
      groundId: ground.id,
      venueName: ground.name,
      title: 'Ground Booking 18h',
      bookingDate: d18,
      startTime: `${d18.getHours().toString().padStart(2, '0')}:${d18.getMinutes().toString().padStart(2, '0')}`,
      endTime: `${(d18.getHours() + 1).toString().padStart(2, '0')}:${d18.getMinutes().toString().padStart(2, '0')}`,
      amount: 1000,
    },
  });
  const quote3 = await cancellationService.calculateCancellationQuote(bk18.id, testUser.id, Role.PLAYER);
  assert.strictEqual(quote3.refundPercentage, 50, 'Scenario 3: 18h must give 50% refund');
  assert.strictEqual(quote3.applicableRule, 'RULE_B_50_PERCENT');
  assert.strictEqual(quote3.refundAmountPaise, 50000);
  assert.strictEqual(quote3.retainedAmountPaise, 50000);
  console.log('✅ Scenario 3 Passed: 18h cancellation = 50% refund (Rule B)');

  // SCENARIO 4: Cancellation exactly 12 hours before start -> 50% refund (Rule B)
  const d12 = new Date(now.getTime() + 12 * 60 * 60 * 1000 + 60000);
  const bk12 = await prisma.booking.create({
    data: {
      userId: testUser.id,
      groundId: ground.id,
      venueName: ground.name,
      title: 'Ground Booking 12h',
      bookingDate: d12,
      startTime: `${d12.getHours().toString().padStart(2, '0')}:${d12.getMinutes().toString().padStart(2, '0')}`,
      endTime: `${(d12.getHours() + 1).toString().padStart(2, '0')}:${d12.getMinutes().toString().padStart(2, '0')}`,
      amount: 1000,
    },
  });
  const quote4 = await cancellationService.calculateCancellationQuote(bk12.id, testUser.id, Role.PLAYER);
  assert.strictEqual(quote4.refundPercentage, 50, 'Scenario 4: 12h must give 50% refund');
  assert.strictEqual(quote4.applicableRule, 'RULE_B_50_PERCENT');
  console.log('✅ Scenario 4 Passed: 12h cancellation = 50% refund (Rule B)');

  // SCENARIO 5: Cancellation 6 hours before start -> 0% refund (Rule C)
  const d6 = new Date(now.getTime() + 6 * 60 * 60 * 1000);
  const bk6 = await prisma.booking.create({
    data: {
      userId: testUser.id,
      groundId: ground.id,
      venueName: ground.name,
      title: 'Ground Booking 6h',
      bookingDate: d6,
      startTime: `${d6.getHours().toString().padStart(2, '0')}:${d6.getMinutes().toString().padStart(2, '0')}`,
      endTime: `${(d6.getHours() + 1).toString().padStart(2, '0')}:${d6.getMinutes().toString().padStart(2, '0')}`,
      amount: 1000,
    },
  });
  const quote5 = await cancellationService.calculateCancellationQuote(bk6.id, testUser.id, Role.PLAYER);
  assert.strictEqual(quote5.refundPercentage, 0, 'Scenario 5: 6h must give 0% refund');
  assert.strictEqual(quote5.applicableRule, 'RULE_C_LESS_THAN_12_HOURS');
  assert.strictEqual(quote5.refundAmountPaise, 0);
  assert.strictEqual(quote5.retainedAmountPaise, 100000);
  assert.strictEqual(quote5.allowExceptionalReview, true);
  console.log('✅ Scenario 5 Passed: 6h cancellation = 0% refund (Rule C)');

  // SCENARIO 6: Organizer / Ground Owner cancels -> 100% refund (Rule D)
  const d6Owner = new Date(now.getTime() + 7 * 60 * 60 * 1000);
  const bkOwner = await prisma.booking.create({
    data: {
      userId: testUser.id,
      groundId: ground.id,
      venueName: ground.name,
      title: 'Ground Booking Owner Cancel',
      bookingDate: d6Owner, // less than 12h, but owner cancels
      startTime: `${d6Owner.getHours().toString().padStart(2, '0')}:${d6Owner.getMinutes().toString().padStart(2, '0')}`,
      endTime: `${(d6Owner.getHours() + 1).toString().padStart(2, '0')}:${d6Owner.getMinutes().toString().padStart(2, '0')}`,
      amount: 1000,
    },
  });
  const quote6 = await cancellationService.calculateCancellationQuote(
    bkOwner.id,
    ground.ownerId || testUser.id,
    Role.GROUND_OWNER,
  );
  assert.strictEqual(quote6.refundPercentage, 100, 'Scenario 6: Owner cancellation must give 100% refund');
  assert.strictEqual(quote6.applicableRule, 'RULE_D_OWNER_CANCEL');
  console.log('✅ Scenario 6 Passed: Ground Owner cancellation = 100% refund (Rule D)');

  // SCENARIO 8 & 10: Booking cancellation execution and preventing duplicate cancellations/refunds
  const cancelResult = await cancellationService.cancelBooking(
    bk18.id,
    testUser.id,
    Role.PLAYER,
    'Player injured in practice',
  );
  assert.ok(cancelResult.cancellation, 'Cancellation record must be created');
  assert.ok(cancelResult.refundTransaction, 'Refund transaction must be created');
  assert.strictEqual(cancelResult.cancellation.refundPercentage, 50);

  // Attempt duplicate cancellation on the same booking
  let duplicateCaught = false;
  try {
    await cancellationService.cancelBooking(bk18.id, testUser.id, Role.PLAYER, 'Duplicate attempt');
  } catch (err: any) {
    duplicateCaught = true;
    console.log('Duplicate cancellation correctly blocked:', err.message);
  }
  assert.ok(duplicateCaught, 'Scenario 8/10: Duplicate cancellation must be blocked');
  console.log('✅ Scenario 8 & 10 Passed: Duplicate cancellation prevented');

  // SCENARIO 9: Unauthorized user tries to cancel another user\'s booking -> reject
  let unauthorizedCaught = false;
  try {
    await cancellationService.calculateCancellationQuote(bk48.id, otherUser.id, Role.PLAYER);
  } catch (err: any) {
    unauthorizedCaught = true;
    console.log('Unauthorized cancellation correctly blocked:', err.message);
  }
  assert.ok(unauthorizedCaught, 'Scenario 9: Unauthorized user cancel must be rejected with 403');
  console.log('✅ Scenario 9 Passed: Unauthorized user cancellation rejected');

  // SCENARIO 7: Payment failure / pending or success refund verification
  const statusCheck = await cancellationService.getBookingRefundStatus(bk18.id, testUser.id, Role.PLAYER);
  assert.strictEqual(statusCheck.isCancelled, true);
  assert.ok(['SUCCESS', 'PENDING'].includes(statusCheck.refundTransactions![0].status));
  console.log('✅ Scenario 7 Passed: Refund transaction processed with status:', statusCheck.refundTransactions![0].status);

  // Clean up test bookings
  await prisma.refundTransaction.deleteMany({
    where: { cancellationRequestId: cancelResult.cancellation.id },
  });
  await prisma.cancellationRequest.deleteMany({
    where: { bookingId: { in: [bk48.id, bk24.id, bk18.id, bk12.id, bk6.id, bkOwner.id] } },
  });
  await prisma.booking.deleteMany({
    where: { id: { in: [bk48.id, bk24.id, bk18.id, bk12.id, bk6.id, bkOwner.id] } },
  });

  await prisma.$disconnect();
  console.log('--- ALL TEST SCENARIOS PASSED CLEANLY ---');
}

runTests().catch((e) => {
  console.error('TEST FAILED:', e);
  process.exit(1);
});
