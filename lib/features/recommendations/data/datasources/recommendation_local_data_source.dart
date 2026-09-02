import 'dart:math';
import '../../../sports_profile/domain/entities/preferred_playing_time.dart';
import '../../../sports_profile/domain/entities/price_preference.dart';
import '../../../sports_profile/domain/entities/skill_level.dart';
import '../../../sports_profile/domain/entities/sport_interest.dart';
import '../../../sports_profile/domain/entities/sports_goal.dart';
import '../../../sports_profile/domain/entities/sports_interest_profile.dart';
import '../../domain/entities/recommendation_score.dart';
import '../../domain/entities/user_behavior_signal.dart';

abstract class RecommendationLocalDataSource {
  Future<List<RecommendationScore>> generatePersonalizedFeed({
    required SportsInterestProfile profile,
    required List<UserBehaviorSignal> signals,
    required Set<String> hiddenItemIds,
  });
}

class RecommendationLocalDataSourceImpl
    implements RecommendationLocalDataSource {
  @override
  Future<List<RecommendationScore>> generatePersonalizedFeed({
    required SportsInterestProfile profile,
    required List<UserBehaviorSignal> signals,
    required Set<String> hiddenItemIds,
  }) async {
    final List<_CandidateItem> catalog = _getCandidateCatalog();
    final List<RecommendationScore> scoredList = [];

    // Map sportId to calculated dynamic interest score (0 to 100)
    final Map<String, double> interestMap = {};
    for (var interest in profile.sportInterests) {
      interestMap[interest.sportId.toLowerCase()] = interest.interestScore;
    }
    for (var primary in profile.primarySports) {
      final key = primary.toLowerCase();
      interestMap[key] = max(interestMap[key] ?? 0.0, 90.0);
    }
    for (var secondary in profile.secondarySports) {
      final key = secondary.toLowerCase();
      interestMap[key] = max(interestMap[key] ?? 0.0, 60.0);
    }

    // Process behavior signals to boost active sports
    final now = DateTime.now();
    for (var sig in signals) {
      final key = sig.sportId.toLowerCase();
      final daysOld = now.difference(sig.timestamp).inHours / 24.0;
      final decayMultiplier = exp(-0.03 * daysOld); // Exponential time decay
      final boost = sig.signalType.baseWeight * 3.0 * decayMultiplier;
      interestMap[key] = min(100.0, (interestMap[key] ?? 30.0) + boost);
    }

    for (var item in catalog) {
      if (hiddenItemIds.contains(item.id)) continue;
      if (!item.isAvailable) continue; // Quality & Availability filter

      final sportKey = item.sportId.toLowerCase();
      final sportInterestVal = interestMap[sportKey] ?? 20.0;
      final double normInterest = sportInterestVal / 100.0;

      // 1. Skill Match Score (0.0 - 1.0)
      final userSkill =
          profile.skillLevels[item.sportName] ?? SkillLevel.beginner;
      double skillMatch = 0.5;
      if (item.targetSkillLevel == null || item.targetSkillLevel == userSkill) {
        skillMatch = 1.0;
      } else if ((item.targetSkillLevel == SkillLevel.beginner &&
              userSkill == SkillLevel.intermediate) ||
          (item.targetSkillLevel == SkillLevel.intermediate &&
              userSkill == SkillLevel.advanced)) {
        skillMatch = 0.8;
      } else {
        skillMatch = 0.4;
      }

      // 2. Goal Match Score (0.0 - 1.0)
      double goalMatch = 0.5;
      if (profile.goals.contains(item.alignedGoal)) {
        goalMatch = 1.0;
      }

      // 3. Location / Distance Match Score (0.0 - 1.0)
      double distanceMatch = 0.7;
      if (item.distanceKm <= profile.locationPreference.radiusKm) {
        distanceMatch = 1.0 -
            (item.distanceKm / (profile.locationPreference.radiusKm * 1.5));
        distanceMatch = distanceMatch.clamp(0.2, 1.0);
      } else {
        distanceMatch = 0.2;
      }

      // 4. Timing / Schedule Match Score (0.0 - 1.0)
      double timingMatch = 0.7;
      if (item.timing != null &&
          profile.preferredPlayingTimes.contains(item.timing)) {
        timingMatch = 1.0;
      }

      // 5. Price Match Score (0.0 - 1.0)
      double priceMatch = 0.8;
      if (profile.pricePreference == PricePreference.budget &&
          item.priceLevel == PricePreference.budget) {
        priceMatch = 1.0;
      } else if (profile.pricePreference == PricePreference.premium &&
          item.priceLevel == PricePreference.premium) {
        priceMatch = 1.0;
      }

      // Hybrid Recommendation Final Score calculation
      final double finalScore = (normInterest * 0.35) +
          (skillMatch * 0.20) +
          (goalMatch * 0.15) +
          (distanceMatch * 0.15) +
          (timingMatch * 0.10) +
          (priceMatch * 0.05);

      final explanation = _buildExplanation(
        item: item,
        profile: profile,
        sportInterestVal: sportInterestVal,
        skillMatch: skillMatch,
        goalMatch: goalMatch,
      );

      scoredList.add(RecommendationScore(
        itemId: item.id,
        itemType: item.type,
        title: item.title,
        subtitle: item.subtitle,
        imageUrl: item.imageUrl,
        sportId: item.sportId,
        sportName: item.sportName,
        relevanceScore: normInterest,
        interestScore: normInterest,
        distanceScore: distanceMatch,
        availabilityScore: 1.0,
        qualityScore: item.rating / 5.0,
        skillMatchScore: skillMatch,
        goalMatchScore: goalMatch,
        finalScore: finalScore,
        explanation: explanation,
        reasonCode: 'hybrid_match',
        attributes: {
          'distanceKm': item.distanceKm,
          'priceLevel': item.priceLevel.name,
          'rating': item.rating,
        },
      ));
    }

    // Sort by finalScore descending
    scoredList.sort((a, b) => b.finalScore.compareTo(a.finalScore));

    // Inject Exploration (10% exploration diversity so recommendations don't form a bubble)
    _injectExplorationDiversity(scoredList);

    return scoredList;
  }

  void _injectExplorationDiversity(List<RecommendationScore> list) {
    if (list.length <= 4) return;
    // Find an item from a non-top sport and move it to index 3 for exploration
    final topSport = list.first.sportName;
    for (int i = 3; i < list.length; i++) {
      if (list[i].sportName != topSport) {
        final exploratoryItem = list.removeAt(i);
        list.insert(3, exploratoryItem);
        break;
      }
    }
  }

  String _buildExplanation({
    required _CandidateItem item,
    required SportsInterestProfile profile,
    required double sportInterestVal,
    required double skillMatch,
    required double goalMatch,
  }) {
    if (sportInterestVal >= 85.0 &&
        profile.primarySports.contains(item.sportName)) {
      return 'Recommended because ${item.sportName} is your primary sport & matches your skill level.';
    } else if (goalMatch >= 0.9) {
      return 'Recommended because it aligns with your goal to ${item.alignedGoal.displayName.toLowerCase()}.';
    } else if (item.distanceKm <= 5.0) {
      return 'Recommended because it is nearby (${item.distanceKm} km from you).';
    } else if (item.timing != null &&
        profile.preferredPlayingTimes.contains(item.timing)) {
      return 'Recommended because it matches your preferred ${item.timing!.name} playing schedule.';
    } else {
      return 'Recommended based on your activity and sport interest profile.';
    }
  }

  List<_CandidateItem> _getCandidateCatalog() {
    return [
      // Cricket Catalog Items
      _CandidateItem(
        id: 'acad_cricket_1',
        type: RecommendationItemType.academy,
        title: 'Apex Cricket Academy',
        subtitle:
            'Pro turf pitches • Evening batches • High performance training',
        sportId: 'cricket',
        sportName: 'Cricket',
        targetSkillLevel: SkillLevel.intermediate,
        alignedGoal: SportsGoal.findAcademy,
        distanceKm: 4.5,
        timing: PreferredPlayingTime.evening,
        priceLevel: PricePreference.moderate,
        rating: 4.8,
      ),
      _CandidateItem(
        id: 'coach_cricket_1',
        type: RecommendationItemType.coach,
        title: 'Coach Rajesh Sharma',
        subtitle: 'BCCI Level-2 Certified • Bowling & Batting Specialist',
        sportId: 'cricket',
        sportName: 'Cricket',
        targetSkillLevel: SkillLevel.intermediate,
        alignedGoal: SportsGoal.findCoach,
        distanceKm: 6.2,
        timing: PreferredPlayingTime.evening,
        priceLevel: PricePreference.moderate,
        rating: 4.9,
      ),
      _CandidateItem(
        id: 'grd_cricket_1',
        type: RecommendationItemType.ground,
        title: 'Koramangala Cricket Turf',
        subtitle: 'Full-size Floodlit Turf Ground • Slots available tonight',
        sportId: 'cricket',
        sportName: 'Cricket',
        targetSkillLevel: SkillLevel.intermediate,
        alignedGoal: SportsGoal.bookGrounds,
        distanceKm: 3.8,
        timing: PreferredPlayingTime.evening,
        priceLevel: PricePreference.moderate,
        rating: 4.7,
      ),
      _CandidateItem(
        id: 'tourn_cricket_1',
        type: RecommendationItemType.tournament,
        title: 'Bangalore Premier T20 Cup',
        subtitle: 'Rs. 50,000 Cash Prize • 16 Teams • Open for Registration',
        sportId: 'cricket',
        sportName: 'Cricket',
        targetSkillLevel: SkillLevel.intermediate,
        alignedGoal: SportsGoal.compete,
        distanceKm: 8.0,
        timing: PreferredPlayingTime.evening,
        priceLevel: PricePreference.moderate,
        rating: 4.9,
      ),
      _CandidateItem(
        id: 'prod_cricket_bat',
        type: RecommendationItemType.product,
        title: 'SG Tournament Grade English Willow Bat',
        subtitle: 'Grade 1 Willow • Lightweight Balance • 15% OFF',
        sportId: 'cricket',
        sportName: 'Cricket',
        targetSkillLevel: SkillLevel.intermediate,
        alignedGoal: SportsGoal.improveSkills,
        distanceKm: 1.0,
        priceLevel: PricePreference.moderate,
        rating: 4.8,
      ),

      // Football Catalog Items
      _CandidateItem(
        id: 'acad_football_1',
        type: RecommendationItemType.academy,
        title: 'Junior Kickers Football Academy',
        subtitle: 'Beginner & Youth drills • Morning batches',
        sportId: 'football',
        sportName: 'Football',
        targetSkillLevel: SkillLevel.beginner,
        alignedGoal: SportsGoal.learnSport,
        distanceKm: 5.0,
        timing: PreferredPlayingTime.morning,
        priceLevel: PricePreference.budget,
        rating: 4.6,
      ),
      _CandidateItem(
        id: 'coach_football_1',
        type: RecommendationItemType.coach,
        title: 'Coach Alex D\'Souza',
        subtitle: 'AIFF C-License Coach • Tactical & Fundamental Passing',
        sportId: 'football',
        sportName: 'Football',
        targetSkillLevel: SkillLevel.beginner,
        alignedGoal: SportsGoal.findCoach,
        distanceKm: 7.5,
        timing: PreferredPlayingTime.morning,
        priceLevel: PricePreference.budget,
        rating: 4.8,
      ),
      _CandidateItem(
        id: 'grd_football_1',
        type: RecommendationItemType.ground,
        title: 'Arena 5v5 Football Turf',
        subtitle: 'FIFA Quality Synthetic Grass • Morning slots open',
        sportId: 'football',
        sportName: 'Football',
        targetSkillLevel: SkillLevel.beginner,
        alignedGoal: SportsGoal.bookGrounds,
        distanceKm: 2.4,
        timing: PreferredPlayingTime.morning,
        priceLevel: PricePreference.budget,
        rating: 4.7,
      ),
      _CandidateItem(
        id: 'prod_football_boot',
        type: RecommendationItemType.product,
        title: 'Puma Future Firm Ground Boots',
        subtitle: 'Ergonomic Stud Pattern • Ideal for Beginners',
        sportId: 'football',
        sportName: 'Football',
        targetSkillLevel: SkillLevel.beginner,
        alignedGoal: SportsGoal.fitness,
        distanceKm: 1.0,
        priceLevel: PricePreference.budget,
        rating: 4.7,
      ),

      // Tennis Catalog Items
      _CandidateItem(
        id: 'coach_tennis_1',
        type: RecommendationItemType.coach,
        title: 'Coach Vikram Malhotra',
        subtitle: 'Former National Player • High Performance Biomechanics',
        sportId: 'tennis',
        sportName: 'Tennis',
        targetSkillLevel: SkillLevel.advanced,
        alignedGoal: SportsGoal.analyzePerformance,
        distanceKm: 12.0,
        timing: PreferredPlayingTime.evening,
        priceLevel: PricePreference.premium,
        rating: 4.95,
      ),
      _CandidateItem(
        id: 'acad_tennis_1',
        type: RecommendationItemType.academy,
        title: 'Grand Slam Tennis Excellence Center',
        subtitle: 'Synthetic Hard Courts • Video Motion Tracking',
        sportId: 'tennis',
        sportName: 'Tennis',
        targetSkillLevel: SkillLevel.advanced,
        alignedGoal: SportsGoal.improveSkills,
        distanceKm: 14.0,
        timing: PreferredPlayingTime.evening,
        priceLevel: PricePreference.premium,
        rating: 4.9,
      ),
      _CandidateItem(
        id: 'video_tennis_1',
        type: RecommendationItemType.video,
        title: 'Serve Kinematic Analysis Report',
        subtitle: 'AI Pose tracking • Angular velocity breakdown',
        sportId: 'tennis',
        sportName: 'Tennis',
        targetSkillLevel: SkillLevel.advanced,
        alignedGoal: SportsGoal.analyzePerformance,
        distanceKm: 0.1,
        timing: PreferredPlayingTime.evening,
        priceLevel: PricePreference.premium,
        rating: 5.0,
      ),
      _CandidateItem(
        id: 'prod_tennis_racket',
        type: RecommendationItemType.product,
        title: 'Wilson Pro Staff 97 v14 Racket',
        subtitle: 'Precision Control • Carbon Fiber Weave',
        sportId: 'tennis',
        sportName: 'Tennis',
        targetSkillLevel: SkillLevel.advanced,
        alignedGoal: SportsGoal.compete,
        distanceKm: 1.0,
        priceLevel: PricePreference.premium,
        rating: 4.9,
      ),

      // Exploration Items (Badminton, Basketball)
      _CandidateItem(
        id: 'grd_badminton_1',
        type: RecommendationItemType.ground,
        title: 'Smash Point Badminton Arena',
        subtitle: 'Wooden Synthetic Courts • Air Conditioned',
        sportId: 'badminton',
        sportName: 'Badminton',
        targetSkillLevel: SkillLevel.beginner,
        alignedGoal: SportsGoal.fitness,
        distanceKm: 3.0,
        timing: PreferredPlayingTime.evening,
        priceLevel: PricePreference.budget,
        rating: 4.5,
      ),
    ];
  }
}

class _CandidateItem {
  final String id;
  final RecommendationItemType type;
  final String title;
  final String subtitle;
  final String? imageUrl;
  final String sportId;
  final String sportName;
  final SkillLevel? targetSkillLevel;
  final SportsGoal alignedGoal;
  final double distanceKm;
  final PreferredPlayingTime? timing;
  final PricePreference priceLevel;
  final double rating;
  final bool isAvailable;

  const _CandidateItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    this.imageUrl,
    required this.sportId,
    required this.sportName,
    this.targetSkillLevel,
    required this.alignedGoal,
    required this.distanceKm,
    this.timing,
    required this.priceLevel,
    required this.rating,
    this.isAvailable = true,
  });
}
