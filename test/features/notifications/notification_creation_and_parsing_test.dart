import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/notifications/data/datasources/notification_local_data_source.dart';
import 'package:sports_platform/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_enums.dart';
import 'package:sports_platform/features/notifications/domain/repositories/notification_repository.dart';

void main() {
  group('Notification Repository Event Ingestion & Idempotency Tests', () {
    late NotificationRepositoryImpl notificationRepo;

    setUp(() {
      final dataSource = NotificationLocalDataSource();
      notificationRepo = NotificationRepositoryImpl(dataSource);
    });

    test('getNotifications returns seeded notifications for user', () async {
      final list =
          await notificationRepo.getNotifications(userId: 'current_user');
      expect(list.isNotEmpty, isTrue);
      expect(list.any((n) => n.type == NotificationType.match), isTrue);
      expect(list.any((n) => n.type == NotificationType.coach), isTrue);
      expect(list.any((n) => n.type == NotificationType.marketplace), isTrue);
    });

    test(
        'publishNotificationEvent ingests event and prevents duplicates with eventId idempotency',
        () async {
      final event = NotificationEvent(
        eventId: 'MATCH_STARTED:match_100',
        eventType: 'MATCH_STARTED',
        userId: 'current_user',
        entityType: 'match',
        entityId: 'match_100',
        title: 'Match Live!',
        body: 'Demo match has started.',
        deepLink: 'sports://match/match_100',
        createdAt: DateTime.now(),
      );

      final notif1 = await notificationRepo.publishNotificationEvent(event);
      expect(notif1, isNotNull);
      expect(notif1!.type, equals(NotificationType.match));
      expect(notif1.title, equals('Match Live!'));

      // Duplicate attempt should return null
      final notif2 = await notificationRepo.publishNotificationEvent(event);
      expect(notif2, isNull);
    });
  });
}
