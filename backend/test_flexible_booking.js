const { PrismaClient } = require('@prisma/client');
const assert = require('assert');
const prisma = new PrismaClient();
const { GroundsService } = require('./dist/src/grounds/grounds.service');

async function runTests() {
  console.log('================================================================');
  console.log('Playxera - Flexible Ground Booking Integration & Validation Tests');
  console.log('================================================================\n');

  const users = await prisma.user.findMany({ take: 2 });
  if (users.length < 2) {
    throw new Error('Need at least 2 users in database for concurrency & isolation tests');
  }

  const userA = users[0];
  const userB = users[1];
  console.log(`Test Users: User A (${userA.email}), User B (${userB.email})`);

  let ground = await prisma.ground.findFirst({
    where: { isActive: true, isVerified: true },
  });

  if (!ground) {
    throw new Error('No active verified ground found in database');
  }

  // Ensure ground has known operating hours and price for deterministic tests
  ground = await prisma.ground.update({
    where: { id: ground.id },
    data: {
      openingTime: '06:00',
      closingTime: '23:00',
      pricePerHour: 1000,
      weekendPrice: null,
      peakHourPrice: null,
    },
  });

  const groundsService = new GroundsService(prisma, null, null);
  const tomorrow = new Date(Date.now() + 86400000);
  const testDate = tomorrow.toISOString().split('T')[0]; // Dynamic tomorrow test date

  // Cleanup any old test bookings for this date
  await prisma.booking.deleteMany({
    where: {
      groundId: ground.id,
      bookingDate: {
        gte: new Date(`${testDate}T00:00:00.000Z`),
        lte: new Date(`${testDate}T23:59:59.999Z`),
      },
    },
  });

  console.log(`Using Ground: "${ground.name}" (ID: ${ground.id})`);
  console.log(`Operating Hours: ${ground.openingTime} - ${ground.closingTime}, Price: ₹${ground.pricePerHour}/hr\n`);

  // -------------------------------------------------------------
  // Scenario 1: Verify getSlots honors operating hours & pricing
  // -------------------------------------------------------------
  console.log('Scenario 1: Fetch dynamic hourly slots from operating hours...');
  const initialSlots = await groundsService.getSlots(ground.id, testDate);
  assert(initialSlots.length > 0, 'Slots must be generated');
  console.log(`   -> Generated ${initialSlots.length} hourly slots (${initialSlots[0].startTime} to ${initialSlots[initialSlots.length - 1].endTime})`);
  assert.strictEqual(initialSlots[0].startTime, '06:00', 'Earliest slot must start at openingTime 06:00');
  assert.strictEqual(initialSlots[initialSlots.length - 1].endTime, '23:00', 'Latest slot must end at closingTime 23:00');
  assert(initialSlots.every(s => s.price === ground.pricePerHour), 'Slot price should match configured pricePerHour');
  console.log('   -> PASS: Operating hours and slot pricing verified.\n');

  // -------------------------------------------------------------
  // Scenario 2: Book One Hour (07:00 - 08:00)
  // -------------------------------------------------------------
  console.log('Scenario 2: Book 1 Hour (07:00 - 08:00)...');
  const book1Hr = await groundsService.createBooking(userA.id, ground.id, {
    bookingDate: testDate,
    startTime: '07:00',
    endTime: '08:00',
    courtName: 'Main Turf',
    sport: 'Cricket',
  });
  assert(book1Hr && book1Hr.bookings && book1Hr.bookings.length === 1, '1 booking should be created');
  const b1 = book1Hr.bookings[0];
  // Expected price: 1 hr * 1000 = 1000 base. 2% fee = 20. 18% GST on (1020) = 183.6. Total = 1203.60
  assert.strictEqual(b1.amount, 1203.6, `Total amount should be ₹1203.60, got ${b1.amount}`);
  console.log(`   -> Booking created: ID=${b1.id}, Amount=₹${b1.amount}, Status=${b1.status}`);
  console.log('   -> PASS: 1-hour booking and price calculation verified.\n');

  // -------------------------------------------------------------
  // Scenario 3: Verify Booked Slot is marked unavailable in getSlots
  // -------------------------------------------------------------
  console.log('Scenario 3: Verify 07:00 - 08:00 is now marked UNAVAILABLE...');
  const slotsAfterB1 = await groundsService.getSlots(ground.id, testDate);
  const slot07 = slotsAfterB1.find(s => s.startTime === '07:00');
  assert(slot07 && slot07.isAvailable === false, 'Slot 07:00 must be marked unavailable/booked');
  const slot08 = slotsAfterB1.find(s => s.startTime === '08:00');
  assert(slot08 && slot08.isAvailable === true, 'Slot 08:00 should remain available');
  console.log('   -> PASS: Slot status transition to booked verified.\n');

  // -------------------------------------------------------------
  // Scenario 4: Book Two Consecutive Hours (09:00 - 11:00)
  // -------------------------------------------------------------
  console.log('Scenario 4: Book 2 Consecutive Hours (09:00 - 11:00)...');
  const book2Hrs = await groundsService.createBooking(userA.id, ground.id, {
    bookingDate: testDate,
    startTime: '09:00',
    endTime: '11:00',
    courtName: 'Main Turf',
    sport: 'Cricket',
  });
  assert(book2Hrs && book2Hrs.bookings && book2Hrs.bookings.length === 1, '2-hour booking created');
  const b2 = book2Hrs.bookings[0];
  // Base = 2 * 1000 = 2000. 2% fee = 40. 18% GST on (2040) = 367.2. Total = 2407.20
  assert.strictEqual(b2.amount, 2407.2, `Total amount should be ₹2407.20, got ${b2.amount}`);
  console.log(`   -> Booking created: ID=${b2.id}, Amount=₹${b2.amount}, Duration=2 hrs`);
  console.log('   -> PASS: 2-hour consecutive booking verified.\n');

  // -------------------------------------------------------------
  // Scenario 5: Book Three Consecutive Hours (14:00 - 17:00)
  // -------------------------------------------------------------
  console.log('Scenario 5: Book 3 Consecutive Hours (14:00 - 17:00)...');
  const book3Hrs = await groundsService.createBooking(userA.id, ground.id, {
    bookingDate: testDate,
    startTime: '14:00',
    endTime: '17:00',
    courtName: 'Main Turf',
    sport: 'Cricket',
  });
  assert(book3Hrs && book3Hrs.bookings && book3Hrs.bookings.length === 1, '3-hour booking created');
  const b3 = book3Hrs.bookings[0];
  // Base = 3 * 1000 = 3000. 2% fee = 60. 18% GST on (3060) = 550.8. Total = 3610.80
  assert.strictEqual(b3.amount, 3610.8, `Total amount should be ₹3610.80, got ${b3.amount}`);
  console.log(`   -> Booking created: ID=${b3.id}, Amount=₹${b3.amount}, Duration=3 hrs`);
  console.log('   -> PASS: 3-hour consecutive booking verified.\n');

  // -------------------------------------------------------------
  // Scenario 6: Attempt to Book Beyond Operating Hours
  // -------------------------------------------------------------
  console.log('Scenario 6: Attempt to book beyond operating hours (04:00 - 06:00)...');
  let errBeyondHours = null;
  try {
    await groundsService.createBooking(userA.id, ground.id, {
      bookingDate: testDate,
      startTime: '04:00',
      endTime: '06:00',
    });
  } catch (err) {
    errBeyondHours = err;
  }
  assert(errBeyondHours, 'Booking outside operating hours must be rejected');
  console.log(`   -> Correctly rejected with message: "${errBeyondHours.message}"`);
  console.log('   -> PASS: Operating hours validation enforced.\n');

  // -------------------------------------------------------------
  // Scenario 7: Attempt Overlapping Booking (Same Slot)
  // -------------------------------------------------------------
  console.log('Scenario 7: Attempt to book already booked slot (07:00 - 08:00)...');
  let errOverlap = null;
  try {
    await groundsService.createBooking(userB.id, ground.id, {
      bookingDate: testDate,
      startTime: '07:00',
      endTime: '08:00',
    });
  } catch (err) {
    errOverlap = err;
  }
  assert(errOverlap, 'Overlapping booking must be rejected');
  console.log(`   -> Correctly rejected with message: "${errOverlap.message}"`);
  console.log('   -> PASS: Overlap prevention enforced.\n');

  // -------------------------------------------------------------
  // Scenario 8: Concurrent Booking Race Condition Test
  // -------------------------------------------------------------
  console.log('Scenario 8: Concurrent booking race condition test (18:00 - 19:00)...');
  const promises = [
    groundsService.createBooking(userA.id, ground.id, {
      bookingDate: testDate,
      startTime: '18:00',
      endTime: '19:00',
    }),
    groundsService.createBooking(userB.id, ground.id, {
      bookingDate: testDate,
      startTime: '18:00',
      endTime: '19:00',
    }),
  ];

  const results = await Promise.allSettled(promises);
  const fulfilled = results.filter(r => r.status === 'fulfilled');
  const rejected = results.filter(r => r.status === 'rejected');

  assert.strictEqual(fulfilled.length, 1, 'Exactly one concurrent booking must succeed');
  assert.strictEqual(rejected.length, 1, 'Exactly one concurrent booking must be rejected with overlap conflict');
  console.log(`   -> 1 succeeded, 1 rejected with: "${rejected[0].reason.message}"`);
  console.log('   -> PASS: Concurrency race condition prevented via DB transactions.\n');

  // -------------------------------------------------------------
  // Scenario 9: Cancellation Policy Verification
  // -------------------------------------------------------------
  console.log('Scenario 9: Verify Cancellation Policy configuration...');
  const policy = await groundsService.getCancellationPolicy(ground.id);
  assert(policy, 'Policy should be returned');
  assert.strictEqual(policy.tier1Hours, 24, 'Tier 1 must be 24h');
  assert.strictEqual(policy.tier1RefundPercentage, 100, 'Tier 1 refund must be 100%');
  assert.strictEqual(policy.tier2Hours, 12, 'Tier 2 must be 12h');
  assert.strictEqual(policy.tier2RefundPercentage, 50, 'Tier 2 refund must be 50%');
  console.log(`   -> Policy description: "${policy.description}"`);
  console.log('   -> PASS: Cancellation policy configuration verified.\n');

  // -------------------------------------------------------------
  // Scenario 10: Verify MySQL Persistence & User Retrieval
  // -------------------------------------------------------------
  console.log('Scenario 10: Verify persistence in MySQL & User retrieval...');
  const userBookings = await groundsService.getUserBookings(userA.id);
  const found = userBookings.filter(b => b.groundId === ground.id && b.bookingDate.toISOString().startsWith(testDate));
  assert(found.length >= 3, 'User A should have at least 3 confirmed bookings in MySQL');
  console.log(`   -> Successfully retrieved ${found.length} persisted bookings for User A`);
  console.log('   -> PASS: MySQL persistence and user query verified.\n');

  console.log('================================================================');
  console.log('ALL 10 VERIFICATION SCENARIOS PASSED WITH ZERO ERRORS!');
  console.log('================================================================');
}

runTests()
  .catch((e) => {
    console.error('TEST FAILED:', e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
