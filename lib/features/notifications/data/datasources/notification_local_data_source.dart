import '../../domain/entities/app_notification.dart';
import '../../domain/entities/device_registration.dart';
import '../../domain/entities/notification_enums.dart';
import '../../domain/entities/notification_preference.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationLocalDataSource {
  final List<AppNotification> _notifications = [];
  final List<DeviceRegistration> _devices = [];
  final Map<String, NotificationPreference> _preferences = {};
  final Set<String> _processedEventIds = {};

  NotificationLocalDataSource() {
    _seedData();
  }

  void _seedData() {
    final now = DateTime.now();

    _notifications.addAll([
      AppNotification(
        id: 'notif_1',
        userId: 'current_user',
        type: NotificationType.match,
        title: '🏏 Match Started',
        body: 'Demo Warriors vs Demo Strikers live match has started.',
        priority: NotificationPriority.high,
        isRead: false,
        status: NotificationStatus.unread,
        createdAt: now.subtract(const Duration(minutes: 15)),
        deepLink: 'sports://match/match_1',
      ),
      AppNotification(
        id: 'notif_2',
        userId: 'current_user',
        type: NotificationType.coach,
        title: '🧑‍🏫 Coach Booking Confirmed',
        body:
            'Your Tennis coaching session with Coach Alex is confirmed for tomorrow.',
        priority: NotificationPriority.normal,
        isRead: false,
        status: NotificationStatus.unread,
        createdAt: now.subtract(const Duration(hours: 2)),
        deepLink: 'sports://coach-booking/bk_coach_1',
      ),
      AppNotification(
        id: 'notif_3',
        userId: 'current_user',
        type: NotificationType.marketplace,
        title: '🛒 Order Shipped',
        body: 'Your order ORD-9921 for Demo Cricket Bat has been shipped.',
        priority: NotificationPriority.normal,
        isRead: false,
        status: NotificationStatus.unread,
        createdAt: now.subtract(const Duration(hours: 5)),
        deepLink: 'sports://order/order_1',
      ),
      AppNotification(
        id: 'notif_4',
        userId: 'current_user',
        type: NotificationType.videoAnalysis,
        title: '🎥 AI Video Analysis Ready',
        body:
            'Your tennis serve technique analysis report is complete with high confidence.',
        priority: NotificationPriority.normal,
        isRead: true,
        status: NotificationStatus.read,
        createdAt: now.subtract(const Duration(days: 1)),
        deepLink: 'sports://video-analysis/sess_101',
      ),
      AppNotification(
        id: 'notif_5',
        userId: 'current_user',
        type: NotificationType.tournament,
        title: '🏆 Tournament Registration Open',
        body:
            'Registration is now open for Premier Badminton Super League 2026.',
        priority: NotificationPriority.normal,
        isRead: true,
        status: NotificationStatus.read,
        createdAt: now.subtract(const Duration(days: 2)),
        deepLink: 'sports://tournament/tourn_1',
      ),
    ]);

    _preferences['current_user'] = const NotificationPreference(
      userId: 'current_user',
      matchesEnabled: true,
      tournamentsEnabled: true,
      academiesEnabled: true,
      coachesEnabled: true,
      groundsEnabled: true,
      marketplaceEnabled: true,
      videoAnalysisEnabled: true,
      sportsNewsEnabled: true,
      marketingEnabled: false,
      quietHours: QuietHours(enabled: false),
    );
  }

  Future<List<AppNotification>> getNotifications({
    required String userId,
    NotificationType? type,
  }) async {
    var list = _notifications.where((n) => n.userId == userId).toList();
    if (type != null) {
      list = list.where((n) => n.type == type).toList();
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<int> getUnreadCount(String userId) async {
    return _notifications.where((n) => n.userId == userId && !n.isRead).length;
  }

  Future<void> markRead(
      {required String userId, required String notificationId}) async {
    final idx = _notifications
        .indexWhere((n) => n.id == notificationId && n.userId == userId);
    if (idx >= 0) {
      _notifications[idx] = _notifications[idx].copyWith(
        isRead: true,
        status: NotificationStatus.read,
      );
    }
  }

  Future<void> markAllRead(String userId) async {
    for (int i = 0; i < _notifications.length; i++) {
      if (_notifications[i].userId == userId) {
        _notifications[i] = _notifications[i].copyWith(
          isRead: true,
          status: NotificationStatus.read,
        );
      }
    }
  }

  Future<void> archiveNotification({
    required String userId,
    required String notificationId,
  }) async {
    final idx = _notifications
        .indexWhere((n) => n.id == notificationId && n.userId == userId);
    if (idx >= 0) {
      _notifications[idx] = _notifications[idx].copyWith(
        status: NotificationStatus.archived,
      );
    }
  }

  Future<AppNotification?> publishNotificationEvent(
      NotificationEvent event) async {
    // Idempotency check
    if (_processedEventIds.contains(event.eventId)) {
      return null;
    }
    _processedEventIds.add(event.eventId);

    NotificationType type;
    switch (event.entityType.toLowerCase()) {
      case 'match':
        type = NotificationType.match;
        break;
      case 'tournament':
        type = NotificationType.tournament;
        break;
      case 'coach':
        type = NotificationType.coach;
        break;
      case 'academy':
        type = NotificationType.academy;
        break;
      case 'venue':
      case 'ground':
        type = NotificationType.venue;
        break;
      case 'order':
      case 'marketplace':
        type = NotificationType.marketplace;
        break;
      case 'videoanalysis':
        type = NotificationType.videoAnalysis;
        break;
      default:
        type = NotificationType.system;
        break;
    }

    final notif = AppNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      userId: event.userId,
      type: type,
      title: event.title,
      body: event.body,
      createdAt: event.createdAt,
      deepLink: event.deepLink,
      metadata: event.metadata,
    );

    _notifications.insert(0, notif);
    return notif;
  }

  Future<NotificationPreference> getPreferences(String userId) async {
    return _preferences[userId] ?? NotificationPreference(userId: userId);
  }

  Future<NotificationPreference> updatePreferences(
      NotificationPreference preference) async {
    _preferences[preference.userId] = preference;
    return preference;
  }

  Future<List<DeviceRegistration>> getDevices(String userId) async {
    return _devices.where((d) => d.userId == userId && d.isActive).toList();
  }

  Future<void> registerDevice(DeviceRegistration device) async {
    _devices.removeWhere((d) => d.deviceId == device.deviceId);
    _devices.add(device);
  }

  Future<void> unregisterDevice(String deviceId) async {
    _devices.removeWhere((d) => d.deviceId == deviceId);
  }
}
