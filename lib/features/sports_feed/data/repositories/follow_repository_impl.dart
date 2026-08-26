import '../../domain/entities/follow_entity.dart';
import '../../domain/repositories/follow_repository.dart';

class FollowRepositoryImpl implements FollowRepository {
  final List<FollowEntity> _follows = [];

  FollowRepositoryImpl() {
    _seedFollows();
  }

  void _seedFollows() {
    _follows.addAll([
      FollowEntity(
        userId: 'current_user',
        entityType: 'sport',
        entityId: 'cricket',
        createdAt: DateTime.now(),
      ),
      FollowEntity(
        userId: 'current_user',
        entityType: 'sport',
        entityId: 'tennis',
        createdAt: DateTime.now(),
      ),
      FollowEntity(
        userId: 'current_user',
        entityType: 'match',
        entityId: 'match_1',
        createdAt: DateTime.now(),
      ),
    ]);
  }

  @override
  Future<List<FollowEntity>> getFollowedEntities(String userId) async {
    return _follows.where((f) => f.userId == userId).toList();
  }

  @override
  Future<void> follow({
    required String userId,
    required String entityType,
    required String entityId,
  }) async {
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
    return _follows.any((f) =>
        f.userId == userId &&
        f.entityType == entityType &&
        f.entityId == entityId);
  }
}
