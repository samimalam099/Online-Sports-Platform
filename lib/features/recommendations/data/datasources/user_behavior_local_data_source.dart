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
    // Clean production state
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
