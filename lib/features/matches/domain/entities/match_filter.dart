import 'match_enums.dart';

class MatchFilter {
  final String? searchQuery;
  final String? sportId;
  final MatchType? matchType;
  final MatchStatus? status;
  final String? tournamentId;
  final double? maxDistanceKm;
  final MatchFilterScope scope;

  const MatchFilter({
    this.searchQuery,
    this.sportId,
    this.matchType,
    this.status,
    this.tournamentId,
    this.maxDistanceKm,
    this.scope = MatchFilterScope.nearby,
  });

  MatchFilter copyWith({
    String? searchQuery,
    String? sportId,
    MatchType? matchType,
    MatchStatus? status,
    bool clearStatus = false,
    String? tournamentId,
    double? maxDistanceKm,
    MatchFilterScope? scope,
  }) {
    return MatchFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      sportId: sportId ?? this.sportId,
      matchType: matchType ?? this.matchType,
      status: clearStatus ? null : (status ?? this.status),
      tournamentId: tournamentId ?? this.tournamentId,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      scope: scope ?? this.scope,
    );
  }
}
