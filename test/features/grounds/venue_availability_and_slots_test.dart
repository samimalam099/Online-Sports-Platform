import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/grounds/data/datasources/venue_local_data_source.dart';
import 'package:sports_platform/features/grounds/domain/entities/venue_slot.dart';

void main() {
  group('Venue Slot Management & Facilities Tests', () {
    late VenueLocalDataSource dataSource;

    setUp(() {
      dataSource = VenueLocalDataSource();
    });

    test('getVenueSlots returns available time slots', () async {
      final slots = await dataSource.getVenueSlots('venue_101', DateTime.now());
      expect(slots.isNotEmpty, isTrue);
      expect(slots.first.status, equals(SlotStatus.available));
      expect(slots.first.price, equals(450.0));
    });

    test('getVenueFacilities returns venue amenities', () async {
      final facilities = await dataSource.getVenueFacilities('venue_101');
      expect(facilities.length, equals(3));
      expect(facilities.first.name, equals('Floodlights'));
    });
  });
}
