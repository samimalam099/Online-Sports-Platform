import '../../domain/entities/competition.dart';
import '../../domain/entities/fixture.dart';
import '../../domain/entities/fixture_generator.dart';
import '../../domain/entities/match_official.dart';
import '../../domain/entities/match_score.dart';
import '../../domain/entities/sport_competition_config.dart';
import '../../domain/entities/sports_player_profile.dart';
import '../../domain/entities/sports_team.dart';
import '../../domain/entities/standing.dart';
import '../../domain/entities/team_invitation.dart';
import '../../domain/entities/team_member.dart';
import '../../domain/entities/tournament.dart';
import '../../domain/entities/tournament_announcement.dart';
import '../../domain/entities/tournament_enums.dart';
import '../../domain/entities/tournament_organizer.dart';
import '../../domain/entities/tournament_organizer_profile.dart';
import '../../domain/entities/tournament_profile.dart';
import '../../domain/entities/tournament_registration.dart';
import '../../domain/entities/tournament_review.dart';
import '../../domain/entities/tournament_standing.dart';

class TournamentLocalDataSource {
  final List<Tournament> _tournaments = [];
  final List<SportsTeam> _teams = [];
  final Map<String, List<TournamentStanding>> _standings = {};
  final Map<String, List<TournamentAnnouncement>> _announcements = {};
  final List<TournamentRegistration> _registrations = [];
  final Set<String> _followedTournamentIds = {};
  final List<TeamInvitation> _invitations = [];
  final List<Fixture> _fixtures = [];
  final Map<String, MatchScore> _scores = {};
  final List<MatchOfficial> _officials = [];

  TournamentLocalDataSource() {
    _initDemoTournaments();
  }

