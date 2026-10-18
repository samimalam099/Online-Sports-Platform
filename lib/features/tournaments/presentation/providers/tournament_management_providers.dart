import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../data/datasources/tournament_local_data_source.dart';
import '../../domain/entities/fixture.dart';
import '../../domain/entities/standing.dart';
import '../../domain/entities/team_invitation.dart';
import '../../domain/entities/tournament_organizer_profile.dart';
import '../../domain/entities/tournament_review.dart';
import 'tournament_providers.dart';

final tournamentDataSourceProvider = Provider<TournamentLocalDataSource>((ref) {
  return TournamentLocalDataSource();
});

final activePlayerIdProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.id.isNotEmpty == true ? user!.id : 'usr_101';
});

final activeOrganizerIdProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.id.isNotEmpty == true ? user!.id : 'org_1';
});

final teamInvitationsProvider =
    FutureProvider.family<List<TeamInvitation>, String>((ref, playerId) async {
  final dataSource = ref.watch(tournamentDataSourceProvider);
  return dataSource.getTeamInvitations(playerId);
});

final competitionFixturesProvider =
    FutureProvider.family<List<Fixture>, String>((ref, competitionId) async {
  try {
    final remoteDs = ref.watch(tournamentRemoteDataSourceProvider);
    final remoteMatches = await remoteDs.getTournamentFixtures(competitionId);
    if (remoteMatches.isNotEmpty) {
      return remoteMatches.map((m) {
        FixtureStatus status = FixtureStatus.scheduled;
        final st = m.status.name.toLowerCase();
        if (st == 'live' || st == 'ongoing') {
          status = FixtureStatus.live;
        } else if (st == 'completed' || st == 'finished') {
          status = FixtureStatus.completed;
        } else if (st == 'cancelled') {
          status = FixtureStatus.cancelled;
        }
        return Fixture(
          id: m.id,
          competitionId: competitionId,
          round: m.round.name.replaceAll('_', ' ').toUpperCase(),
          homeParticipantId: m.teamAId,
          homeParticipantName: m.teamAName,
          awayParticipantId: m.teamBId,
          awayParticipantName: m.teamBName,
          scheduledAt: DateTime.tryParse('${m.scheduledDate} ${m.startTime}') ??
              DateTime.now(),
          venueId: m.venueId,
          venueName: m.venueName.isNotEmpty ? m.venueName : 'Main Venue',
          status: status,
          matchId: m.id,
        );
      }).toList();
    }
  } catch (_) {}
  final dataSource = ref.watch(tournamentDataSourceProvider);
  return dataSource.getCompetitionFixtures(competitionId);
});

final competitionStandingsProvider =
    FutureProvider.family<List<Standing>, String>((ref, competitionId) async {
  try {
    final remoteDs = ref.watch(tournamentRemoteDataSourceProvider);
    final remoteStandings = await remoteDs.getTournamentStandings(competitionId);
    if (remoteStandings.isNotEmpty) {
      int idx = 1;
      return remoteStandings.map((s) => Standing(
            competitionId: competitionId,
            participantId: s.teamId,
            participantName: s.teamName,
            played: s.played,
            won: s.won,
            drawn: s.drawn,
            lost: s.lost,
            points: s.points,
            scoreFor: 0,
            scoreAgainst: 0,
            difference: s.scoreDifference,
            rank: idx++,
          )).toList();
    }
  } catch (_) {}
  final dataSource = ref.watch(tournamentDataSourceProvider);
  return dataSource.getCompetitionStandings(competitionId);
});

final organizerProfileProvider =
    FutureProvider.family<TournamentOrganizerProfile, String>(
        (ref, organizerId) async {
  try {
    final remoteDs = ref.watch(tournamentRemoteDataSourceProvider);
    final tourn = await remoteDs.getTournamentById(organizerId);
    if (tourn != null) {
      return TournamentOrganizerProfile(
        organizerId: organizerId,
        organizationName: tourn.organizer.name.isNotEmpty ? tourn.organizer.name : tourn.name,
        description: tourn.organizer.description.isNotEmpty ? tourn.organizer.description : tourn.description,
        verificationStatus: tourn.organizer.isVerified ? 'verified' : 'pending',
        contact: '+91 9876543210',
        createdAt: tourn.createdAt,
      );
    }
  } catch (_) {}
  final dataSource = ref.watch(tournamentDataSourceProvider);
  return dataSource.getOrganizerProfile(organizerId);
});

final tournamentReviewsProvider =
    FutureProvider.family<List<TournamentReview>, String>(
        (ref, competitionId) async {
  final dataSource = ref.watch(tournamentDataSourceProvider);
  return dataSource.getTournamentReviews(competitionId);
});

