import 'coach_enums.dart';

class CoachFilter {
  final String? searchQuery;
  final String? sportId;
  final int? minExperienceYears;
  final double? maxDistanceKm;
  final double? minPrice;
  final double? maxPrice;
  final double? minRating;
  final bool onlyVerified;
  final List<CoachingType> selectedCoachingTypes;
  final List<SkillLevel> selectedSkillLevels;
  final List<String> selectedLanguages;
  final String? city;

  const CoachFilter({
    this.searchQuery,
    this.sportId,
    this.minExperienceYears,
    this.maxDistanceKm,
    this.minPrice,
    this.maxPrice,
    this.minRating,
    this.onlyVerified = false,
    this.selectedCoachingTypes = const [],
    this.selectedSkillLevels = const [],
    this.selectedLanguages = const [],
    this.city,
  });

  CoachFilter copyWith({
    String? searchQuery,
    String? sportId,
    int? minExperienceYears,
    double? maxDistanceKm,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    bool? onlyVerified,
    List<CoachingType>? selectedCoachingTypes,
    List<SkillLevel>? selectedSkillLevels,
    List<String>? selectedLanguages,
    String? city,
  }) {
    return CoachFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      sportId: sportId ?? this.sportId,
      minExperienceYears: minExperienceYears ?? this.minExperienceYears,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minRating: minRating ?? this.minRating,
      onlyVerified: onlyVerified ?? this.onlyVerified,
      selectedCoachingTypes:
          selectedCoachingTypes ?? this.selectedCoachingTypes,
      selectedSkillLevels: selectedSkillLevels ?? this.selectedSkillLevels,
      selectedLanguages: selectedLanguages ?? this.selectedLanguages,
      city: city ?? this.city,
    );
  }
}
