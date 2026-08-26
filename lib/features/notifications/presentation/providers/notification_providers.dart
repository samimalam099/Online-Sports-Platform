import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/notification_local_data_source.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../data/services/deep_link_service_impl.dart';
import '../../data/services/mock_push_notification_service.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/notification_enums.dart';
import '../../domain/entities/notification_preference.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../domain/services/deep_link_service.dart';
import '../../domain/services/push_notification_service.dart';

// Infrastructure Providers
final notificationLocalDataSourceProvider =
    Provider<NotificationLocalDataSource>((ref) {
  return NotificationLocalDataSource();
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final ds = ref.watch(notificationLocalDataSourceProvider);
  return NotificationRepositoryImpl(ds);
});

final pushNotificationServiceProvider =
    Provider<PushNotificationService>((ref) {
  return MockPushNotificationService();
});

final deepLinkServiceProvider = Provider<DeepLinkService>((ref) {
  return DeepLinkServiceImpl();
});

// Unread Count Provider
final unreadNotificationCountProvider = StreamProvider<int>((ref) async* {
  final repo = ref.watch(notificationRepositoryProvider);
  while (true) {
    final count = await repo.getUnreadCount('current_user');
    yield count;
    await Future.delayed(const Duration(seconds: 2));
  }
});

// Filtered Notification List Notifier
class NotificationListNotifier
    extends StateNotifier<AsyncValue<List<AppNotification>>> {
  final NotificationRepository _repository;
  final String _userId = 'current_user';
  NotificationType? _currentType;

  NotificationListNotifier(this._repository)
      : super(const AsyncValue.loading()) {
    loadNotifications();
  }

  Future<void> loadNotifications({NotificationType? type}) async {
    try {
      _currentType = type;
      state = const AsyncValue.loading();
      final items = await _repository.getNotifications(
        userId: _userId,
        type: _currentType,
      );
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markRead(String notificationId) async {
    await _repository.markRead(userId: _userId, notificationId: notificationId);
    await loadNotifications(type: _currentType);
  }

  Future<void> markAllRead() async {
    await _repository.markAllRead(_userId);
    await loadNotifications(type: _currentType);
  }

  Future<void> archiveNotification(String notificationId) async {
    await _repository.archiveNotification(
      userId: _userId,
      notificationId: notificationId,
    );
    await loadNotifications(type: _currentType);
  }

  Future<void> publishEvent(NotificationEvent event) async {
    await _repository.publishNotificationEvent(event);
    await loadNotifications(type: _currentType);
  }
}

final notificationListProvider = StateNotifierProvider<NotificationListNotifier,
    AsyncValue<List<AppNotification>>>((ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  return NotificationListNotifier(repo);
});

// Notification Preferences Notifier
class NotificationPreferencesNotifier
    extends StateNotifier<AsyncValue<NotificationPreference>> {
  final NotificationRepository _repository;
  final String _userId = 'current_user';

  NotificationPreferencesNotifier(this._repository)
      : super(const AsyncValue.loading()) {
    loadPreferences();
  }

  Future<void> loadPreferences() async {
    try {
      state = const AsyncValue.loading();
      final prefs = await _repository.getPreferences(_userId);
      state = AsyncValue.data(prefs);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updatePreferences(NotificationPreference preference) async {
    try {
      final updated = await _repository.updatePreferences(preference);
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final notificationPreferencesProvider = StateNotifierProvider<
    NotificationPreferencesNotifier, AsyncValue<NotificationPreference>>((ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  return NotificationPreferencesNotifier(repo);
});
