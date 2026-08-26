import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/coaches/data/datasources/coach_local_data_source.dart';
import 'package:sports_platform/features/coaches/data/repositories/coach_booking_repository_impl.dart';
import 'package:sports_platform/features/coaches/domain/entities/coach_enums.dart';

void main() {
  group('Coach Slot Reservation & Booking Tests', () {
    late CoachLocalDataSource dataSource;
    late CoachBookingRepositoryImpl repository;

    setUp(() {
      dataSource = CoachLocalDataSource();
      repository = CoachBookingRepositoryImpl(dataSource);
    });

    test('getCoachAvailability returns time slots', () async {
      final slots = await repository.getCoachAvailability(
        coachId: 'coach_1',
        date: '2026-08-26',
        coachingType: CoachingType.oneToOne,
      );

      expect(slots, isNotEmpty);
      expect(slots.first.startTime, isNotNull);
    });

    test('reserveCoachSlot creates active 10-minute hold reservation',
        () async {
      final reservation = await repository.reserveCoachSlot(
        coachId: 'coach_1',
        userId: 'user_123',
        date: '2026-08-26',
        startTime: '06:00 AM',
        endTime: '07:00 AM',
      );

      expect(reservation.id, startsWith('c_res_'));
      expect(reservation.coachId, equals('coach_1'));
      expect(reservation.isExpired, isFalse);
    });

    test('createCoachBooking creates confirmed CoachBooking with COACH- prefix',
        () async {
      final reservation = await repository.reserveCoachSlot(
        coachId: 'coach_1',
        userId: 'user_123',
        date: '2026-08-26',
        startTime: '06:00 AM',
        endTime: '07:00 AM',
      );

      final booking = await repository.createCoachBooking(
        reservationId: reservation.id,
        userId: 'user_123',
        coachId: 'coach_1',
        coachName: 'Rahul Sharma',
        pricingPlanId: 'plan_1_1',
        coachingType: CoachingType.oneToOne,
        sportId: 'cricket',
        sportName: 'CRICKET',
        date: '2026-08-26',
        startTime: '06:00 AM',
        endTime: '07:00 AM',
        paymentId: 'PAY-ORD-8812',
        amountInPaise: 80000,
        platformFeeInPaise: 1600,
        taxInPaise: 14688,
        totalAmountInPaise: 96288,
      );

      expect(booking.bookingNumber, startsWith('COACH-'));
      expect(booking.status, equals(CoachBookingStatus.confirmed));

      final myBookings =
          await repository.getMyCoachBookings(userId: 'user_123');
      expect(myBookings.any((b) => b.id == booking.id), isTrue);
    });
  });
}
