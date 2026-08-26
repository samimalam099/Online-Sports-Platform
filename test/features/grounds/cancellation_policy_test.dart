import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/grounds/domain/entities/venue_cancellation_policy.dart';

void main() {
  group('VenueCancellationPolicy Tests', () {
    test(
        'canCancel returns true when slot is further in future than minimumCancellationHours',
        () {
      final futureDate = DateTime.now().add(const Duration(days: 2));
      final dateStr =
          '${futureDate.year.toString().padLeft(4, '0')}-${futureDate.month.toString().padLeft(2, '0')}-${futureDate.day.toString().padLeft(2, '0')}';

      const policy = VenueCancellationPolicy(
        id: 'pol_1',
        venueId: 'venue_1',
        minimumCancellationHours: 12,
        refundPercentage: 80.0,
        allowCancellation: true,
        allowReschedule: true,
        description: 'Cancel 12 hours in advance',
      );

      final canCancel =
          policy.canCancel(dateStr: dateStr, startTimeStr: '18:00');
      expect(canCancel, isTrue);
    });

    test(
        'canCancel returns false when slot is closer than minimumCancellationHours',
        () {
      final nearFuture = DateTime.now().add(const Duration(hours: 2));
      final dateStr =
          '${nearFuture.year.toString().padLeft(4, '0')}-${nearFuture.month.toString().padLeft(2, '0')}-${nearFuture.day.toString().padLeft(2, '0')}';
      final timeStr =
          '${nearFuture.hour.toString().padLeft(2, '0')}:${nearFuture.minute.toString().padLeft(2, '0')}';

      const policy = VenueCancellationPolicy(
        id: 'pol_1',
        venueId: 'venue_1',
        minimumCancellationHours: 12,
        refundPercentage: 80.0,
        allowCancellation: true,
        allowReschedule: true,
        description: 'Cancel 12 hours in advance',
      );

      final canCancel =
          policy.canCancel(dateStr: dateStr, startTimeStr: timeStr);
      expect(canCancel, isFalse);
    });

    test('canCancel returns false when allowCancellation is false', () {
      final futureDate = DateTime.now().add(const Duration(days: 5));
      final dateStr =
          '${futureDate.year.toString().padLeft(4, '0')}-${futureDate.month.toString().padLeft(2, '0')}-${futureDate.day.toString().padLeft(2, '0')}';

      const policy = VenueCancellationPolicy(
        id: 'pol_strict',
        venueId: 'venue_strict',
        minimumCancellationHours: 12,
        refundPercentage: 0.0,
        allowCancellation: false,
        allowReschedule: false,
        description: 'No cancellations allowed',
      );

      final canCancel =
          policy.canCancel(dateStr: dateStr, startTimeStr: '18:00');
      expect(canCancel, isFalse);
    });
  });
}
