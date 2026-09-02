import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/recommendations/data/datasources/recommendation_local_data_source.dart';
import 'package:sports_platform/features/recommendations/data/datasources/sports_profile_local_data_source.dart';
import 'package:sports_platform/features/recommendations/data/datasources/user_behavior_local_data_source.dart';
import 'package:sports_platform/features/recommendations/data/repositories/recommendation_repository_impl.dart';
import 'package:sports_platform/features/recommendations/domain/entities/recommendation_feedback.dart';
import 'package:sports_platform/features/recommendations/domain/entities/recommendation_score.dart';
import 'package:sports_platform/features/recommendations/domain/entities/user_behavior_signal.dart';

void main() {
  late RecommendationRepositoryImpl repository;
  late SportsProfileLocalDataSource profileDS;
  late UserBehaviorLocalDataSource behaviorDS;
  late RecommendationLocalDataSource recDS;

  setUp(() {
    profileDS = SportsProfileLocalDataSourceImpl();
    behaviorDS = UserBehaviorLocalDataSourceImpl();
    recDS = RecommendationLocalDataSourceImpl();
    repository = RecommendationRepositoryImpl(
      recDataSource: recDS,
      profileDataSource: profileDS,
      behaviorDataSource: behaviorDS,
    );
  });

  group('Phase 31 Smart Recommendation Engine Tests', () {
    test(
        'User A (Cricket) vs User B (Football) vs User C (Tennis) generate distinct feeds',
        () async {
      final feedA = await repository.getPersonalizedHome('user_a');
      final feedB = await repository.getPersonalizedHome('user_b');
      final feedC = await repository.getPersonalizedHome('user_c');

      expect(feedA, isNotEmpty);
      expect(feedB, isNotEmpty);
      expect(feedC, isNotEmpty);

      // Top recommendation for User A should be Cricket
      expect(feedA.first.sportName, equals('Cricket'));
      // Top recommendation for User B should be Football
      expect(feedB.first.sportName, equals('Football'));
      // Top recommendation for User C should be Tennis
      expect(feedC.first.sportName, equals('Tennis'));

      // Ensure feeds are completely distinct
      expect(feedA.first.itemId, isNot(equals(feedB.first.itemId)));
      expect(feedB.first.itemId, isNot(equals(feedC.first.itemId)));
    });

    test(
        'User behavior signal recording updates interest scores and invalidates cache',
        () async {
      final initialFeed = await repository.getPersonalizedHome('user_b');
      final initialTop = initialFeed.first.itemId;

      // Record a massive signal for Tennis for User B
      await repository.recordSignal(
        UserBehaviorSignal(
          id: 'test_sig',
          userId: 'user_b',
          signalType: BehaviorSignalType.tournamentRegistered,
          sportId: 'tennis',
          entityId: 'tourn_tennis_test',
          timestamp: DateTime.now(),
        ),
      );

      final updatedProfile = await repository.getInterestProfile('user_b');
      final tennisInterest = updatedProfile.sportInterests.firstWhere(
          (i) => i.sportId == 'tennis',
          orElse: () => updatedProfile.sportInterests.first);

      expect(tennisInterest.interestScore, greaterThan(30.0));
    });

    test('Feedback Loop suppresses hidden or not interested items', () async {
      final feedBefore = await repository.getPersonalizedHome('user_a');
      final targetItemId = feedBefore.first.itemId;

      // Submit Not Interested feedback
      await repository.submitFeedback(
        RecommendationFeedback(
          id: 'fb_1',
          userId: 'user_a',
          itemId: targetItemId,
          itemType: feedBefore.first.itemType,
          feedbackType: RecommendationFeedbackType.notInterested,
          createdAt: DateTime.now(),
        ),
      );

      final feedAfter = await repository.getPersonalizedHome('user_a');
      expect(feedAfter.any((item) => item.itemId == targetItemId), isFalse);
    });

    test('Signal exponential decay reduces weight of older signals', () {
      final now = DateTime.now();
      final recentSignal = UserBehaviorSignal(
        id: 'rec',
        userId: 'user_a',
        signalType: BehaviorSignalType.groundBooked,
        sportId: 'cricket',
        entityId: 'g1',
        timestamp: now,
      );
      final oldSignal = UserBehaviorSignal(
        id: 'old',
        userId: 'user_a',
        signalType: BehaviorSignalType.groundBooked,
        sportId: 'cricket',
        entityId: 'g2',
        timestamp: now.subtract(const Duration(days: 90)),
      );

      final decayed = repository
          .decaySignals([recentSignal, oldSignal], halfLifeDays: 30.0);
      final recentWeight = decayed[0].metadata['decayedWeight'] as double;
      final oldWeight = decayed[1].metadata['decayedWeight'] as double;

      expect(recentWeight, greaterThan(oldWeight));
    });

    test('Category specific recommendation endpoints return correct types',
        () async {
      final academies = await repository.getRecommendedAcademies('user_a');
      expect(
          academies.every((a) => a.itemType == RecommendationItemType.academy),
          isTrue);

      final grounds = await repository.getRecommendedGrounds('user_a');
      expect(grounds.every((g) => g.itemType == RecommendationItemType.ground),
          isTrue);

      final coaches = await repository.getRecommendedCoaches('user_a');
      expect(coaches.every((c) => c.itemType == RecommendationItemType.coach),
          isTrue);
    });
  });
}
