import '../../../sports_profile/domain/entities/sports_interest_profile.dart';
import '../../domain/entities/recommendation_feedback.dart';
import '../../domain/entities/recommendation_score.dart';
import '../../domain/entities/user_behavior_signal.dart';
import '../../domain/services/interest_scoring_service.dart';
import '../../domain/services/recommendation_engine.dart';
import '../datasources/recommendation_local_data_source.dart';
import '../datasources/sports_profile_local_data_source.dart';
import '../datasources/user_behavior_local_data_source.dart';

class RecommendationRepositoryImpl
    implements RecommendationEngine, InterestScoringService {
  final RecommendationLocalDataSource recDataSource;
  final SportsProfileLocalDataSource profileDataSource;
  final UserBehaviorLocalDataSource behaviorDataSource;

  // Simple in-memory Recommendation Cache
  final Map<String, List<RecommendationScore>> _cache = {};

  RecommendationRepositoryImpl({
    required this.recDataSource,
    required this.profileDataSource,
    required this.behaviorDataSource,
  });

  void invalidateCache(String userId) {
    _cache.remove(userId);
  }

  // --- InterestScoringService implementation ---

  @override
  Future<void> recordSignal(UserBehaviorSignal signal) async {
    await behaviorDataSource.recordSignal(signal);
    invalidateCache(signal.userId);
  }

  @override
  Future<SportsInterestProfile> calculateInterest(
    SportsInterestProfile profile,
    List<UserBehaviorSignal> signals,
  ) async {
    final decayed = decaySignals(signals);
    final now = DateTime.now();

    // Map sportId to calculated score
    final Map<String, double> scores = {};
    for (var interest in profile.sportInterests) {
      scores[interest.sportId] = interest.interestScore;
    }

    for (var sig in decayed) {
      final key = sig.sportId.toLowerCase();
      scores[key] = ((scores[key] ?? 30.0) + sig.signalType.baseWeight * 2.0)
          .clamp(0.0, 100.0);
    }

    final updatedInterests = profile.sportInterests.map((interest) {
      final key = interest.sportId.toLowerCase();
      final newScore = scores[key] ?? interest.interestScore;
      return interest.copyWith(interestScore: newScore, lastActiveAt: now);
    }).toList();

    return profile.copyWith(
      sportInterests: updatedInterests,
      lastUpdatedAt: now,
    );
  }

  @override
  List<UserBehaviorSignal> decaySignals(
    List<UserBehaviorSignal> signals, {
    double halfLifeDays = 30.0,
  }) {
    final now = DateTime.now();
    return signals.map((sig) {
      final ageDays = now.difference(sig.timestamp).inHours / 24.0;
      final decayMultiplier = (1.0 / (1.0 + (ageDays / halfLifeDays)));
      return UserBehaviorSignal(
        id: sig.id,
        userId: sig.userId,
        signalType: sig.signalType,
        sportId: sig.sportId,
        entityId: sig.entityId,
        timestamp: sig.timestamp,
        metadata: {
          ...sig.metadata,
          'decayedWeight': sig.signalType.baseWeight * decayMultiplier,
        },
      );
    }).toList();
  }

  @override
  Future<SportsInterestProfile> getInterestProfile(String userId) async {
    final profile = await profileDataSource.getProfile(userId);
    final signals = await behaviorDataSource.getSignals(userId);
    return calculateInterest(profile, signals);
  }

  // --- RecommendationEngine implementation ---

  @override
  Future<List<RecommendationScore>> getPersonalizedHome(String userId) async {
    if (_cache.containsKey(userId)) {
      return _cache[userId]!;
    }
    final profile = await getInterestProfile(userId);
    final signals = await behaviorDataSource.getSignals(userId);
    final hidden = await behaviorDataSource.getHiddenItemIds(userId);

    final feed = await recDataSource.generatePersonalizedFeed(
      profile: profile,
      signals: signals,
      hiddenItemIds: hidden,
    );

    _cache[userId] = feed;
    return feed;
  }

  @override
  Future<List<RecommendationScore>> getRecommendedAcademies(
      String userId) async {
    final feed = await getPersonalizedHome(userId);
    return feed
        .where((item) => item.itemType == RecommendationItemType.academy)
        .toList();
  }

  @override
  Future<List<RecommendationScore>> getRecommendedGrounds(String userId) async {
    final feed = await getPersonalizedHome(userId);
    return feed
        .where((item) => item.itemType == RecommendationItemType.ground)
        .toList();
  }

  @override
  Future<List<RecommendationScore>> getRecommendedCoaches(String userId) async {
    final feed = await getPersonalizedHome(userId);
    return feed
        .where((item) => item.itemType == RecommendationItemType.coach)
        .toList();
  }

  @override
  Future<List<RecommendationScore>> getRecommendedTournaments(
      String userId) async {
    final feed = await getPersonalizedHome(userId);
    return feed
        .where((item) => item.itemType == RecommendationItemType.tournament)
        .toList();
  }

  @override
  Future<List<RecommendationScore>> getRecommendedMatches(String userId) async {
    final feed = await getPersonalizedHome(userId);
    return feed
        .where((item) => item.itemType == RecommendationItemType.match)
        .toList();
  }

  @override
  Future<List<RecommendationScore>> getRecommendedProducts(
      String userId) async {
    final feed = await getPersonalizedHome(userId);
    return feed
        .where((item) => item.itemType == RecommendationItemType.product)
        .toList();
  }

  @override
  Future<List<RecommendationScore>> getRecommendedContent(String userId) async {
    final feed = await getPersonalizedHome(userId);
    return feed
        .where((item) =>
            item.itemType == RecommendationItemType.content ||
            item.itemType == RecommendationItemType.video)
        .toList();
  }

  @override
  Future<void> submitFeedback(RecommendationFeedback feedback) async {
    await behaviorDataSource.recordFeedback(feedback);
    invalidateCache(feedback.userId);
  }

  @override
  Future<void> hideRecommendation(String userId, String itemId) async {
    await behaviorDataSource.hideItem(userId, itemId);
    invalidateCache(userId);
  }

  @override
  Future<String> getWhyThisRecommendation(String userId, String itemId) async {
    final feed = await getPersonalizedHome(userId);
    final match = feed.firstWhere(
      (item) => item.itemId == itemId,
      orElse: () => RecommendationScore(
        itemId: itemId,
        itemType: RecommendationItemType.academy,
        title: '',
        subtitle: '',
        sportId: 'general',
        sportName: 'General',
        finalScore: 0.5,
        explanation:
            'Recommended based on overall popular activities in your area.',
        reasonCode: 'default_popular',
      ),
    );
    return match.explanation;
  }
}
