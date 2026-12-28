import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/device_token.dart';
import '../../domain/entities/failed_notification.dart';
import '../../domain/entities/notification_enums.dart';
import '../../domain/entities/notification_follows.dart';
import '../../domain/entities/notification_preference.dart';

abstract class NotificationRemoteDataSource {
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
  Future<void> unfollowMatch({
    required String userId,
    required String matchId,
  });
  Future<TournamentFollow> followTournament(TournamentFollow follow);
  Future<void> unfollowTournament({
    required String userId,
    required String tournamentId,
  });
  Future<AcademyFollow> followAcademy(AcademyFollow follow);
  Future<void> unfollowAcademy({
    required String userId,
    required String academyId,
  });
  Future<List<FailedNotification>> getFailedNotifications();
  Future<void> retryFailedNotification(String id);
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final ApiClient _apiClient;
  final Map<String, NotificationPreference> _preferences = {};
  final List<MatchFollow> _matchFollows = [];
  final List<TournamentFollow> _tournamentFollows = [];
  final List<AcademyFollow> _academyFollows = [];
  final List<DeviceToken> _tokens = [];

  NotificationRemoteDataSourceImpl(this._apiClient);

  List<dynamic> _unwrapList(dynamic res) {
    if (res == null) return [];
    if (res is List) return res;
    if (res is Map) {
      if (res['data'] is List) return res['data'] as List;
      if (res['data'] is Map && (res['data'] as Map)['data'] is List) {
        return (res['data'] as Map)['data'] as List;
      }
    }
    return [];
  }

  Map<String, dynamic>? _unwrapObject(dynamic res) {
    if (res == null || res is! Map) return null;
    var current = Map<String, dynamic>.from(res);
    while (current.containsKey('data') && current['data'] is Map) {
      current = Map<String, dynamic>.from(current['data'] as Map);
    }
    return current;
  }

  NotificationType _mapType(String? typeStr) {
    final t = (typeStr ?? '').toLowerCase();
    if (t.contains('match')) return NotificationType.match;
    if (t.contains('tourn')) return NotificationType.tournament;
    if (t.contains('acad')) return NotificationType.academy;
    if (t.contains('coach')) return NotificationType.coach;
    if (t.contains('book')) return NotificationType.booking;
    if (t.contains('order') || t.contains('market')) return NotificationType.marketplace;
    if (t.contains('video')) return NotificationType.videoAnalysis;
    return NotificationType.system;
  }

  NotificationCategory _mapCategory(String? catStr) {
    final c = (catStr ?? '').toLowerCase();
    if (c.contains('match')) return NotificationCategory.match;
    if (c.contains('tourn')) return NotificationCategory.tournament;
    if (c.contains('acad')) return NotificationCategory.academy;
    if (c.contains('coach')) return NotificationCategory.coach;
    if (c.contains('book')) return NotificationCategory.booking;
    if (c.contains('order') || c.contains('market')) return NotificationCategory.marketplace;
    if (c.contains('video')) return NotificationCategory.video;
    return NotificationCategory.system;
  }

  AppNotification _mapJsonToNotification(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final userId = (json['userId'] ?? '').toString();
    final title = (json['title'] ?? 'Notification').toString();
    final body = (json['body'] ?? json['message'] ?? '').toString();
    final isRead = json['isRead'] == true;
    final typeStr = json['type']?.toString();
    final notifType = _mapType(typeStr);
    final notifCat = _mapCategory(typeStr);
    final createdAtStr = json['createdAt']?.toString();
    final createdAt = createdAtStr != null
        ? (DateTime.tryParse(createdAtStr) ?? DateTime.now())
        : DateTime.now();

    return AppNotification(
      id: id,
      userId: userId,
      type: notifType,
      category: notifCat,
      title: title,
      body: body,
      image: json['image']?.toString(),
      isRead: isRead,
      status: isRead ? NotificationStatus.read : NotificationStatus.unread,
      createdAt: createdAt,
      deepLink: json['deepLink']?.toString(),
      metadata: json['metadata'] is Map ? Map<String, dynamic>.from(json['metadata'] as Map) : const {},
    );
  }

