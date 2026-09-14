import 'package:sports_platform/features/notifications/data/datasources/notification_local_data_source.dart';
import 'package:sports_platform/features/notifications/data/datasources/notification_remote_data_source.dart';
import 'package:sports_platform/features/notifications/domain/entities/app_notification.dart';
import 'package:sports_platform/features/notifications/domain/entities/device_token.dart';
import 'package:sports_platform/features/notifications/domain/entities/failed_notification.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_enums.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_follows.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_preference.dart';
import 'package:sports_platform/features/notifications/domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDataSource? _remoteDataSource;
  final NotificationLocalDataSource? _localDataSource;

  NotificationRepositoryImpl([dynamic dataSource])
      : _remoteDataSource =
            dataSource is NotificationRemoteDataSource ? dataSource : null,
        _localDataSource = dataSource is NotificationLocalDataSource
            ? dataSource
            : (dataSource == null ? NotificationLocalDataSource() : null);

  NotificationRepositoryImpl.remote(
      NotificationRemoteDataSource remoteDataSource)
      : _remoteDataSource = remoteDataSource,
        _localDataSource = null;

  @override
  Future<List<AppNotification>> getNotifications({
    String? userId,
    NotificationCategory? category,
  }) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.getNotifications(
        userId: userId,
        category: category,
      );
    }
    return _localDataSource!.getNotifications(
      userId: userId,
      category: category,
    );
  }

  @override
  Future<int> getUnreadCount({String? userId}) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.getUnreadCount(userId: userId);
    }
    return _localDataSource!.getUnreadCount(userId: userId);
  }

  @override
  Future<void> markRead(String notificationId) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.markRead(notificationId);
    }
    _localDataSource!.markRead(notificationId);
  }

  @override
  Future<void> markAllRead({String? userId}) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.markAllRead(userId: userId);
    }
    _localDataSource!.markAllRead(userId: userId);
  }

  @override
  Future<DeviceToken> registerDevice(DeviceToken token) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.registerDevice(token);
    }
    return _localDataSource!.registerDevice(token);
  }

  @override
  Future<void> unregisterDevice(String tokenId) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.unregisterDevice(tokenId);
    }
    _localDataSource!.unregisterDevice(tokenId);
  }

  @override
  Future<List<DeviceToken>> getActiveDeviceTokens(String userId) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.getActiveDeviceTokens(userId);
    }
    return _localDataSource!.getActiveDeviceTokens(userId);
  }

  @override
  Future<void> purgeStaleTokens(String userId) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.purgeStaleTokens(userId);
    }
    _localDataSource!.purgeStaleTokens(userId);
  }

  @override
  Future<NotificationPreference> getPreferences(String userId) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.getPreferences(userId);
    }
    return _localDataSource!.getPreferences(userId);
  }

  @override
  Future<NotificationPreference> updatePreferences(
      NotificationPreference preference) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.updatePreferences(preference);
    }
    return _localDataSource!.updatePreferences(preference);
  }

  @override
  Future<MatchFollow> followMatch(MatchFollow follow) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.followMatch(follow);
    }
    return _localDataSource!.followMatch(follow);
  }

  @override
  Future<void> unfollowMatch({
    required String userId,
    required String matchId,
  }) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.unfollowMatch(userId: userId, matchId: matchId);
    }
    _localDataSource!.unfollowMatch(userId, matchId);
  }

  @override
  Future<bool> isMatchFollowed({
    required String userId,
    required String matchId,
  }) async {
    if (_remoteDataSource != null) {
      final prefs = await _remoteDataSource!.getPreferences(userId);
      return false;
    }
    return _localDataSource!.isMatchFollowed(userId, matchId);
  }

  @override
  Future<TournamentFollow> followTournament(TournamentFollow follow) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.followTournament(follow);
    }
    return _localDataSource!.followTournament(follow);
  }

  @override
  Future<void> unfollowTournament({
    required String userId,
    required String tournamentId,
  }) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!
          .unfollowTournament(userId: userId, tournamentId: tournamentId);
    }
    _localDataSource!.unfollowTournament(userId, tournamentId);
  }

  @override
  Future<bool> isTournamentFollowed({
    required String userId,
    required String tournamentId,
  }) async {
    if (_remoteDataSource != null) {
      return false;
    }
    return _localDataSource!.isTournamentFollowed(userId, tournamentId);
  }

  @override
  Future<AcademyFollow> followAcademy(AcademyFollow follow) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.followAcademy(follow);
    }
    return _localDataSource!.followAcademy(follow);
  }

  @override
  Future<void> unfollowAcademy({
    required String userId,
    required String academyId,
  }) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!
          .unfollowAcademy(userId: userId, academyId: academyId);
    }
    _localDataSource!.unfollowAcademy(userId, academyId);
  }

  @override
  Future<bool> isAcademyFollowed({
    required String userId,
    required String academyId,
  }) async {
    if (_remoteDataSource != null) {
      return false;
    }
    return _localDataSource!.isAcademyFollowed(userId, academyId);
  }

  @override
  Future<List<FailedNotification>> getFailedNotifications() async {
    if (_remoteDataSource != null) {
      return _remoteDataSource!.getFailedNotifications();
    }
    return _localDataSource!.getFailedNotifications();
  }

  @override
  Future<bool> retryFailedNotification(String failedId) async {
    if (_remoteDataSource != null) {
      await _remoteDataSource!.retryFailedNotification(failedId);
      return true;
    }
    return _localDataSource!.retryFailedNotification(failedId);
  }
}
