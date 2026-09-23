import '../../domain/entities/fixture.dart';
import '../../domain/entities/fixture_generator.dart';
import '../../domain/entities/match_official_assignment.dart';
import '../../domain/entities/match_score.dart';
import '../../domain/entities/points_table.dart';
import '../../domain/entities/reschedule_request.dart';
import '../../domain/entities/sports_player_profile.dart';
import '../../domain/entities/sports_team.dart';
import '../../domain/entities/standing.dart';
import '../../domain/entities/team_invitation.dart';
import '../../domain/entities/tournament.dart';
import '../../domain/entities/tournament_announcement.dart';
import '../../domain/entities/tournament_enums.dart';
import '../../domain/entities/tournament_organizer.dart';
import '../../domain/entities/tournament_organizer_profile.dart';
import '../../domain/entities/tournament_registration.dart';
import '../../domain/entities/tournament_review.dart';
import '../../domain/entities/tournament_standing.dart';
import '../../domain/entities/tournament_stats_and_leaderboard.dart';

class TournamentLocalDataSource {
  final List<Tournament> _tournaments = [];
  final List<SportsTeam> _teams = [];
  final Map<String, List<TournamentStanding>> _standings = {};
  final List<TournamentRegistration> _registrations = [];
  final Set<String> _followedTournamentIds = {};
  final List<TeamInvitation> _invitations = [];
  final List<Fixture> _fixtures = [];
  final Map<String, MatchScore> _scores = {};
  final List<MatchOfficialAssignment> _officialAssignments = [];
  final List<RescheduleRequest> _rescheduleRequests = [];

  TournamentLocalDataSource() {
    _initDemoTournaments();
  }

  void _initDemoTournaments() {
    // Empty clean production state
  }

  List<Tournament> getTournaments({
    TournamentLevel? level,
    ParticipantType? participantType,
  }) {
    var result = List<Tournament>.from(_tournaments);
    if (level != null) {
      result = result.where((t) => t.level == level).toList();
    }
    if (participantType != null) {
      result =
          result.where((t) => t.participantType == participantType).toList();
    }
    return result;
  }

