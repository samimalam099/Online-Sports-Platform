import 'tournament_enums.dart';

class TournamentFilter {
  final String? searchQuery;
  final String? sportId;
  final TournamentStatus? status;
  final TournamentType? tournamentType;
  final RegistrationType? registrationType;
  final double? maxDistanceKm;
  final String? city;
  final bool onlyVerifiedOrganizer;

  const TournamentFilter({
    this.searchQuery,
    this.sportId,
    this.status,
    this.tournamentType,
    this.registrationType,
    this.maxDistanceKm,
    this.city,
    this.onlyVerifiedOrganizer = false,
  });

  TournamentFilter copyWith({
    String? searchQuery,
    String? sportId,
    TournamentStatus? status,
    TournamentType? tournamentType,
    RegistrationType? registrationType,
    double? maxDistanceKm,
    String? city,
    bool? onlyVerifiedOrganizer,
  }) {
    return TournamentFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      sportId: sportId ?? this.sportId,
      status: status ?? this.status,
      tournamentType: tournamentType ?? this.tournamentType,
      registrationType: registrationType ?? this.registrationType,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      city: city ?? this.city,
      onlyVerifiedOrganizer:
          onlyVerifiedOrganizer ?? this.onlyVerifiedOrganizer,
    );
  }
}
