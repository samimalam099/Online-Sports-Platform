import '../entities/follow_entity.dart';

abstract class FollowRepository {
  Future<List<FollowEntity>> getFollowedEntities(String userId);
  Future<void> follow({
    required String userId,
    required String entityType,
    required String entityId,
  });
  Future<void> unfollow({
    required String userId,
    required String entityType,
    required String entityId,
  });
  Future<bool> isFollowing({
    required String userId,
    required String entityType,
    required String entityId,
  });
}
