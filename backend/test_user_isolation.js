const { PrismaClient } = require('@prisma/client');
const assert = require('assert');
const prisma = new PrismaClient();
const { GroundsService } = require('./dist/src/grounds/grounds.service');

async function runTest() {
  const users = await prisma.user.findMany({ take: 2 });
  if (users.length < 2) {
    console.log('Need at least 2 users in db to test user isolation, skipping multi-user test');
    return;
  }

  const userA = users[0];
  const userB = users[1];
  const ground = await prisma.ground.findFirst({ where: { isActive: true, isVerified: true } });
  if (!ground) {
    console.log('No active ground found, skipping');
    return;
  }

  const groundsService = new GroundsService(prisma, null);
  const tomorrow = new Date(Date.now() + 86400000);
  const testDate = tomorrow.toISOString().split('T')[0];
  const startTime = '14:00';
  const endTime = '15:00';

  // Ensure clean test state
  await prisma.booking.deleteMany({
    where: {
      groundId: ground.id,
      bookingDate: new Date(`${testDate}T00:00:00.000Z`),
      startTime,
    },
  });

  console.log(`1. Testing User A (${userA.email}) booking ground slot ${testDate} ${startTime}-${endTime}...`);
  const bookingA = await groundsService.createBooking(userA.id, ground.id, {
    bookingDate: testDate,
    startTime,
    endTime,
    dateSlots: [{ bookingDate: testDate, startTime, endTime }],
  });
  const bookingsList = Array.isArray(bookingA) ? bookingA : (bookingA.bookings || []);
  assert(bookingsList.length > 0, 'Booking A should be created');
  const createdBookingId = bookingsList[0].id;
  console.log('   -> Booking A created successfully with ID:', createdBookingId);

  console.log(`2. Verifying User A sees their booking in getUserBookings...`);
  const userABookings = await groundsService.getUserBookings(userA.id);
  const foundInA = userABookings.some(b => b.id === createdBookingId);
  assert(foundInA, 'User A should see their own booking');
  console.log('   -> Verified: User A sees their booking.');

  console.log(`3. Verifying User B (${userB.email}) DOES NOT see User A\'s booking...`);
  const userBBookings = await groundsService.getUserBookings(userB.id);
  const foundInB = userBBookings.some(b => b.id === createdBookingId);
  assert(!foundInB, 'User B must NOT see User A\'s booking!');
  console.log('   -> Verified: User B does NOT see User A\'s booking!');

  console.log(`4. Verifying slot availability in getSlots...`);
  const slots = await groundsService.getSlots(ground.id, testDate);
  const targetSlot = slots.find(s => s.startTime === startTime);
  assert(targetSlot && targetSlot.isAvailable === false, 'Slot 14:00 should now be marked isAvailable: false');
  console.log('   -> Verified: Slot 14:00-15:00 is correctly marked isAvailable: false');

  console.log(`5. Verifying User B cannot double-book the same slot...`);
  let overlapCaught = false;
  try {
    await groundsService.createBooking(userB.id, ground.id, {
      bookingDate: testDate,
      startTime,
      endTime,
      dateSlots: [{ bookingDate: testDate, startTime, endTime }],
    });
  } catch (err) {
    overlapCaught = true;
    console.log('   -> Overlap rejected with error:', err.message);
  }
  assert(overlapCaught, 'Double-booking must be rejected!');

  // Cleanup
  await prisma.booking.delete({ where: { id: createdBookingId } });
  console.log('6. Cleanup completed. All assertions passed!\n');
}

runTest()
  .catch((e) => {
    console.error('Test failed:', e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
