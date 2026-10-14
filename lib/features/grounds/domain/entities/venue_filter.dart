import 'ground_enums.dart';

class VenueFilter {
  final String searchQuery;
  final String? sportId;
  final List<String> selectedSportIds;
  final String? facilityType;
  final IndoorOutdoorType? indoorOutdoor;
  final double maxDistanceKm;
  final double? minPrice;
  final double? maxPrice;
  final double? minRating;
  final bool onlyVerified;
  final bool onlyAvailable;
  final List<String> selectedFacilities;
  final String? city;

  const VenueFilter({
    this.searchQuery = '',
    this.sportId,
    this.selectedSportIds = const [],
    this.facilityType,
    this.indoorOutdoor,
    this.maxDistanceKm = double.infinity,
    this.minPrice,
    this.maxPrice,
    this.minRating,
    this.onlyVerified = false,
    this.onlyAvailable = false,
    this.selectedFacilities = const [],
    this.city,
  });

  VenueFilter copyWith({
    String? searchQuery,
    String? sportId,
    List<String>? selectedSportIds,
    String? facilityType,
    IndoorOutdoorType? indoorOutdoor,
    double? maxDistanceKm,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    bool? onlyVerified,
    bool? onlyAvailable,
    List<String>? selectedFacilities,
    String? city,
  }) {
    return VenueFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      sportId: sportId ?? this.sportId,
      selectedSportIds: selectedSportIds ?? this.selectedSportIds,
      facilityType: facilityType ?? this.facilityType,
      indoorOutdoor: indoorOutdoor ?? this.indoorOutdoor,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minRating: minRating ?? this.minRating,
      onlyVerified: onlyVerified ?? this.onlyVerified,
      onlyAvailable: onlyAvailable ?? this.onlyAvailable,
      selectedFacilities: selectedFacilities ?? this.selectedFacilities,
      city: city ?? this.city,
    );
  }

  VenueFilter reset() {
    return const VenueFilter();
  }

  bool get hasActiveFilters =>
      searchQuery.isNotEmpty ||
      sportId != null ||
      selectedSportIds.isNotEmpty ||
      facilityType != null ||
      indoorOutdoor != null ||
      maxDistanceKm < 50.0 ||
      minPrice != null ||
      maxPrice != null ||
      minRating != null ||
      onlyVerified ||
      onlyAvailable ||
      selectedFacilities.isNotEmpty ||
      city != null;

  int get activeFilterCount {
    int count = 0;
    if (selectedSportIds.isNotEmpty) count += selectedSportIds.length;
    if (facilityType != null) count++;
    if (indoorOutdoor != null) count++;
    if (minPrice != null || maxPrice != null) count++;
    if (minRating != null) count++;
    if (onlyVerified) count++;
    if (onlyAvailable) count++;
    if (selectedFacilities.isNotEmpty) count += selectedFacilities.length;
    if (city != null) count++;
    return count;
  }
}
