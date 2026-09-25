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

    test('updateSlotStatus toggles slot to blocked and back to available', () async {
      final slots = await dataSource.getVenueSlots('venue_101', DateTime.now());
      final slotId = slots.first.id;

      final blocked = await dataSource.updateSlotStatus(
        slotId: slotId,
        status: SlotStatus.blocked,
        notes: 'Turf maintenance',
      );
      expect(blocked.status, equals(SlotStatus.blocked));
      expect(blocked.notes, equals('Turf maintenance'));

      final released = await dataSource.updateSlotStatus(
        slotId: slotId,
        status: SlotStatus.available,
      );
      expect(released.status, equals(SlotStatus.available));
    });

    test('updateSlotStatus records offline walk-in booking details', () async {
      final slots = await dataSource.getVenueSlots('venue_101', DateTime.now());
      final slotId = slots.last.id;

      final booked = await dataSource.updateSlotStatus(
        slotId: slotId,
        status: SlotStatus.blocked,
        bookedByName: 'Vikas Singh',
        bookedByPhone: '+91 98888 77777',
        notes: 'Walk-In Cash Booking',
      );
      expect(booked.status, equals(SlotStatus.blocked));
      expect(booked.bookedByName, equals('Vikas Singh'));
      expect(booked.bookedByPhone, equals('+91 98888 77777'));
    });
  });
}
