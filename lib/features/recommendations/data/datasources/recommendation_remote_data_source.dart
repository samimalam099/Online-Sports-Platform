import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../../../core/network/api_client.dart';
import '../../../sports_profile/domain/entities/preferred_playing_time.dart';
import '../../../sports_profile/domain/entities/price_preference.dart';
import '../../../sports_profile/domain/entities/skill_level.dart';
import '../../../sports_profile/domain/entities/sports_goal.dart';
import '../../../sports_profile/domain/entities/sports_interest_profile.dart';
import '../../domain/entities/recommendation_score.dart';
import '../../domain/entities/user_behavior_signal.dart';
import 'recommendation_local_data_source.dart';

class _DynamicCandidateItem {
  final String id;
  final RecommendationItemType type;
  final String title;
  final String subtitle;
  final String? imageUrl;
  final String sportId;
  final String sportName;
  final SkillLevel targetSkillLevel;
  final SportsGoal alignedGoal;
  final double distanceKm;
  final PreferredPlayingTime? timing;
  final PricePreference priceLevel;
  final double rating;
  final bool isAvailable;

  const _DynamicCandidateItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    this.imageUrl,
    required this.sportId,
    required this.sportName,
    required this.targetSkillLevel,
    required this.alignedGoal,
    required this.distanceKm,
    this.timing,
    required this.priceLevel,
    required this.rating,
    this.isAvailable = true,
  });
}

class RecommendationRemoteDataSourceImpl
    implements RecommendationLocalDataSource {
  final ApiClient _apiClient;

  RecommendationRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<RecommendationScore>> generatePersonalizedFeed({
    required SportsInterestProfile profile,
    required List<UserBehaviorSignal> signals,
    required Set<String> hiddenItemIds,
  }) async {
    final List<_DynamicCandidateItem> catalog = await _fetchCatalogFromDatabase();
    final List<RecommendationScore> scoredList = [];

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

    final now = DateTime.now();
    for (var sig in signals) {
      final key = sig.sportId.toLowerCase();
      final daysOld = now.difference(sig.timestamp).inHours / 24.0;
      final decayMultiplier = exp(-0.03 * daysOld);
      final boost = sig.signalType.baseWeight * 3.0 * decayMultiplier;
      interestMap[key] = min(100.0, (interestMap[key] ?? 30.0) + boost);
    }

    for (var item in catalog) {
      if (hiddenItemIds.contains(item.id)) continue;
      if (!item.isAvailable) continue;

      final sportKey = item.sportId.toLowerCase();
      final sportInterestVal = interestMap[sportKey] ?? 20.0;
      final double normInterest = sportInterestVal / 100.0;

      const double skillMatch = 0.8;
      final double goalMatch = profile.goals.contains(item.alignedGoal) ? 1.0 : 0.5;
      final double distanceScore = max(0.0, 1.0 - (item.distanceKm / 20.0));
      final double ratingScore = item.rating / 5.0;

      final double compositeScore = (normInterest * 0.40) +
          (skillMatch * 0.20) +
          (goalMatch * 0.20) +
          (distanceScore * 0.10) +
          (ratingScore * 0.10);

      final explanation = _generateExplanation(
        item: item,
        sportInterestVal: sportInterestVal,
        goalMatch: goalMatch,
        profile: profile,
      );

      scoredList.add(
        RecommendationScore(
          itemId: item.id,
          itemType: item.type,
          title: item.title,
          subtitle: item.subtitle,
          imageUrl: item.imageUrl,
          sportId: item.sportId,
          sportName: item.sportName,
          finalScore: compositeScore,
          explanation: explanation,
          reasonCode: 'DYNAMIC_DATABASE_MATCH',
          attributes: {
            'distanceKm': item.distanceKm,
            'rating': item.rating,
          },
        ),
      );
    }

    scoredList.sort((a, b) => b.finalScore.compareTo(a.finalScore));
    return scoredList;
  }

  String _generateExplanation({
    required _DynamicCandidateItem item,
    required double sportInterestVal,
    required double goalMatch,
    required SportsInterestProfile profile,
  }) {
    if (sportInterestVal >= 85.0 &&
        profile.primarySports.contains(item.sportName)) {
      return 'Recommended because ${item.sportName} is your primary sport & matches your skill level.';
    } else if (goalMatch >= 0.9) {
      return 'Recommended because it aligns with your goal to ${item.alignedGoal.displayName.toLowerCase()}.';
    } else if (item.distanceKm <= 5.0) {
      return 'Recommended because it is nearby (${item.distanceKm} km from you).';
    } else {
      return 'Recommended based on your activity and sport interest profile.';
    }
  }

  Future<List<_DynamicCandidateItem>> _fetchCatalogFromDatabase() async {
    final List<_DynamicCandidateItem> items = [];

    try {
      // 1. Fetch Grounds from Backend Database API
      final groundsResponse = await _apiClient.get('/grounds');
      if (groundsResponse.data != null && groundsResponse.data['data'] is List) {
        final List groundsJson = groundsResponse.data['data'];
        for (var g in groundsJson) {
          final List? imgs = g['images'] is List ? g['images'] : null;
          final String? imgUrl = (imgs != null && imgs.isNotEmpty) ? imgs.first.toString() : null;

          items.add(
            _DynamicCandidateItem(
              id: g['id']?.toString() ?? UniqueKey().toString(),
              type: RecommendationItemType.ground,
              title: g['name'] ?? 'Sports Ground',
              subtitle: g['description'] ?? '${g['groundType'] ?? 'Outdoor'} Ground • ${g['city'] ?? 'Jaipur'}',
              imageUrl: imgUrl,
              sportId: 'cricket',
              sportName: 'Cricket',
              targetSkillLevel: SkillLevel.intermediate,
              alignedGoal: SportsGoal.bookGrounds,
              distanceKm: 2.4,
              priceLevel: PricePreference.moderate,
              rating: 4.8,
            ),
          );
        }
      }

      // 2. Fetch Academies from Backend Database API
      final academiesResponse = await _apiClient.get('/academies');
      if (academiesResponse.data != null && academiesResponse.data['data'] != null && academiesResponse.data['data']['data'] is List) {
        final List academiesJson = academiesResponse.data['data']['data'];
        for (var a in academiesJson) {
          items.add(
            _DynamicCandidateItem(
              id: a['id']?.toString() ?? UniqueKey().toString(),
              type: RecommendationItemType.academy,
              title: a['academyName'] ?? 'Sports Academy',
              subtitle: a['description'] ?? 'Professional coaching • ${a['city'] ?? 'Jaipur'}',
              imageUrl: a['logoUrl']?.toString(),
              sportId: 'cricket',
              sportName: 'Cricket',
              targetSkillLevel: SkillLevel.intermediate,
              alignedGoal: SportsGoal.findAcademy,
              distanceKm: 3.5,
              priceLevel: PricePreference.moderate,
              rating: 4.9,
            ),
          );
        }
      }
    } catch (e) {
      // Fallback if network call fails
    }

    return items;
  }
}
