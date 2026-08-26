import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/notifications/data/datasources/notification_local_data_source.dart';
import 'package:sports_platform/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_preference.dart';

void main() {
  group('Notification Preferences & Quiet Hours Tests', () {
    late NotificationRepositoryImpl repository;

    setUp(() {
      final dataSource = NotificationLocalDataSource();
      repository = NotificationRepositoryImpl(dataSource);
    });

    test('getPreferences returns default preferences with marketing disabled',
        () async {
      final prefs = await repository.getPreferences('current_user');
      expect(prefs.matchesEnabled, isTrue);
      expect(prefs.marketingEnabled, isFalse);
    });

    test('updatePreferences updates quiet hours and category toggles',
        () async {
      final initial = await repository.getPreferences('current_user');
      final updatedPrefs = initial.copyWith(
        matchesEnabled: false,
        marketingEnabled: true,
        quietHours: const QuietHours(
            enabled: true, startTime: '23:00', endTime: '06:00'),
      );

      final saved = await repository.updatePreferences(updatedPrefs);
      expect(saved.matchesEnabled, isFalse);
      expect(saved.marketingEnabled, isTrue);
      expect(saved.quietHours.enabled, isTrue);
      expect(saved.quietHours.startTime, equals('23:00'));
    });
  });
}
