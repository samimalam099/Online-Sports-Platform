import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/sports_feed/data/repositories/follow_repository_impl.dart';

void main() {
  group('FollowRepository Tests', () {
    late FollowRepositoryImpl followRepo;

    setUp(() {
      followRepo = FollowRepositoryImpl();
    });

    test('getFollowedEntities returns initial followed entities', () async {
      final list = await followRepo.getFollowedEntities('current_user');
      expect(list.isNotEmpty, isTrue);
      expect(list.any((f) => f.entityId == 'cricket'), isTrue);
    });

    test('follow and unfollow manages follow relationship', () async {
      await followRepo.follow(
        userId: 'usr_1',
        entityType: 'coach',
        entityId: 'coach_99',
      );

      var isFollowing = await followRepo.isFollowing(
        userId: 'usr_1',
        entityType: 'coach',
        entityId: 'coach_99',
      );
      expect(isFollowing, isTrue);

      await followRepo.unfollow(
        userId: 'usr_1',
        entityType: 'coach',
        entityId: 'coach_99',
      );

      isFollowing = await followRepo.isFollowing(
        userId: 'usr_1',
        entityType: 'coach',
        entityId: 'coach_99',
      );
      expect(isFollowing, isFalse);
    });
  });
}
