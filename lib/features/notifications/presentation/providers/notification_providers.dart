import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sports_platform/features/notifications/data/datasources/notification_local_data_source.dart';
import 'package:sports_platform/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:sports_platform/features/notifications/data/services/deep_link_service_impl.dart';
import 'package:sports_platform/features/notifications/data/services/push_notification_service_impl.dart';
import 'package:sports_platform/features/notifications/data/services/mock_realtime_service.dart';
import 'package:sports_platform/features/notifications/domain/entities/app_notification.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_enums.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_preference.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_template.dart';
import 'package:sports_platform/features/notifications/domain/events/event_bus.dart';
import 'package:sports_platform/features/notifications/domain/repositories/notification_repository.dart';
import 'package:sports_platform/features/notifications/domain/services/deep_link_service.dart';
import 'package:sports_platform/features/notifications/domain/services/notification_processor.dart';
import 'package:sports_platform/features/notifications/domain/services/push_notification_service.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../data/datasources/notification_remote_data_source.dart';

final notificationLocalDataSourceProvider =
    Provider<NotificationLocalDataSource>((ref) {
  return NotificationLocalDataSource();
});

final notificationRemoteDataSourceProvider =
    Provider<NotificationRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return NotificationRemoteDataSourceImpl(apiClient);
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final remote = ref.watch(notificationRemoteDataSourceProvider);
  return NotificationRepositoryImpl.remote(remote);
});

final pushNotificationServiceProvider =
    Provider<PushNotificationService>((ref) {
  final remote = ref.watch(notificationRemoteDataSourceProvider);
  return PushNotificationServiceImpl(
    remote,
    () => ref.read(currentUserProvider)?.id,
  );
});

final deepLinkServiceProvider = Provider<DeepLinkService>((ref) {
  return DeepLinkServiceImpl();
});

final eventBusProvider = Provider<EventBus>((ref) {
  return EventBus();
});

final mockRealtimeServiceProvider = Provider<MockRealtimeService>((ref) {
  return MockRealtimeService();
});

class DefaultChannelSender implements NotificationChannelSender {
  final NotificationLocalDataSource _dataSource;
  final MockRealtimeService _realtimeService;

  DefaultChannelSender(this._dataSource, this._realtimeService);

  @override
  Future<void> send({
    required AppNotification notification,
    required NotificationChannel channel,
  }) async {
    if (channel == NotificationChannel.inApp) {
      _dataSource.addNotification(notification);
    } else if (channel == NotificationChannel.realtime) {
      _realtimeService.emitNotification(notification);
    }
  }
}

final notificationProcessorProvider = Provider<NotificationProcessor>((ref) {
  final eventBus = ref.watch(eventBusProvider);
  final dataSource = ref.watch(notificationLocalDataSourceProvider);
  final realtime = ref.watch(mockRealtimeServiceProvider);

  return NotificationProcessor(
    eventBus: eventBus,
    preferenceProvider: (userId) => dataSource.getPreferences(userId),
    templateProvider: (eventType) => NotificationTemplate(
      eventType: eventType,
      titleTemplate: 'Notification: {$eventType}',
      bodyTemplate: 'Event details: {message}',
    ),
    sender: DefaultChannelSender(dataSource, realtime),
  );
});

final selectedNotificationCategoryProvider =
    StateProvider<NotificationCategory?>((ref) => null);

final notificationsListProvider =
    FutureProvider<List<AppNotification>>((ref) async {
  final userId = ref.watch(currentUserProvider)?.id;
  if (userId == null || userId.isEmpty) return [];
  final repository = ref.watch(notificationRepositoryProvider);
  final category = ref.watch(selectedNotificationCategoryProvider);
  return repository.getNotifications(userId: userId, category: category);
});

final unreadNotificationCountProvider = FutureProvider<int>((ref) async {
  final userId = ref.watch(currentUserProvider)?.id;
  if (userId == null || userId.isEmpty) return 0;
  final repository = ref.watch(notificationRepositoryProvider);
  return repository.getUnreadCount(userId: userId);
});

final notificationPreferenceStateProvider =
    FutureProvider<NotificationPreference>((ref) async {
  final userId = ref.watch(currentUserProvider)?.id;
  if (userId == null || userId.isEmpty) {
    return const NotificationPreference(userId: '');
  }
  final repository = ref.watch(notificationRepositoryProvider);
  return repository.getPreferences(userId);
});