  void _initDemoTournaments() {
    // Demo Organizer
    const organizer = TournamentOrganizer(
      id: 'org_1',
      name: 'Rajasthan Sports Association',
      logo: '🏆',
      description:
          'Premier regional organizer for grassroots & professional sports in Rajasthan.',
      isVerified: true,
      rating: 4.9,
      tournamentsOrganized: 28,
    );

    _tournaments.addAll([
      Tournament(
        id: 'tourn_1',
        name: 'Jaipur Local Cricket Cup',
        sportId: 'cricket',
        sportName: 'Cricket',
        coverImage:
            'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
        description:
            'Annual T20 championship open to registered clubs and independent teams in Jaipur.',
        city: 'Jaipur',
        state: 'Rajasthan',
        country: 'India',
        latitude: 26.8530,
        longitude: 75.7684,
        startDate: '2026-08-26',
        endDate: '2026-08-30',
        registrationDeadline: '2026-08-25',
        status: TournamentStatus.registrationOpen,
        tournamentType: TournamentType.groupAndKnockout,
        allowedRegistrationType: RegistrationType.team,
        maxTeams: 16,
        currentRegisteredTeams: 12,
        entryFeeInPaise: 150000, // ₹1,500
        prizePoolText: '₹50,000 Cash Prize + Trophy',
        rulesSummary:
            '1. Standard ICC T20 rules.\n2. White leather ball.\n3. Maximum 15 players per squad.',
        organizer: organizer,
        venueId: 'venue_1',
        venueName: 'Demo Sports Ground',
        announcements: [
          TournamentAnnouncement(
            id: 'ann_1',
            tournamentId: 'tourn_1',
            title: 'Fixture Schedule Announced',
            message:
                'All Group Stage matches will begin on 26th Aug at 8:00 AM sharp.',
            createdAt: DateTime(2026, 8, 20),
            priority: 'info',
          ),
          TournamentAnnouncement(
            id: 'ann_2',
            tournamentId: 'tourn_1',
            title: 'Captain Meeting Reminder',
            message:
                'Mandatory pre-tournament briefing at Demo Sports Complex Club House on Aug 25, 6 PM.',
            createdAt: DateTime(2026, 8, 22),
            priority: 'warning',
          ),
        ],
        createdAt: DateTime(2026, 8, 1),
        updatedAt: DateTime.now(),
      ),
      Tournament(
        id: 'tourn_2',
        name: 'Capital Football Trophy',
        sportId: 'football',
        sportName: 'Football',
        coverImage:
            'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=800',
        description:
            '7-a-side knock-out football tournament for amateur clubs across NCR.',
        city: 'New Delhi',
        state: 'Delhi',
        country: 'India',
        latitude: 28.5828,
        longitude: 77.2344,
        startDate: '2026-09-01',
        endDate: '2026-09-05',
        registrationDeadline: '2026-08-29',
        status: TournamentStatus.registrationOpen,
        tournamentType: TournamentType.knockout,
        allowedRegistrationType: RegistrationType.team,
        maxTeams: 32,
        currentRegisteredTeams: 24,
        entryFeeInPaise: 200000, // ₹2,000
        prizePoolText: '₹75,000 Winner Trophy',
        rulesSummary: '7-a-side, 20-min halves, rolling substitutions allowed.',
        organizer: organizer,
        venueId: 'venue_2',
        venueName: 'JLN Sports Complex',
        announcements: [],
        createdAt: DateTime(2026, 8, 5),
        updatedAt: DateTime.now(),
      ),
      Tournament(
        id: 'tourn_3',
        name: 'All India Badminton Championship',
        sportId: 'badminton',
        sportName: 'Badminton',
        coverImage:
            'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?w=800',
        description: 'Open singles and doubles badminton championship.',
        city: 'New Delhi',
        state: 'Delhi',
        country: 'India',
        latitude: 28.6271,
        longitude: 77.2472,
        startDate: '2026-08-24',
        endDate: '2026-08-25',
        registrationDeadline: '2026-08-22',
        status: TournamentStatus.completed,
        tournamentType: TournamentType.knockout,
        allowedRegistrationType: RegistrationType.individual,
        maxTeams: 64,
        currentRegisteredTeams: 64,
        entryFeeInPaise: 50000, // ₹500
        prizePoolText: '₹25,000 Prize Pool',
        rulesSummary: 'BWF scoring format (Best of 3 sets, 21 points).',
        organizer: organizer,
        venueId: 'venue_3',
        venueName: 'Indira Gandhi Indoor Stadium',
        announcements: [],
        createdAt: DateTime(2026, 8, 10),
        updatedAt: DateTime.now(),
      ),
    ]);

    // Demo Teams
    _teams.addAll([
      const SportsTeam(
        id: 'team_1',
        name: 'Demo Warriors',
        logo: '🏏',
        sportId: 'cricket',
        sportName: 'Cricket',
        captainId: 'user_101',
        captainName: 'Rahul Sharma',
        city: 'Jaipur',
        state: 'Rajasthan',
        rating: 4.8,
        isVerified: true,
        players: [
          SportsPlayerProfile(
            userId: 'user_101',
            name: 'Rahul Sharma',
            avatar: 'https://i.pravatar.cc/150?img=11',
            sportId: 'cricket',
            position: 'All-Rounder',
            skillLevel: 'Advanced',
            preferredHand: 'Right-hand bat / Right-arm fast',
            experienceYears: 8,
          ),
          SportsPlayerProfile(
            userId: 'user_102',
            name: 'Aman Verma',
            avatar: 'https://i.pravatar.cc/150?img=33',
            sportId: 'cricket',
            position: 'Wicket-Keeper Batsman',
            skillLevel: 'Advanced',
            preferredHand: 'Right-hand bat',
            experienceYears: 5,
          ),
        ],
      ),
      const SportsTeam(
        id: 'team_2',
        name: 'Demo Strikers',
        logo: '⚡',
        sportId: 'cricket',
        sportName: 'Cricket',
        captainId: 'user_103',
        captainName: 'Karan Patel',
        city: 'Jaipur',
        state: 'Rajasthan',
        rating: 4.6,
        isVerified: true,
        players: [
          SportsPlayerProfile(
            userId: 'user_103',
            name: 'Karan Patel',
            avatar: 'https://i.pravatar.cc/150?img=12',
            sportId: 'cricket',
            position: 'Opening Batsman',
            skillLevel: 'Intermediate',
            preferredHand: 'Left-hand bat',
            experienceYears: 6,
          ),
        ],
      ),
    ]);

    // Demo Standings
    _standings['tourn_1'] = [
      const TournamentStanding(
        id: 'st_1',
        tournamentId: 'tourn_1',
        teamId: 'team_1',
        teamName: 'Demo Warriors',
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
        teamName: 'Demo Strikers',
        teamLogo: '⚡',
        played: 3,
        won: 2,
        lost: 1,
        drawn: 0,
        points: 4,
        scoreDifference: 12,
        netRunRate: 0.32,
      ),
      const TournamentStanding(
        id: 'st_3',
        tournamentId: 'tourn_1',
        teamId: 'team_3',
        teamName: 'Jaipur Super Kings',
        teamLogo: '🦁',
        played: 3,
        won: 1,
        lost: 2,
        drawn: 0,
        points: 2,
        scoreDifference: -15,
        netRunRate: -0.42,
      ),
    ];
  }

  List<Tournament> getTournaments() => List.unmodifiable(_tournaments);

  Tournament? getTournamentById(String id) {
    try {
      return _tournaments.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  List<TournamentStanding> getTournamentStandings(String tournamentId) {
    return _standings[tournamentId] ?? [];
  }

  List<SportsTeam> getTournamentTeams(String tournamentId) {
    return _teams;
  }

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
    required RegistrationType registrationType,
    required String paymentId,
    required int amountInPaise,
    required int platformFeeInPaise,
    required int taxInPaise,
    required int totalAmountInPaise,
  }) {
    final tourn = getTournamentById(tournamentId);
    final reg = TournamentRegistration(
      id: 'REG-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
      tournamentId: tournamentId,
      tournamentName: tourn?.name ?? 'Tournament',
      userId: userId,
      teamId: teamId,
      teamName: teamId != null ? getTeamById(teamId)?.name : null,
      registrationType: registrationType,
      status: RegistrationStatus.approved,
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
    return _registrations.where((r) => r.userId == userId).toList();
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

  // Phase 21 Methods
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
