const http = require('http');
const { PrismaClient } = require('@prisma/client');
const jwt = require('jsonwebtoken');
require('dotenv').config({ path: require('path').resolve(__dirname, '../.env') });

async function testHttp() {
  const prisma = new PrismaClient();
  const user = await prisma.user.findFirst();
  const secret = process.env.JWT_ACCESS_SECRET || 'change_this_access_secret';
  const token = jwt.sign({ id: user.id, sub: user.id, email: user.email, role: user.role }, secret);

  const ground = await prisma.ground.findFirst({ where: { isActive: true, isVerified: true } });

  // Create a test booking directly in prisma
  const b = await prisma.booking.create({
    data: {
      userId: user.id,
      groundId: ground.id,
      venueName: ground.name,
      title: 'Ground Booking - ' + ground.name,
      bookingDate: new Date(Date.now() + 86400000),
      startTime: '14:00',
      endTime: '15:00',
      amount: 1200,
      status: 'CONFIRMED'
    }
  });

  // Call POST /api/v1/bookings/:id/cancellation-quote
  const reqQuote = http.request({
    hostname: '127.0.0.1',
    port: 3000,
    path: '/api/v1/bookings/' + b.id + '/cancellation-quote',
    method: 'POST',
    headers: {
      'Authorization': 'Bearer ' + token,
      'Content-Type': 'application/json'
    }
  }, res => {
    let data = '';
    res.on('data', chunk => data += chunk);
    res.on('end', async () => {
      console.log('Quote HTTP Status:', res.statusCode);
      console.log('Quote response:', data);

      // Call POST /api/v1/bookings/:id/cancel
      const reqCancel = http.request({
        hostname: '127.0.0.1',
        port: 3000,
        path: '/api/v1/bookings/' + b.id + '/cancel',
        method: 'POST',
        headers: {
          'Authorization': 'Bearer ' + token,
          'Content-Type': 'application/json'
        }
      }, res2 => {
        let data2 = '';
        res2.on('data', chunk => data2 += chunk);
        res2.on('end', async () => {
          console.log('Cancel HTTP Status:', res2.statusCode);
          console.log('Cancel response:', data2);

          // Clean up
          await prisma.refundTransaction.deleteMany({ where: { cancellationRequest: { bookingId: b.id } } });
          await prisma.cancellationRequest.deleteMany({ where: { bookingId: b.id } });
          await prisma.booking.delete({ where: { id: b.id } });
          await prisma.$disconnect();
        });
      });
      reqCancel.write(JSON.stringify({ reason: 'HTTP Test Cancel' }));
      reqCancel.end();
    });
  });
  reqQuote.write(JSON.stringify({}));
  reqQuote.end();
}
testHttp().catch(console.error);
