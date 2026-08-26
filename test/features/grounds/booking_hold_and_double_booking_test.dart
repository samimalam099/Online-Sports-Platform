import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/grounds/data/datasources/venue_local_data_source.dart';
import 'package:sports_platform/features/grounds/domain/entities/booking_hold.dart';

void main() {
  group('Booking Hold & Double Booking Prevention Tests', () {
    late VenueLocalDataSource dataSource;

    setUp(() {
      dataSource = VenueLocalDataSource();
    });

    test('createBookingHold locks slot and transitions state to held',
        () async {
      final hold = await dataSource.createBookingHold(
        venueId: 'venue_101',
        slotId: 'slot_101',
        userId: 'usr_101',
      );

      expect(hold.status, equals(HoldStatus.active));
      expect(hold.isActive, isTrue);
    });

    test(
        'createBookingHold throws exception on double-booking concurrent attempt',
        () async {
      // User A locks slot
      await dataSource.createBookingHold(
        venueId: 'venue_101',
        slotId: 'slot_102',
        userId: 'usr_101',
      );

      // User B attempts to lock same slot
      expect(
        () async => await dataSource.createBookingHold(
          venueId: 'venue_101',
          slotId: 'slot_102',
          userId: 'usr_202',
        ),
        throwsException,
      );
    });
  });
}
