import '../../../academies/domain/repositories/academy_repository.dart';
import '../../../coaches/domain/repositories/coach_repository.dart';
import '../../../grounds/domain/entities/ground_enums.dart';
import '../../../grounds/domain/repositories/venue_repository.dart';
import '../../../matches/domain/repositories/match_repository.dart';
import '../../../tournaments/domain/repositories/tournament_repository.dart';
import '../../domain/entities/ai_enums.dart';
import '../../domain/entities/ai_message.dart';
import '../../domain/repositories/recommendation_repository.dart';

class RecommendationRepositoryImpl implements RecommendationRepository {
  final AcademyRepository _academyRepository;
  final VenueRepository _venueRepository;
  final CoachRepository _coachRepository;
  final MatchRepository _matchRepository;
  final TournamentRepository _tournamentRepository;

  RecommendationRepositoryImpl({
    required AcademyRepository academyRepository,
    required VenueRepository venueRepository,
    required CoachRepository coachRepository,
    required MatchRepository matchRepository,
    required TournamentRepository tournamentRepository,
  })  : _academyRepository = academyRepository,
        _venueRepository = venueRepository,
        _coachRepository = coachRepository,
        _matchRepository = matchRepository,
        _tournamentRepository = tournamentRepository;

  @override
  Future<List<AiSearchResult>> getRecommendations({
    required String query,
    String? sport,
    String? location,
    double? maxPrice,
    double? maxDistanceKm,
    int limit = 5,
  }) async {
    final lower = query.toLowerCase();
    final results = <AiSearchResult>[];

    if (lower.contains('academy') || lower.contains('academies')) {
      final res = await _academyRepository.getAcademies();
      final academies = res.dataOrNull ?? [];
      for (final a in academies) {
        if (sport != null &&
            !a.sports.map((s) => s.toLowerCase()).contains(sport)) continue;
        results.add(AiSearchResult(
          type: AiSearchResultType.academy,
          id: a.id,
          title: a.name,
          subtitle: '${a.city} • Rating: ${a.rating}',
          imageUrl: a.coverImage,
          priceText: '₹${a.startingPrice.toStringAsFixed(0)}/mo',
          ratingText: '⭐ ${a.rating}',
          rawEntity: {'id': a.id, 'name': a.name},
        ));
      }
    } else if (lower.contains('court') ||
        lower.contains('ground') ||
        lower.contains('venue')) {
      final venues = await _venueRepository.getVenues();
      for (final v in venues) {
        if (sport != null &&
            !v.sports.map((s) => s.toLowerCase()).contains(sport)) continue;
        final isIndoor = v.indoorOutdoor == IndoorOutdoorType.indoor;
        results.add(AiSearchResult(
          type: AiSearchResultType.venue,
          id: v.id,
          title: v.name,
          subtitle:
              '${v.city} • ${isIndoor ? "Indoor" : "Outdoor"} • Rating: ${v.rating}',
          imageUrl: v.coverImage,
          priceText: '₹${(v.startingPriceInPaise / 100).toStringAsFixed(0)}/hr',
          ratingText: '⭐ ${v.rating}',
          rawEntity: {'id': v.id, 'name': v.name},
        ));
      }
    } else if (lower.contains('coach') || lower.contains('trainer')) {
      final coaches = await _coachRepository.getCoaches();
      for (final c in coaches) {
        if (sport != null &&
            !c.sports.map((s) => s.toLowerCase()).contains(sport)) continue;
        results.add(AiSearchResult(
          type: AiSearchResultType.coach,
          id: c.id,
          title: c.name,
          subtitle: '${c.experienceYears} Yrs Exp • Rating: ${c.rating}',
          imageUrl: c.profileImage,
          priceText:
              '₹${(c.startingPriceInPaise / 100).toStringAsFixed(0)}/session',
          ratingText: '⭐ ${c.rating}',
          rawEntity: {'id': c.id, 'name': c.name},
        ));
      }
    } else if (lower.contains('tournament') || lower.contains('cup')) {
      final tournaments = await _tournamentRepository.getTournaments();
      for (final t in tournaments) {
        if (sport != null && t.sportId != sport) continue;
        results.add(AiSearchResult(
          type: AiSearchResultType.tournament,
          id: t.id,
          title: t.name,
          subtitle: '${t.sportName} • ${t.city} • Prize: ${t.prizePoolText}',
          imageUrl: t.coverImage,
          priceText: 'Entry: ₹${(t.entryFeeInPaise / 100).toStringAsFixed(0)}',
          ratingText: t.organizer.isVerified ? '✓ Verified' : null,
          rawEntity: {'id': t.id, 'name': t.name, 'sportId': t.sportId},
        ));
      }
    } else if (lower.contains('match')) {
      final matches = await _matchRepository.getMatches();
      for (final m in matches) {
        if (sport != null && m.sportId != sport) continue;
        results.add(AiSearchResult(
          type: AiSearchResultType.match,
          id: m.id,
          title: '${m.teamAName} vs ${m.teamBName}',
          subtitle: '${m.sportName} • ${m.venueName} • ${m.scheduledDate}',
          priceText: m.status.label,
          ratingText: m.tournamentName,
          rawEntity: {'id': m.id, 'sportId': m.sportId},
        ));
      }
    }

    return results.take(limit).toList();
  }
}
