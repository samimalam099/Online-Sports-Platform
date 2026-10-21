import '../../../../core/network/api_client.dart';
import '../../domain/entities/follow_entity.dart';
import '../../domain/repositories/follow_repository.dart';

class FollowRepositoryImpl implements FollowRepository {
  final ApiClient? _apiClient;
  final List<FollowEntity> _follows = [];

  FollowRepositoryImpl([this._apiClient]);

  @override
  Future<List<FollowEntity>> getFollowedEntities(String userId) async {
    if (_apiClient != null) {
      try {
        final res = await _apiClient.get('/users/me/follows');
        final raw = res is Map && res['data'] is List
            ? res['data'] as List
            : (res is List ? res : []);
        if (raw.isNotEmpty) {
          final items = raw.map((item) {
            final m = Map<String, dynamic>.from(item as Map);
            return FollowEntity(
              userId: userId,
              entityType: (m['entityType'] ?? 'sport').toString(),
              entityId: (m['entityId'] ?? '').toString(),
              createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? '') ??
                  DateTime.now(),
            );
          }).toList();
          return items;
        }
      } catch (_) {}
    }
    return _follows.where((f) => f.userId == userId).toList();
  }

  @override
  Future<void> follow({
    required String userId,
    required String entityType,
    required String entityId,
  }) async {
    if (_apiClient != null) {
      try {
        await _apiClient.post('/users/me/follows', data: {
          'entityType': entityType,
          'entityId': entityId,
        });
      } catch (_) {}
    }
    if (!await isFollowing(
        userId: userId, entityType: entityType, entityId: entityId)) {
      _follows.add(FollowEntity(
        userId: userId,
        entityType: entityType,
        entityId: entityId,
        createdAt: DateTime.now(),
      ));
    }
  }

  @override
  Future<void> unfollow({
    required String userId,
    required String entityType,
    required String entityId,
  }) async {
    if (_apiClient != null) {
      try {
        await _apiClient.delete('/users/me/follows/$entityType/$entityId');
      } catch (_) {}
    }
    _follows.removeWhere((f) =>
        f.userId == userId &&
        f.entityType == entityType &&
        f.entityId == entityId);
  }

  @override
  Future<bool> isFollowing({
    required String userId,
    required String entityType,
    required String entityId,
  }) async {
    final list = await getFollowedEntities(userId);
    return list.any((f) =>
        f.userId == userId &&
        f.entityType == entityType &&
        f.entityId == entityId);
  }
}
