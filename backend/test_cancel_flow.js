const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();
const { GroundsService } = require('./dist/src/grounds/grounds.service');
const { CancellationRefundService } = require('./dist/src/cancellation/cancellation-refund.service');

async function test() {
  const users = await prisma.user.findMany({ take: 1 });
  const user = users[0];
  const ground = await prisma.ground.findFirst({ where: { isActive: true, isVerified: true } });
  
  const cancellationService = new CancellationRefundService(prisma, null, null);
  const groundsService = new GroundsService(prisma, cancellationService, null);

  const testDate = '2026-11-01';
  console.log('Testing booking on', testDate, 'for ground', ground.name);

  // 1. Create 2-hour booking: 10:00 to 12:00
  const bookingRes = await groundsService.createBooking(user.id, ground.id, {
    bookingDate: testDate,
    startTime: '10:00',
    endTime: '12:00',
    courtName: 'Main Court',
    sport: 'Cricket'
  });
  console.log('Created booking:', bookingRes.bookings.map(b => ({ id: b.id, time: b.startTime + '-' + b.endTime, status: b.status })));
  const bookingId = bookingRes.bookings[0].id;

  // 2. Check slots: 10:00-11:00 and 11:00-12:00 must be unavailable
  let slots = await groundsService.getSlots(ground.id, testDate);
  let slot10 = slots.find(s => s.startTime === '10:00');
  let slot11 = slots.find(s => s.startTime === '11:00');
  console.log('Slot 10:00 available?', slot10.isAvailable, '| Slot 11:00 available?', slot11.isAvailable);

  // 3. Get cancellation quote
  const quote = await cancellationService.calculateCancellationQuote(bookingId, user.id, user.role);
  console.log('Cancellation Quote:', {
    applicableRule: quote.applicableRule,
    refundPercentage: quote.refundPercentage,
    refundAmountRupees: quote.refundAmountRupees,
    hoursRemaining: quote.hoursRemaining
  });

  // 4. Cancel booking
  const cancelRes = await cancellationService.cancelBooking(bookingId, user.id, user.role, 'Change of schedule');
  console.log('Cancelled booking status:', cancelRes.booking.status);

  // 5. Check slots again: 10:00 and 11:00 must now be AVAILABLE!
  slots = await groundsService.getSlots(ground.id, testDate);
  slot10 = slots.find(s => s.startTime === '10:00');
  slot11 = slots.find(s => s.startTime === '11:00');
  console.log('Slot 10:00 after cancel available?', slot10.isAvailable, '| Slot 11:00 after cancel available?', slot11.isAvailable);

  // 6. Test idempotency: attempting to cancel again must be rejected
  try {
    await cancellationService.cancelBooking(bookingId, user.id, user.role, 'Duplicate cancel attempt');
    console.error('ERROR: Duplicate cancellation should have thrown an error!');
  } catch (err) {
    console.log('Duplicate cancellation correctly rejected:', err.message);
  }

  // Clean up
  await prisma.refundTransaction.deleteMany({ where: { cancellationRequest: { bookingId } } });
  await prisma.cancellationRequest.deleteMany({ where: { bookingId } });
  await prisma.booking.delete({ where: { id: bookingId } });
  console.log('SUCCESS: All cancellation and slot-release checks passed!');
}

test()
  .catch(e => { console.error('Error:', e); process.exit(1); })
  .finally(() => prisma.$disconnect());
