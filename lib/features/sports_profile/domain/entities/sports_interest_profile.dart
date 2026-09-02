import 'location_preference.dart';
import 'preferred_days.dart';
import 'preferred_playing_time.dart';
import 'price_preference.dart';
import 'skill_level.dart';
import 'sport_interest.dart';
import 'sports_goal.dart';

class SportsInterestProfile {
  final String id;
  final String userId;
  final List<String> primarySports;
  final List<String> secondarySports;
  final Map<String, SkillLevel> skillLevels;
  final List<SportInterest> sportInterests;
  final List<String> preferredActivities;
  final List<String> preferredGameTypes;
  final List<PreferredPlayingTime> preferredPlayingTimes;
  final List<PreferredDay> preferredDays;
  final LocationPreference locationPreference;
  final PricePreference pricePreference;
  final List<SportsGoal> goals;
  final bool academyInterest;
  final bool coachInterest;
  final bool groundBookingInterest;
  final bool tournamentInterest;
  final bool marketplaceInterest;
  final bool videoAnalysisInterest;
  final bool aiAssistantInterest;
  final DateTime lastUpdatedAt;

  const SportsInterestProfile({
    required this.id,
    required this.userId,
    required this.primarySports,
    required this.secondarySports,
    required this.skillLevels,
    required this.sportInterests,
    required this.preferredActivities,
    required this.preferredGameTypes,
    required this.preferredPlayingTimes,
    required this.preferredDays,
    required this.locationPreference,
    required this.pricePreference,
    required this.goals,
    this.academyInterest = true,
    this.coachInterest = true,
    this.groundBookingInterest = true,
    this.tournamentInterest = true,
    this.marketplaceInterest = true,
    this.videoAnalysisInterest = true,
    this.aiAssistantInterest = true,
    required this.lastUpdatedAt,
  });

  SportsInterestProfile copyWith({
    String? id,
    String? userId,
    List<String>? primarySports,
    List<String>? secondarySports,
    Map<String, SkillLevel>? skillLevels,
    List<SportInterest>? sportInterests,
    List<String>? preferredActivities,
    List<String>? preferredGameTypes,
    List<PreferredPlayingTime>? preferredPlayingTimes,
    List<PreferredDay>? preferredDays,
    LocationPreference? locationPreference,
    PricePreference? pricePreference,
    List<SportsGoal>? goals,
    bool? academyInterest,
    bool? coachInterest,
    bool? groundBookingInterest,
    bool? tournamentInterest,
    bool? marketplaceInterest,
    bool? videoAnalysisInterest,
    bool? aiAssistantInterest,
    DateTime? lastUpdatedAt,
  }) {
    return SportsInterestProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      primarySports: primarySports ?? this.primarySports,
      secondarySports: secondarySports ?? this.secondarySports,
      skillLevels: skillLevels ?? this.skillLevels,
      sportInterests: sportInterests ?? this.sportInterests,
      preferredActivities: preferredActivities ?? this.preferredActivities,
      preferredGameTypes: preferredGameTypes ?? this.preferredGameTypes,
      preferredPlayingTimes:
          preferredPlayingTimes ?? this.preferredPlayingTimes,
      preferredDays: preferredDays ?? this.preferredDays,
      locationPreference: locationPreference ?? this.locationPreference,
      pricePreference: pricePreference ?? this.pricePreference,
      goals: goals ?? this.goals,
      academyInterest: academyInterest ?? this.academyInterest,
      coachInterest: coachInterest ?? this.coachInterest,
      groundBookingInterest:
          groundBookingInterest ?? this.groundBookingInterest,
      tournamentInterest: tournamentInterest ?? this.tournamentInterest,
      marketplaceInterest: marketplaceInterest ?? this.marketplaceInterest,
      videoAnalysisInterest:
          videoAnalysisInterest ?? this.videoAnalysisInterest,
      aiAssistantInterest: aiAssistantInterest ?? this.aiAssistantInterest,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    );
  }
}
