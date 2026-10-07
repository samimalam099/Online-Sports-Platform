import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/grounds/data/datasources/ground_local_data_source.dart';
import 'package:sports_platform/features/grounds/data/repositories/ground_booking_repository_impl.dart';
import 'package:sports_platform/features/grounds/domain/entities/ground_enums.dart';

void main() {
  late GroundLocalDataSource dataSource;
  late GroundBookingRepositoryImpl bookingRepository;

  setUp(() {
    dataSource = GroundLocalDataSource();
    bookingRepository = GroundBookingRepositoryImpl(dataSource);
  });

  group('Slot Reservation & Ground Booking Tests', () {
    test(
        'reserveSlot creates an active reservation with 10-minute expiration window',
        () async {
      final reservation = await bookingRepository.reserveSlot(
        userId: 'user_101',
        venueId: 'venue_1',
        resourceId: 'res_1_1',
        date: '2026-08-26',
        startTime: '06:00 PM',
        endTime: '07:00 PM',
      );

      expect(reservation.id, isNotEmpty);
      expect(reservation.status, ReservationStatus.reserved);
      expect(reservation.isExpired, isFalse);
      expect(reservation.expiresAt.isAfter(DateTime.now()), isTrue);
    });

    test(
        'createBooking creates a confirmed GroundBooking with unique GRD- booking number',
        () async {
      final reservation = await bookingRepository.reserveSlot(
        userId: 'user_101',
        venueId: 'venue_1',
        resourceId: 'res_1_1',
        date: '2026-08-26',
        startTime: '06:00 PM',
        endTime: '07:00 PM',
      );

      final bookings = await bookingRepository.createBooking(
        reservationId: reservation.id,
        userId: 'user_101',
        venueId: 'venue_1',
        venueName: 'Demo Sports Arena',
        resourceId: 'res_1_1',
        resourceName: 'Badminton Court 1',
        sportId: 'badminton',
        sportName: 'Badminton',
        date: '2026-08-26',
        startTime: '06:00 PM',
        endTime: '07:00 PM',
        paymentId: 'PAY-123456',
        amountInPaise: 40000,
        platformFeeInPaise: 800,
        taxInPaise: 7344,
        totalAmountInPaise: 48144,
      );

      final booking = bookings.first;
      expect(booking.id, isNotEmpty);
      expect(booking.bookingNumber, startsWith('GRD-'));
      expect(booking.status, GroundBookingStatus.confirmed);
      expect(booking.totalAmountInPaise, 48144);
      expect(booking.qrCodeData, contains('GRD-'));
    });

    test('getMyBookings returns user bookings list', () async {
      await bookingRepository.createBooking(
        reservationId: 'res_1',
        userId: 'current_user',
        venueId: 'venue_1',
        venueName: 'Demo Arena',
        resourceId: 'res_1',
        resourceName: 'Court 1',
        sportId: 'cricket',
        sportName: 'Cricket',
        date: '2026-08-26',
        startTime: '06:00 PM',
        endTime: '07:00 PM',
        paymentId: 'pay_1',
        amountInPaise: 10000,
        platformFeeInPaise: 200,
        taxInPaise: 1800,
        totalAmountInPaise: 12000,
      );
      final bookings = await bookingRepository.getMyBookings('current_user');
      expect(bookings, isNotEmpty);
    });

    test('cancelBooking updates status to cancelled', () async {
      final created = await bookingRepository.createBooking(
        reservationId: 'res_2',
        userId: 'current_user',
        venueId: 'venue_1',
        venueName: 'Demo Arena',
        resourceId: 'res_1',
        resourceName: 'Court 1',
        sportId: 'cricket',
        sportName: 'Cricket',
        date: '2026-08-26',
        startTime: '06:00 PM',
        endTime: '07:00 PM',
        paymentId: 'pay_2',
        amountInPaise: 10000,
        platformFeeInPaise: 200,
        taxInPaise: 1800,
        totalAmountInPaise: 12000,
      );
      final firstBooking = created.first;

      final cancelled = await bookingRepository.cancelBooking(
        bookingId: firstBooking.id,
        reason: 'Change of plans',
      );

      expect(cancelled.status, GroundBookingStatus.cancelled);
    });
  });
}
