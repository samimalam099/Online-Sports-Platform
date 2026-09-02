import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/notifications/data/datasources/notification_local_data_source.dart';
import 'package:sports_platform/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:sports_platform/features/notifications/data/services/mock_realtime_service.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_enums.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_template.dart';
import 'package:sports_platform/features/notifications/domain/events/domain_event.dart';
import 'package:sports_platform/features/notifications/domain/events/event_bus.dart';
import 'package:sports_platform/features/notifications/domain/services/notification_processor.dart';
import 'package:sports_platform/features/notifications/presentation/providers/notification_providers.dart';

void main() {
  group('Notification Repository Event Ingestion & Idempotency Tests', () {
    late NotificationLocalDataSource dataSource;
    late NotificationRepositoryImpl notificationRepo;
    late EventBus eventBus;
    late MockRealtimeService realtimeService;
    late NotificationProcessor processor;

    setUp(() {
      dataSource = NotificationLocalDataSource();
      notificationRepo = NotificationRepositoryImpl(dataSource);
      eventBus = EventBus();
      realtimeService = MockRealtimeService();

      processor = NotificationProcessor(
        eventBus: eventBus,
        preferenceProvider: (userId) => dataSource.getPreferences(userId),
        templateProvider: (eventType) => const NotificationTemplate(
          eventType: 'match.score.updated',
          titleTemplate: 'Match Live!',
          bodyTemplate: 'Score: {scoreText}',
        ),
        sender: DefaultChannelSender(dataSource, realtimeService),
      );
    });

    tearDown(() {
      processor.dispose();
    });

    test('getNotifications returns seeded notifications for user', () async {
      final list =
          await notificationRepo.getNotifications(userId: 'current_user');
      expect(list.isNotEmpty, isTrue);
      expect(list.any((n) => n.type == NotificationType.match), isTrue);
      expect(list.any((n) => n.type == NotificationType.marketplace), isTrue);
    });

    test(
        'publish domain event ingests event and prevents duplicates with eventId idempotency',
        () async {
      final initialCount = dataSource.getNotifications().length;

      final event = DomainEvent(
        id: 'MATCH_STARTED_match_100',
        type: 'match.score.updated',
        aggregateType: 'match',
        aggregateId: 'match_100',
        userId: 'current_user',
        payload: {
          'scoreText': '190/5 vs 188/9',
          'deepLink': '/matches/match_100',
        },
      );

      eventBus.publish(event);
      await Future.delayed(const Duration(milliseconds: 50));

      final count1 = dataSource.getNotifications().length;
      expect(count1, equals(initialCount + 1));

      // Duplicate attempt
      eventBus.publish(event);
      await Future.delayed(const Duration(milliseconds: 50));

      final count2 = dataSource.getNotifications().length;
      expect(count2, equals(count1)); // Deduplicated!
    });
  });
}
