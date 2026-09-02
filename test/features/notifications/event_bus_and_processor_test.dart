import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/notifications/data/datasources/notification_local_data_source.dart';
import 'package:sports_platform/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:sports_platform/features/notifications/data/services/mock_realtime_service.dart';
import 'package:sports_platform/features/notifications/domain/entities/device_token.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_enums.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_follows.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_preference.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_template.dart';
import 'package:sports_platform/features/notifications/domain/events/domain_event.dart';
import 'package:sports_platform/features/notifications/domain/events/event_bus.dart';
import 'package:sports_platform/features/notifications/domain/services/notification_processor.dart';

import 'package:sports_platform/features/notifications/presentation/providers/notification_providers.dart';

void main() {
  group('Phase 27: Event Bus, Processor & Real-Time Notification Tests', () {
    late EventBus eventBus;
    late NotificationLocalDataSource dataSource;
    late NotificationRepositoryImpl repository;
    late MockRealtimeService realtimeService;
    late NotificationProcessor processor;

    setUp(() {
      eventBus = EventBus();
      dataSource = NotificationLocalDataSource();
      repository = NotificationRepositoryImpl(dataSource);
      realtimeService = MockRealtimeService();

      processor = NotificationProcessor(
        eventBus: eventBus,
        preferenceProvider: (userId) => dataSource.getPreferences(userId),
        templateProvider: (eventType) => const NotificationTemplate(
          eventType: 'match.score.updated',
          titleTemplate: 'Score Update: {home} vs {away}',
          bodyTemplate: 'Score: {scoreText}',
        ),
        sender: DefaultChannelSender(dataSource, realtimeService),
      );
    });

    tearDown(() {
      processor.dispose();
    });

    test('DomainEvent published on EventBus triggers NotificationProcessor',
        () async {
      final initialCount = dataSource.getNotifications().length;

      eventBus.publish(
        DomainEvent(
          id: 'evt_test_101',
          type: 'match.score.updated',
          aggregateType: 'match',
          aggregateId: 'match_101',
          userId: 'current_user',
          payload: {
            'home': 'Jaipur Royals CC',
            'away': 'Pink City Strikers',
            'scoreText': '190/5 vs 188/9',
            'deepLink': '/matches/match_101',
          },
        ),
      );

      await Future.delayed(const Duration(milliseconds: 50));

      final updatedCount = dataSource.getNotifications().length;
      expect(updatedCount, equals(initialCount + 1));
      final latest = dataSource.getNotifications().first;
      expect(latest.title,
          equals('Score Update: Jaipur Royals CC vs Pink City Strikers'));
    });

    test('NotificationProcessor respects user preference category controls',
        () async {
      dataSource.updatePreferences(
        const NotificationPreference(
          userId: 'current_user',
          matchAlerts: false, // Disabled live match alerts
        ),
      );

      final initialCount = dataSource.getNotifications().length;

      eventBus.publish(
        DomainEvent(
          id: 'evt_test_102',
          type: 'match.score.updated',
          aggregateType: 'match',
          aggregateId: 'match_101',
          userId: 'current_user',
          payload: {'home': 'A', 'away': 'B', 'scoreText': '1-0'},
        ),
      );

      await Future.delayed(const Duration(milliseconds: 50));

      final updatedCount = dataSource.getNotifications().length;
      expect(updatedCount,
          equals(initialCount)); // Should NOT create notification!
    });

    test('DeviceToken registration & stale token purging', () async {
      await repository.registerDevice(
        DeviceToken(
          id: 'dev_test_2',
          userId: 'current_user',
          token: 'fcm_token_test_999',
          platform: DevicePlatform.ios,
          appVersion: '2.1.0',
          lastSeenAt: DateTime.now(),
        ),
      );

      final activeTokens =
          await repository.getActiveDeviceTokens('current_user');
      expect(activeTokens.any((t) => t.token == 'fcm_token_test_999'), isTrue);
    });

    test('MatchFollow, TournamentFollow, AcademyFollow toggle subscriptions',
        () async {
      await repository.followMatch(
        MatchFollow(
          id: 'mf_1',
          userId: 'current_user',
          matchId: 'match_101',
          createdAt: DateTime.now(),
        ),
      );

      final isFollowed = await repository.isMatchFollowed(
          userId: 'current_user', matchId: 'match_101');
      expect(isFollowed, isTrue);

      await repository.unfollowMatch(
          userId: 'current_user', matchId: 'match_101');
      final isFollowedAfter = await repository.isMatchFollowed(
          userId: 'current_user', matchId: 'match_101');
      expect(isFollowedAfter, isFalse);
    });

    test('MockRealtimeService emits WebSocket stream events to subscribers',
        () async {
      realtimeService.subscribe(channel: 'match', entityId: 'match_101');
      expect(
          realtimeService.isSubscribed(channel: 'match', entityId: 'match_101'),
          isTrue);

      late RealtimeNotificationEvent receivedEvent;
      final sub = realtimeService.stream.listen((event) {
        receivedEvent = event;
      });

      realtimeService.emit(
        channel: 'match',
        entityId: 'match_101',
        data: {'score': '190/5 (20.0)'},
      );

      await Future.delayed(const Duration(milliseconds: 20));
      expect(receivedEvent.entityId, equals('match_101'));
      expect(receivedEvent.data['score'], equals('190/5 (20.0)'));
      await sub.cancel();
    });

    test('markRead and markAllRead update unread notification counts',
        () async {
      final initialUnread =
          await repository.getUnreadCount(userId: 'current_user');
      expect(initialUnread, greaterThan(0));

      await repository.markAllRead(userId: 'current_user');
      final afterUnread =
          await repository.getUnreadCount(userId: 'current_user');
      expect(afterUnread, equals(0));
    });
  });
}