  @override
  Future<List<AppNotification>> getNotifications({
    String? userId,
    NotificationCategory? category,
  }) async {
    try {
      final query = <String, dynamic>{'limit': 50};
      if (category != null) {
        query['type'] = category.name.toUpperCase();
      }
      final res = await _apiClient.get('/notifications', queryParameters: query);
      final rawList = _unwrapList(res);
      var list = rawList
          .whereType<Map>()
          .map((m) => _mapJsonToNotification(Map<String, dynamic>.from(m)))
          .toList();

      if (category != null) {
        list = list.where((n) => n.category == category).toList();
      }
      return list;
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to fetch notifications: $e');
    }
  }

  @override
  Future<int> getUnreadCount({String? userId}) async {
    try {
      final res = await _apiClient.get('/notifications/unread-count');
      if (res is Map) {
        if (res['data'] is Map && res['data']['count'] != null) {
          return (res['data']['count'] as num).toInt();
        }
        if (res['count'] != null) {
          return (res['count'] as num).toInt();
        }
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  @override
  Future<void> markRead(String notificationId) async {
    try {
      await _apiClient.patch('/notifications/$notificationId/read');
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to mark notification read: $e');
    }
  }

  @override
  Future<void> markAllRead({String? userId}) async {
    try {
      await _apiClient.patch('/notifications/read-all');
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to mark all read: $e');
    }
  }

  @override
  Future<DeviceToken> registerDevice(DeviceToken token) async {
    try {
      await _apiClient.post(
        '/notifications/device-token',
        data: {
          'token': token.token,
          'platform': token.platform.name.toUpperCase(),
        },
      );
      _tokens.removeWhere((t) => t.id == token.id || t.token == token.token);
      _tokens.add(token);
      return token;
    } catch (e) {
      _tokens.add(token);
      return token;
    }
  }

  @override
  Future<void> unregisterDevice(String tokenId) async {
    try {
      final tokenObj = _tokens.cast<DeviceToken?>().firstWhere(
            (t) => t?.id == tokenId,
            orElse: () => null,
          );
      final rawToken = tokenObj?.token ?? tokenId;
      await _apiClient.delete('/notifications/device-token/$rawToken');
      _tokens.removeWhere((t) => t.id == tokenId || t.token == tokenId);
    } catch (e) {
      _tokens.removeWhere((t) => t.id == tokenId);
    }
  }

  @override
  Future<List<DeviceToken>> getActiveDeviceTokens(String userId) async {
    return _tokens.where((t) => t.userId == userId && t.isActive).toList();
  }

  @override
  Future<void> purgeStaleTokens(String userId) async {
    _tokens.removeWhere((t) => t.userId == userId && !t.isActive);
  }

  @override
  Future<NotificationPreference> getPreferences(String userId) async {
    return _preferences[userId] ??
        NotificationPreference(
          userId: userId,
        );
  }

  @override
  Future<NotificationPreference> updatePreferences(
      NotificationPreference preference) async {
    _preferences[preference.userId] = preference;
    return preference;
  }

  @override
  Future<MatchFollow> followMatch(MatchFollow follow) async {
    _matchFollows.removeWhere(
        (f) => f.userId == follow.userId && f.matchId == follow.matchId);
    _matchFollows.add(follow);
    return follow;
  }

  @override
  Future<void> unfollowMatch({
    required String userId,
    required String matchId,
  }) async {
    _matchFollows
        .removeWhere((f) => f.userId == userId && f.matchId == matchId);
  }

  @override
  Future<TournamentFollow> followTournament(TournamentFollow follow) async {
    _tournamentFollows.removeWhere((f) =>
        f.userId == follow.userId && f.tournamentId == follow.tournamentId);
    _tournamentFollows.add(follow);
    return follow;
  }

  @override
  Future<void> unfollowTournament({
    required String userId,
    required String tournamentId,
  }) async {
    _tournamentFollows.removeWhere(
        (f) => f.userId == userId && f.tournamentId == tournamentId);
  }

  @override
  Future<AcademyFollow> followAcademy(AcademyFollow follow) async {
    _academyFollows.removeWhere((f) =>
        f.userId == follow.userId && f.academyId == follow.academyId);
    _academyFollows.add(follow);
    return follow;
  }

  @override
  Future<void> unfollowAcademy({
    required String userId,
    required String academyId,
  }) async {
    _academyFollows.removeWhere(
        (f) => f.userId == userId && f.academyId == academyId);
  }

  @override
  Future<List<FailedNotification>> getFailedNotifications() async {
    return [];
  }

  @override
  Future<void> retryFailedNotification(String id) async {}
}
