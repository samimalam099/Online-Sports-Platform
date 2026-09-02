import 'package:sports_platform/features/notifications/domain/entities/app_notification.dart';
import 'package:sports_platform/features/notifications/domain/entities/device_token.dart';
import 'package:sports_platform/features/notifications/domain/entities/failed_notification.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_enums.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_follows.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_preference.dart';

class NotificationLocalDataSource {
  final List<AppNotification> _notifications = [];
  final List<DeviceToken> _deviceTokens = [];
  final Map<String, NotificationPreference> _preferences = {};
  final List<MatchFollow> _matchFollows = [];
  final List<TournamentFollow> _tournamentFollows = [];
  final List<AcademyFollow> _academyFollows = [];
  final List<FailedNotification> _failedNotifications = [];

  NotificationLocalDataSource() {
    _initMockData();
  }

  void _initMockData() {
    const userId = 'current_user';
    _notifications.addAll([
      AppNotification(
        id: 'notif_101',
        userId: userId,
        eventId: 'evt_m101',
        type: NotificationType.match,
        category: NotificationCategory.match,
        title: 'Match Score Update',
        body:
            'Jaipur Royals CC 190/5 (20.0) won by 2 runs vs Pink City Strikers!',
        createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
        deepLink: '/matches/match_101',
      ),
      AppNotification(
        id: 'notif_102',
        userId: userId,
        eventId: 'evt_b101',
        type: NotificationType.booking,
        category: NotificationCategory.booking,
        title: 'Court Booking Confirmed',
        body: 'Sawai Mansingh Stadium Court A booked tomorrow 06:00 PM.',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        deepLink: '/booking/b_101',
      ),
      AppNotification(
        id: 'notif_103',
        userId: userId,
        eventId: 'evt_o101',
        type: NotificationType.marketplace,
        category: NotificationCategory.marketplace,
        title: 'Order Shipped!',
        body:
            'SG Grade-1 English Willow Bat has been shipped via Express Courier.',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        deepLink: '/orders/ord_101',
      ),
      AppNotification(
        id: 'notif_104',
        userId: userId,
        eventId: 'evt_v101',
        type: NotificationType.videoAnalysis,
        category: NotificationCategory.video,
        title: 'AI Video Analysis Ready',
        body: 'Your cover drive masterclass practice analysis has completed.',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        deepLink: '/video-analysis/v_101',
      ),
    ]);

    _deviceTokens.add(
      DeviceToken(
        id: 'token_dev_1',
        userId: userId,
        token: 'fcm_token_abc_123_xyz',
        platform: DevicePlatform.android,
        appVersion: '2.1.0',
        lastSeenAt: DateTime.now(),
        status: DeviceTokenStatus.active,
      ),
    );

    _preferences[userId] = const NotificationPreference(userId: userId);
  }

  List<AppNotification> getNotifications({
    String? userId,
    NotificationCategory? category,
  }) {
    var list = _notifications
        .where((n) => n.userId == (userId ?? 'current_user'))
        .toList();
    if (category != null) {
      list = list.where((n) => n.category == category).toList();
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);
  }

  int getUnreadCount({String? userId}) {
    return _notifications
        .where((n) => n.userId == (userId ?? 'current_user') && !n.isRead)
        .length;
  }

  void markRead(String notificationId) {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx != -1) {
      final old = _notifications[idx];
      _notifications[idx] = old.copyWith(
        isRead: true,
        status: NotificationStatus.read,
        readAt: DateTime.now(),
      );
    }
  }

  void markAllRead({String? userId}) {
    final uId = userId ?? 'current_user';
    for (int i = 0; i < _notifications.length; i++) {
      if (_notifications[i].userId == uId) {
        _notifications[i] = _notifications[i].copyWith(
          isRead: true,
          status: NotificationStatus.read,
          readAt: DateTime.now(),
        );
      }
    }
  }

  DeviceToken registerDevice(DeviceToken token) {
    _deviceTokens.removeWhere((t) => t.token == token.token);
    _deviceTokens.add(token);
    return token;
  }

  void unregisterDevice(String tokenId) {
    _deviceTokens.removeWhere((t) => t.id == tokenId);
  }

  List<DeviceToken> getActiveDeviceTokens(String userId) {
    return _deviceTokens
        .where((t) => t.userId == userId && t.isActive)
        .toList();
  }

  void purgeStaleTokens(String userId) {
    _deviceTokens.removeWhere((t) => t.userId == userId && !t.isActive);
  }

  NotificationPreference getPreferences(String userId) {
    return _preferences[userId] ?? NotificationPreference(userId: userId);
  }

  NotificationPreference updatePreferences(NotificationPreference preference) {
    _preferences[preference.userId] = preference;
    return preference;
  }

  MatchFollow followMatch(MatchFollow follow) {
    _matchFollows.removeWhere(
        (f) => f.userId == follow.userId && f.matchId == follow.matchId);
    _matchFollows.add(follow);
    return follow;
  }

  void unfollowMatch(String userId, String matchId) {
    _matchFollows
        .removeWhere((f) => f.userId == userId && f.matchId == matchId);
  }

  bool isMatchFollowed(String userId, String matchId) {
    return _matchFollows.any((f) => f.userId == userId && f.matchId == matchId);
  }

  TournamentFollow followTournament(TournamentFollow follow) {
    _tournamentFollows.removeWhere((f) =>
        f.userId == follow.userId && f.tournamentId == follow.tournamentId);
    _tournamentFollows.add(follow);
    return follow;
  }

  void unfollowTournament(String userId, String tournamentId) {
    _tournamentFollows.removeWhere(
        (f) => f.userId == userId && f.tournamentId == tournamentId);
  }

  bool isTournamentFollowed(String userId, String tournamentId) {
    return _tournamentFollows
        .any((f) => f.userId == userId && f.tournamentId == tournamentId);
  }

  AcademyFollow followAcademy(AcademyFollow follow) {
    _academyFollows.removeWhere(
        (f) => f.userId == follow.userId && f.academyId == follow.academyId);
    _academyFollows.add(follow);
    return follow;
  }

  void unfollowAcademy(String userId, String academyId) {
    _academyFollows
        .removeWhere((f) => f.userId == userId && f.academyId == academyId);
  }

  bool isAcademyFollowed(String userId, String academyId) {
    return _academyFollows
        .any((f) => f.userId == userId && f.academyId == academyId);
  }

  List<FailedNotification> getFailedNotifications() {
    return List.unmodifiable(_failedNotifications);
  }

  bool retryFailedNotification(String failedId) {
    final idx = _failedNotifications.indexWhere((f) => f.id == failedId);
    if (idx != -1) {
      final old = _failedNotifications[idx];
      _failedNotifications[idx] = FailedNotification(
        id: old.id,
        notificationId: old.notificationId,
        error: old.error,
        attemptCount: old.attemptCount + 1,
        lastAttemptAt: DateTime.now(),
        status: FailedNotificationStatus.resolved,
      );
      return true;
    }
    return false;
  }
}
