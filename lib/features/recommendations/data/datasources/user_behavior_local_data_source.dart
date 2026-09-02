import '../../domain/entities/recommendation_feedback.dart';
import '../../domain/entities/user_behavior_signal.dart';

abstract class UserBehaviorLocalDataSource {
  Future<void> recordSignal(UserBehaviorSignal signal);
  Future<List<UserBehaviorSignal>> getSignals(String userId);
  Future<void> recordFeedback(RecommendationFeedback feedback);
  Future<List<RecommendationFeedback>> getFeedback(String userId);
  Future<Set<String>> getHiddenItemIds(String userId);
  Future<void> hideItem(String userId, String itemId);
}

class UserBehaviorLocalDataSourceImpl implements UserBehaviorLocalDataSource {
  final Map<String, List<UserBehaviorSignal>> _signalStore = {};
  final Map<String, List<RecommendationFeedback>> _feedbackStore = {};
  final Map<String, Set<String>> _hiddenItemsStore = {};

  UserBehaviorLocalDataSourceImpl() {
    _initMockSignals();
  }

  void _initMockSignals() {
    final now = DateTime.now();

    // User A (Cricket signals)
    _signalStore['user_a'] = [
      UserBehaviorSignal(
        id: 'sig_a1',
        userId: 'user_a',
        signalType: BehaviorSignalType.tournamentRegistered,
        sportId: 'cricket',
        entityId: 'tourn_101',
        timestamp: now.subtract(const Duration(days: 2)),
      ),
      UserBehaviorSignal(
        id: 'sig_a2',
        userId: 'user_a',
        signalType: BehaviorSignalType.groundBooked,
        sportId: 'cricket',
        entityId: 'grd_101',
        timestamp: now.subtract(const Duration(days: 4)),
      ),
      UserBehaviorSignal(
        id: 'sig_a3',
        userId: 'user_a',
        signalType: BehaviorSignalType.coachViewed,
        sportId: 'cricket',
        entityId: 'coach_1',
        timestamp: now.subtract(const Duration(days: 1)),
      ),
    ];

    // User B (Football signals)
    _signalStore['user_b'] = [
      UserBehaviorSignal(
        id: 'sig_b1',
        userId: 'user_b',
        signalType: BehaviorSignalType.academyJoined,
        sportId: 'football',
        entityId: 'academy_101',
        timestamp: now.subtract(const Duration(days: 1)),
      ),
      UserBehaviorSignal(
        id: 'sig_b2',
        userId: 'user_b',
        signalType: BehaviorSignalType.productViewed,
        sportId: 'football',
        entityId: 'prod_boot',
        timestamp: now.subtract(const Duration(days: 3)),
      ),
    ];

    // User C (Tennis signals)
    _signalStore['user_c'] = [
      UserBehaviorSignal(
        id: 'sig_c1',
        userId: 'user_c',
        signalType: BehaviorSignalType.videoAnalyzed,
        sportId: 'tennis',
        entityId: 'vid_101',
        timestamp: now.subtract(const Duration(hours: 5)),
      ),
      UserBehaviorSignal(
        id: 'sig_c2',
        userId: 'user_c',
        signalType: BehaviorSignalType.coachBooked,
        sportId: 'tennis',
        entityId: 'coach_tennis',
        timestamp: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  @override
  Future<void> recordSignal(UserBehaviorSignal signal) async {
    final list = _signalStore.putIfAbsent(signal.userId, () => []);
    list.add(signal);
  }

  @override
  Future<List<UserBehaviorSignal>> getSignals(String userId) async {
    return _signalStore[userId] ?? [];
  }

  @override
  Future<void> recordFeedback(RecommendationFeedback feedback) async {
    final list = _feedbackStore.putIfAbsent(feedback.userId, () => []);
    list.add(feedback);
    if (feedback.feedbackType == RecommendationFeedbackType.notInterested ||
        feedback.feedbackType == RecommendationFeedbackType.dismissed ||
        feedback.feedbackType == RecommendationFeedbackType.dislike) {
      await hideItem(feedback.userId, feedback.itemId);
    }
  }

  @override
  Future<List<RecommendationFeedback>> getFeedback(String userId) async {
    return _feedbackStore[userId] ?? [];
  }

  @override
  Future<Set<String>> getHiddenItemIds(String userId) async {
    return _hiddenItemsStore[userId] ?? {};
  }

  @override
  Future<void> hideItem(String userId, String itemId) async {
    final set = _hiddenItemsStore.putIfAbsent(userId, () => {});
    set.add(itemId);
  }
}
