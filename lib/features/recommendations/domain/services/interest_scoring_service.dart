import '../../../sports_profile/domain/entities/sports_interest_profile.dart';
import '../entities/user_behavior_signal.dart';

abstract class InterestScoringService {
  /// Records a user behavior signal (view, search, save, book, join, etc.).
  Future<void> recordSignal(UserBehaviorSignal signal);

  /// Calculates dynamic interest scores for all user sports combining explicit preferences,
  /// behavior signals, and applying exponential time decay.
  Future<SportsInterestProfile> calculateInterest(
    SportsInterestProfile profile,
    List<UserBehaviorSignal> signals,
  );

  /// Applies exponential time decay to older signals so recent behavior carries more weight.
  List<UserBehaviorSignal> decaySignals(
    List<UserBehaviorSignal> signals, {
    double halfLifeDays = 30.0,
  });

  /// Fetches current sports interest profile for user.
  Future<SportsInterestProfile> getInterestProfile(String userId);
}