  Tournament? getTournamentById(String id) {
    try {
      return _tournaments.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  Tournament createTournament(Tournament tournament) {
    _tournaments.insert(0, tournament);
    return tournament;
  }

  List<TournamentStanding> getTournamentStandings(String tournamentId) {
    return _standings[tournamentId] ??
        [
          const TournamentStanding(
            id: 'st_1',
            tournamentId: 'tourn_1',
            teamId: 'team_1',
            teamName: 'Jaipur Royals CC',
            teamLogo: '🏏',
            played: 3,
            won: 3,
            lost: 0,
            drawn: 0,
            points: 6,
            scoreDifference: 45,
            netRunRate: 1.45,
          ),
          const TournamentStanding(
            id: 'st_2',
            tournamentId: 'tourn_1',
            teamId: 'team_2',
            teamName: 'Pink City Strikers',
            teamLogo: '⚡',
            played: 3,
            won: 2,
            lost: 1,
            drawn: 0,
            points: 4,
            scoreDifference: 12,
            netRunRate: 0.32,
          ),
        ];
  }

  PointsTable getPointsTable(String tournamentId) {
    return PointsTable(
      tournamentId: tournamentId,
      groupName: 'Group A',
      entries: const [
        PointsTableEntry(
          rank: 1,
          participantId: 'team_1',
          participantName: 'Jaipur Royals CC',
          participantLogo: '🏏',
          played: 3,
          won: 3,
          lost: 0,
          drawn: 0,
          points: 6,
          netRunRate: 1.45,
          recentForm: 'W-W-W',
        ),
        PointsTableEntry(
          rank: 2,
          participantId: 'team_2',
          participantName: 'Pink City Strikers',
          participantLogo: '⚡',
          played: 3,
          won: 2,
          lost: 1,
          drawn: 0,
          points: 4,
          netRunRate: 0.32,
          recentForm: 'W-L-W',
        ),
      ],
    );
  }

  TournamentLeaderboard getLeaderboard(String tournamentId) {
    return TournamentLeaderboard(
      tournamentId: tournamentId,
      topPlayers: const [
        TournamentPlayerStat(
          id: 'ps_1',
          tournamentId: 'tourn_1',
          playerId: 'user_101',
          playerName: 'Rahul Sharma',
          playerAvatar: 'https://i.pravatar.cc/150?img=11',
          sportId: 'cricket',
          matches: 3,
          wins: 3,
          losses: 0,
          sportMetrics: {'runs': 185, 'wickets': 6},
        ),
        TournamentPlayerStat(
          id: 'ps_2',
          tournamentId: 'tourn_1',
          playerId: 'user_103',
          playerName: 'Karan Patel',
          playerAvatar: 'https://i.pravatar.cc/150?img=12',
          sportId: 'cricket',
          matches: 3,
          wins: 2,
          losses: 1,
          sportMetrics: {'runs': 142, 'wickets': 4},
        ),
      ],
      topTeams: const [
        TournamentTeamStat(
          teamId: 'team_1',
          teamName: 'Jaipur Royals CC',
          teamLogo: '🏏',
          matches: 3,
          wins: 3,
          draws: 0,
          losses: 0,
          points: 6,
          sportMetrics: {'netRunRate': 1.45},
        ),
      ],
    );
  }

  List<TournamentPlayerStat> getPlayerStats(String tournamentId) {
    return getLeaderboard(tournamentId).topPlayers;
  }

  List<RescheduleRequest> getRescheduleRequests(String tournamentId) {
    return List.unmodifiable(_rescheduleRequests);
  }

  RescheduleRequest submitRescheduleRequest(RescheduleRequest request) {
    _rescheduleRequests.add(request);
    return request;
  }

  bool approveRescheduleRequest(String requestId) {
    final idx = _rescheduleRequests.indexWhere((r) => r.id == requestId);
    if (idx != -1) {
      final old = _rescheduleRequests[idx];
      _rescheduleRequests[idx] = RescheduleRequest(
        id: old.id,
        matchId: old.matchId,
        oldTime: old.oldTime,
        newTime: old.newTime,
        reason: old.reason,
        requestedBy: old.requestedBy,
        status: 'approved',
      );
      return true;
    }
    return false;
  }

  MatchScore updateMatchLiveScore({
    required String matchId,
    required String sportId,
    required String homeScoreText,
    required String awayScoreText,
    String statusText = 'Match Live',
    int homePoints = 0,
    int awayPoints = 0,
  }) {
    final score = MatchScore(
      matchId: matchId,
      sportId: sportId,
      homeScoreText: homeScoreText,
      awayScoreText: awayScoreText,
      currentStatusText: statusText,
      homePoints: homePoints,
      awayPoints: awayPoints,
      lastUpdated: DateTime.now(),
    );
    _scores[matchId] = score;
    return score;
  }

  MatchOfficialAssignment assignMatchOfficial(
      MatchOfficialAssignment assignment) {
    _officialAssignments.add(assignment);
    return assignment;
  }

  List<MatchOfficialAssignment> getMatchOfficialsForMatch(String matchId) {
    return _officialAssignments.where((a) => a.matchId == matchId).toList();
  }

  List<SportsTeam> getTournamentTeams(String tournamentId) => _teams;

  SportsTeam? getTeamById(String teamId) {
    try {
      return _teams.firstWhere((t) => t.id == teamId);
    } catch (_) {
      return null;
    }
  }

  List<TournamentAnnouncement> getTournamentAnnouncements(String tournamentId) {
    final tourn = getTournamentById(tournamentId);
    return tourn?.announcements ?? [];
  }

  TournamentRegistration registerTournament({
    required String tournamentId,
    required String userId,
    String? teamId,
    String? teamName,
    required RegistrationType registrationType,
    required String paymentId,
    required int amountInPaise,
    required int platformFeeInPaise,
    required int taxInPaise,
    required int totalAmountInPaise,
  }) {
    final tourn = getTournamentById(tournamentId);

    // Waitlist check if capacity reached
    final isCapacityFull =
        (tourn?.currentRegisteredTeams ?? 0) >= (tourn?.maxParticipants ?? 16);
    final regStatus = isCapacityFull
        ? RegistrationStatus.pending // waitlisted
        : RegistrationStatus.approved;

    final reg = TournamentRegistration(
      id: 'REG-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
      tournamentId: tournamentId,
      tournamentName: tourn?.name ?? 'Tournament',
      userId: userId,
      teamId: teamId,
      teamName: teamName ?? (teamId != null ? getTeamById(teamId)?.name : null),
      registrationType: registrationType,
      status: regStatus,
      paymentId: paymentId,
      amountInPaise: amountInPaise,
      platformFeeInPaise: platformFeeInPaise,
      taxInPaise: taxInPaise,
      totalAmountInPaise: totalAmountInPaise,
      createdAt: DateTime.now(),
    );
    _registrations.add(reg);
    return reg;
  }

  List<TournamentRegistration> getMyRegistrations(String userId) {
    if (userId.isEmpty || userId == 'current_user_id') {
      return _registrations;
    }
    return _registrations.where((r) => r.userId == userId || r.userId == 'current_user_id').toList();
  }

  bool followTournament(String userId, String tournamentId) {
    _followedTournamentIds.add(tournamentId);
    return true;
  }

  bool unfollowTournament(String userId, String tournamentId) {
    _followedTournamentIds.remove(tournamentId);
    return true;
  }

  bool isTournamentFollowed(String userId, String tournamentId) {
    return _followedTournamentIds.contains(tournamentId);
  }

  List<String> getFollowedTournamentIds(String userId) {
    return _followedTournamentIds.toList();
  }

  // Legacy compatibility methods
  List<TeamInvitation> getTeamInvitations(String playerId) {
    return _invitations.where((i) => i.playerId == playerId).toList();
  }

  List<Fixture> getCompetitionFixtures(String competitionId) {
    if (_fixtures.isEmpty) {
      final generated = FixtureGenerator.generateKnockout(
        competitionId: competitionId,
        participantIds: ['team_101', 'team_102', 'team_103', 'team_104'],
        participantNames: [
          'Jaipur Royals CC',
          'Pink City Strikers',
          'Marwar Warriors',
          'Udaipur Titans'
        ],
        venueId: 'venue_101',
        venueName: 'Sawai Mansingh Stadium',
        startDate: DateTime.now().add(const Duration(days: 2)),
      );
      _fixtures.addAll(generated);
    }
    return _fixtures.where((f) => f.competitionId == competitionId).toList();
  }

  MatchScore updateMatchScore({
    required String matchId,
    required String sportId,
    required String homeScore,
    required String awayScore,
    required String officialId,
  }) {
    final score = MatchScore(
      matchId: matchId,
      sportId: sportId,
      homeScoreText: homeScore,
      awayScoreText: awayScore,
      lastUpdated: DateTime.now(),
    );
    _scores[matchId] = score;
    return score;
  }

  List<Standing> getCompetitionStandings(String competitionId) {
    return [
      Standing(
        competitionId: competitionId,
        participantId: 'team_101',
        participantName: 'Jaipur Royals CC',
        played: 3,
        won: 3,
        drawn: 0,
        lost: 0,
        points: 9,
        scoreFor: 520,
        scoreAgainst: 410,
        difference: 110,
        rank: 1,
      ),
      Standing(
        competitionId: competitionId,
        participantId: 'team_102',
        participantName: 'Pink City Strikers',
        played: 3,
        won: 2,
        drawn: 0,
        lost: 1,
        points: 6,
        scoreFor: 480,
        scoreAgainst: 450,
        difference: 30,
        rank: 2,
      ),
    ];
  }

  TournamentOrganizerProfile getOrganizerProfile(String organizerId) {
    return TournamentOrganizerProfile(
      organizerId: organizerId,
      organizationName: 'Rajasthan Sports Association',
      description:
          'Premier regional organizer for grassroots & professional sports',
      verificationStatus: 'verified',
      contact: 'contact@rajasthansports.org',
      createdAt: DateTime.now().subtract(const Duration(days: 730)),
    );
  }

  List<TournamentReview> getTournamentReviews(String competitionId) {
    return [
      TournamentReview(
        id: 'rev_t1',
        competitionId: competitionId,
        userId: 'usr_101',
        userName: 'Vikram Singh',
        rating: 5.0,
        comment: 'Great organization and prompt fixture schedules!',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        isVerifiedParticipant: true,
      ),
    ];
  }
}
