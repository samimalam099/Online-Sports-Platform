import 'package:sports_platform/features/notifications/domain/entities/app_notification.dart';
import 'package:sports_platform/features/notifications/domain/entities/device_token.dart';
import 'package:sports_platform/features/notifications/domain/entities/failed_notification.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_enums.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_follows.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_preference.dart';

abstract class NotificationRepository {
  Future<List<AppNotification>> getNotifications({
    String? userId,
    NotificationCategory? category,
  });

  Future<int> getUnreadCount({String? userId});

  Future<void> markRead(String notificationId);
  Future<void> markAllRead({String? userId});

  Future<DeviceToken> registerDevice(DeviceToken token);
  Future<void> unregisterDevice(String tokenId);
  Future<List<DeviceToken>> getActiveDeviceTokens(String userId);
  Future<void> purgeStaleTokens(String userId);

  Future<NotificationPreference> getPreferences(String userId);
  Future<NotificationPreference> updatePreferences(
      NotificationPreference preference);

  Future<MatchFollow> followMatch(MatchFollow follow);
  Future<void> unfollowMatch({required String userId, required String matchId});
  Future<bool> isMatchFollowed(
      {required String userId, required String matchId});

  Future<TournamentFollow> followTournament(TournamentFollow follow);
  Future<void> unfollowTournament(
      {required String userId, required String tournamentId});
  Future<bool> isTournamentFollowed(
      {required String userId, required String tournamentId});

  Future<AcademyFollow> followAcademy(AcademyFollow follow);
  Future<void> unfollowAcademy(
      {required String userId, required String academyId});
  Future<bool> isAcademyFollowed(
      {required String userId, required String academyId});

  Future<List<FailedNotification>> getFailedNotifications();
  Future<bool> retryFailedNotification(String failedId);
}
