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
        _localDataSource = NotificationLocalDataSource();

  @override
  Future<List<AppNotification>> getNotifications({
    String? userId,
    NotificationCategory? category,
  }) async {
    if (_remoteDataSource != null) {
      try {
        return await _remoteDataSource.getNotifications(
          userId: userId,
          category: category,
        );
      } catch (_) {}
    }
    return _localDataSource?.getNotifications(
          userId: userId,
          category: category,
        ) ??
        [];
  }

  @override
  Future<int> getUnreadCount({String? userId}) async {
    if (_remoteDataSource != null) {
      try {
        return await _remoteDataSource.getUnreadCount(userId: userId);
      } catch (_) {}
    }
    return _localDataSource?.getUnreadCount(userId: userId) ?? 0;
  }

  @override
  Future<void> markRead(String notificationId) async {
    if (_remoteDataSource != null) {
      try {
        await _remoteDataSource.markRead(notificationId);
        return;
      } catch (_) {}
    }
    _localDataSource?.markRead(notificationId);
  }

  @override
  Future<void> markAllRead({String? userId}) async {
    if (_remoteDataSource != null) {
      try {
        await _remoteDataSource.markAllRead(userId: userId);
        return;
      } catch (_) {}
    }
    _localDataSource?.markAllRead(userId: userId);
  }

  @override
  Future<DeviceToken> registerDevice(DeviceToken token) async {
    if (_remoteDataSource != null) {
      try {
        return await _remoteDataSource.registerDevice(token);
      } catch (_) {}
    }
    return _localDataSource?.registerDevice(token) ?? token;
  }

  @override
  Future<void> unregisterDevice(String tokenId) async {
    if (_remoteDataSource != null) {
      try {
        await _remoteDataSource.unregisterDevice(tokenId);
        return;
      } catch (_) {}
    }
    _localDataSource?.unregisterDevice(tokenId);
  }

  @override
  Future<List<DeviceToken>> getActiveDeviceTokens(String userId) async {
    if (_remoteDataSource != null) {
      try {
        return await _remoteDataSource.getActiveDeviceTokens(userId);
      } catch (_) {}
    }
    return _localDataSource?.getActiveDeviceTokens(userId) ?? [];
  }

  @override
  Future<void> purgeStaleTokens(String userId) async {
    if (_remoteDataSource != null) {
      try {
        await _remoteDataSource.purgeStaleTokens(userId);
        return;
      } catch (_) {}
    }
    _localDataSource?.purgeStaleTokens(userId);
  }

  @override
  Future<NotificationPreference> getPreferences(String userId) async {
    if (_remoteDataSource != null) {
      try {
        return await _remoteDataSource.getPreferences(userId);
      } catch (_) {}
    }
    return _localDataSource?.getPreferences(userId) ??
        NotificationPreference(
          userId: userId,
          matchReminders: true,
          bookingUpdates: true,
          chatAlerts: true,
          marketingEmails: false,
          pushEnabled: true,
          quietHoursEnabled: false,
        );
  }

  @override
  Future<NotificationPreference> updatePreferences(
      NotificationPreference preference) async {
    if (_remoteDataSource != null) {
      try {
        return await _remoteDataSource.updatePreferences(preference);
      } catch (_) {}
    }
    return _localDataSource?.updatePreferences(preference) ?? preference;
  }

  @override
  Future<MatchFollow> followMatch(MatchFollow follow) async {
    if (_remoteDataSource != null) {
      try {
        return await _remoteDataSource.followMatch(follow);
      } catch (_) {}
    }
    return _localDataSource?.followMatch(follow) ?? follow;
  }

  @override
  Future<void> unfollowMatch({
    required String userId,
    required String matchId,
  }) async {
    if (_remoteDataSource != null) {
      try {
        await _remoteDataSource.unfollowMatch(userId: userId, matchId: matchId);
        return;
      } catch (_) {}
    }
    _localDataSource?.unfollowMatch(userId, matchId);
  }

  @override
  Future<bool> isMatchFollowed({
    required String userId,
    required String matchId,
  }) async {
    if (_remoteDataSource != null) {
      try {
        await _remoteDataSource.getPreferences(userId);
        return false;
      } catch (_) {}
    }
    return _localDataSource?.isMatchFollowed(userId, matchId) ?? false;
  }

  @override
  Future<TournamentFollow> followTournament(TournamentFollow follow) async {
    if (_remoteDataSource != null) {
      try {
        return await _remoteDataSource.followTournament(follow);
      } catch (_) {}
    }
    return _localDataSource?.followTournament(follow) ?? follow;
  }

  @override
  Future<void> unfollowTournament({
    required String userId,
    required String tournamentId,
  }) async {
    if (_remoteDataSource != null) {
      try {
        await _remoteDataSource
            .unfollowTournament(userId: userId, tournamentId: tournamentId);
        return;
      } catch (_) {}
    }
    _localDataSource?.unfollowTournament(userId, tournamentId);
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
