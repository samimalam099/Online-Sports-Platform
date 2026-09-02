import 'package:sports_platform/features/notifications/data/datasources/notification_local_data_source.dart';
import 'package:sports_platform/features/notifications/domain/entities/app_notification.dart';
import 'package:sports_platform/features/notifications/domain/entities/device_token.dart';
import 'package:sports_platform/features/notifications/domain/entities/failed_notification.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_enums.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_follows.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_preference.dart';
import 'package:sports_platform/features/notifications/domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationLocalDataSource _dataSource;

  NotificationRepositoryImpl(this._dataSource);

  @override
  Future<List<AppNotification>> getNotifications({
    String? userId,
    NotificationCategory? category,
  }) async {
    return _dataSource.getNotifications(userId: userId, category: category);
  }

  @override
  Future<int> getUnreadCount({String? userId}) async {
    return _dataSource.getUnreadCount(userId: userId);
  }

  @override
  Future<void> markRead(String notificationId) async {
    _dataSource.markRead(notificationId);
  }

  @override
  Future<void> markAllRead({String? userId}) async {
    _dataSource.markAllRead(userId: userId);
  }

  @override
  Future<DeviceToken> registerDevice(DeviceToken token) async {
    return _dataSource.registerDevice(token);
  }

  @override
  Future<void> unregisterDevice(String tokenId) async {
    _dataSource.unregisterDevice(tokenId);
  }

  @override
  Future<List<DeviceToken>> getActiveDeviceTokens(String userId) async {
    return _dataSource.getActiveDeviceTokens(userId);
  }

  @override
  Future<void> purgeStaleTokens(String userId) async {
    _dataSource.purgeStaleTokens(userId);
  }

  @override
  Future<NotificationPreference> getPreferences(String userId) async {
    return _dataSource.getPreferences(userId);
  }

  @override
  Future<NotificationPreference> updatePreferences(
      NotificationPreference preference) async {
    return _dataSource.updatePreferences(preference);
  }

  @override
  Future<MatchFollow> followMatch(MatchFollow follow) async {
    return _dataSource.followMatch(follow);
  }

  @override
  Future<void> unfollowMatch({
    required String userId,
    required String matchId,
  }) async {
    _dataSource.unfollowMatch(userId, matchId);
  }

  @override
  Future<bool> isMatchFollowed({
    required String userId,
    required String matchId,
  }) async {
    return _dataSource.isMatchFollowed(userId, matchId);
  }

  @override
  Future<TournamentFollow> followTournament(TournamentFollow follow) async {
    return _dataSource.followTournament(follow);
  }

  @override
  Future<void> unfollowTournament({
    required String userId,
    required String tournamentId,
  }) async {
    _dataSource.unfollowTournament(userId, tournamentId);
  }

  @override
  Future<bool> isTournamentFollowed({
    required String userId,
    required String tournamentId,
  }) async {
    return _dataSource.isTournamentFollowed(userId, tournamentId);
  }

  @override
  Future<AcademyFollow> followAcademy(AcademyFollow follow) async {
    return _dataSource.followAcademy(follow);
  }

  @override
  Future<void> unfollowAcademy({
    required String userId,
    required String academyId,
  }) async {
    _dataSource.unfollowAcademy(userId, academyId);
  }

  @override
  Future<bool> isAcademyFollowed({
    required String userId,
    required String academyId,
  }) async {
    return _dataSource.isAcademyFollowed(userId, academyId);
  }

  @override
  Future<List<FailedNotification>> getFailedNotifications() async {
    return _dataSource.getFailedNotifications();
  }

  @override
  Future<bool> retryFailedNotification(String failedId) async {
    return _dataSource.retryFailedNotification(failedId);
  }
}
