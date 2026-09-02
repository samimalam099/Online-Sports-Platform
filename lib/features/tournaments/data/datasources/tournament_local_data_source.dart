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
        organizerId: 'org_1',
        name: 'Jaipur Local Cricket Cup',
        description:
            'Annual T20 championship open to registered clubs and independent teams in Jaipur.',
        sportId: 'cricket',
        sportName: 'Cricket',
        level: TournamentLevel.local,
        format: CompetitionFormat.groupKnockout,
        participantType: ParticipantType.team,
        location: 'Sawai Mansingh Stadium Complex',
        city: 'Jaipur',
        state: 'Rajasthan',
        country: 'India',
        latitude: 26.8530,
        longitude: 75.7684,
        venueId: 'venue_1',
        venueName: 'Demo Sports Ground',
        startDate: '2026-08-26',
        endDate: '2026-08-30',
        registrationStart: '2026-08-01',
        registrationEnd: '2026-08-25',
        maxParticipants: 16,
        currentRegisteredTeams: 12,
        entryFee: 1500,
        entryFeeInPaise: 150000,
        currency: 'INR',
        status: TournamentStatus.registrationOpen,
        verificationStatus: TournamentVerificationStatus.verified,
        coverImage:
            'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
        prizePoolText: '₹50,000 Cash Prize + Trophy',
        rulesSummary:
            '1. Standard ICC T20 rules.\n2. White leather ball.\n3. Maximum 15 players per squad.',
        organizer: organizer,
        isOfficialVerified: true,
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
        ],
        createdAt: DateTime(2026, 8, 1),
        updatedAt: DateTime.now(),
      ),
      Tournament(
        id: 'tourn_2',
        organizerId: 'org_1',
        name: 'National Academy Badminton Series',
        description:
            'Inter-academy singles and doubles badminton series for registered academy players.',
        sportId: 'badminton',
        sportName: 'Badminton',
        level: TournamentLevel.academy,
        format: CompetitionFormat.knockout,
        participantType: ParticipantType.individual,
        location: 'Indira Gandhi Sports Complex',
        city: 'New Delhi',
        state: 'Delhi',
        country: 'India',
        latitude: 28.5828,
        longitude: 77.2344,
        venueId: 'venue_2',
        venueName: 'DDA Badminton Hub',
        startDate: '2026-09-01',
        endDate: '2026-09-05',
        registrationStart: '2026-08-05',
        registrationEnd: '2026-08-29',
        maxParticipants: 32,
        currentRegisteredTeams: 24,
        entryFee: 800,
        entryFeeInPaise: 80000,
        currency: 'INR',
        status: TournamentStatus.registrationOpen,
        verificationStatus: TournamentVerificationStatus.verified,
        coverImage:
            'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?w=800',
        prizePoolText: '₹30,000 + Academy Medals',
        rulesSummary: 'BWF 21-point 3-set match format.',
        organizer: organizer,
        isOfficialVerified: true,
        announcements: [],
        createdAt: DateTime(2026, 8, 5),
        updatedAt: DateTime.now(),
      ),
      Tournament(
        id: 'tourn_3',
        organizerId: 'org_1',
        name: 'District Football League 2026',
        description:
            'Official District Association 11-a-side league championship.',
        sportId: 'football',
        sportName: 'Football',
        level: TournamentLevel.district,
        format: CompetitionFormat.league,
        participantType: ParticipantType.team,
        location: 'Jaipur Football Ground',
        city: 'Jaipur',
        state: 'Rajasthan',
        country: 'India',
        latitude: 26.9124,
        longitude: 75.7873,
        venueId: 'venue_3',
        venueName: 'SMS Stadium Turf',
        startDate: '2026-09-10',
        endDate: '2026-09-25',
        registrationStart: '2026-08-10',
        registrationEnd: '2026-09-05',
        maxParticipants: 10,
        currentRegisteredTeams: 8,
        entryFee: 5000,
        entryFeeInPaise: 500000,
        currency: 'INR',
        status: TournamentStatus.registrationOpen,
        verificationStatus: TournamentVerificationStatus.verified,
        coverImage:
            'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=800',
        prizePoolText: '₹1,50,000 District Championship Cup',
        rulesSummary: 'AIFF Official 90-minute rules.',
        organizer: organizer,
        isOfficialVerified: true,
        announcements: [],
        createdAt: DateTime(2026, 8, 10),
        updatedAt: DateTime.now(),
      ),
      Tournament(
        id: 'tourn_4',
        organizerId: 'org_1',
        name: 'Rajasthan State Basketball Championship',
        description: 'State-level championship for verified district teams.',
        sportId: 'basketball',
        sportName: 'Basketball',
        level: TournamentLevel.state,
        format: CompetitionFormat.groupKnockout,
        participantType: ParticipantType.team,
        location: 'Mewar Sports Complex',
        city: 'Udaipur',
        state: 'Rajasthan',
        country: 'India',
        latitude: 24.5854,
        longitude: 73.7125,
        venueId: 'venue_4',
        venueName: 'Mewar Sports Indoor Arena',
        startDate: '2026-10-01',
        endDate: '2026-10-05',
        registrationStart: '2026-08-15',
        registrationEnd: '2026-09-25',
        maxParticipants: 16,
        currentRegisteredTeams: 14,
        entryFee: 4000,
        entryFeeInPaise: 400000,
        currency: 'INR',
        status: TournamentStatus.registrationOpen,
        verificationStatus: TournamentVerificationStatus.verified,
        coverImage:
            'https://images.unsplash.com/photo-1546519638-68e109498ffc?w=800',
        prizePoolText: '₹2,00,000 State Trophy',
        rulesSummary: 'FIBA 4x10 min quarters.',
        organizer: organizer,
        isOfficialVerified: true,
        announcements: [],
        createdAt: DateTime(2026, 8, 15),
        updatedAt: DateTime.now(),
      ),
      Tournament(
        id: 'tourn_5',
        organizerId: 'org_1',
        name: 'All India National Tennis Masters',
        description: 'AITA Ranking National Masters Tennis Tournament.',
        sportId: 'tennis',
        sportName: 'Tennis',
        level: TournamentLevel.national,
        format: CompetitionFormat.knockout,
        participantType: ParticipantType.individual,
        location: 'MSLTA Tennis Complex',
        city: 'Mumbai',
        state: 'Maharashtra',
        country: 'India',
        latitude: 19.0760,
        longitude: 72.8777,
        venueId: 'venue_5',
        venueName: 'MSLTA Tennis Complex',
        startDate: '2026-10-15',
        endDate: '2026-10-20',
        registrationStart: '2026-08-20',
        registrationEnd: '2026-10-05',
        maxParticipants: 64,
        currentRegisteredTeams: 48,
        entryFee: 2500,
        entryFeeInPaise: 250000,
        currency: 'INR',
        status: TournamentStatus.registrationOpen,
        verificationStatus: TournamentVerificationStatus.verified,
        coverImage:
            'https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?w=800',
        prizePoolText: '₹5,00,000 Total Prize Purse',
        rulesSummary: 'ITF rules, 3 Advantage Sets.',
        organizer: organizer,
        isOfficialVerified: true,
        announcements: [],
        createdAt: DateTime(2026, 8, 20),
        updatedAt: DateTime.now(),
      ),
      Tournament(
        id: 'tourn_6',
        organizerId: 'org_1',
        name: 'Rajasthan T20 Super Cup 2026',
        description:
            'Premier T20 Cricket championship with floodlight night matches.',
        sportId: 'cricket',
        sportName: 'Cricket',
        level: TournamentLevel.state,
        format: CompetitionFormat.groupKnockout,
        participantType: ParticipantType.team,
        location: 'SMS Stadium Outer Ground',
        city: 'Jaipur',
        state: 'Rajasthan',
        country: 'India',
        latitude: 26.8920,
        longitude: 75.8050,
        venueId: 'venue_6',
        venueName: 'SMS Stadium Complex',
        startDate: '2026-09-15',
        endDate: '2026-09-28',
        registrationStart: '2026-08-01',
        registrationEnd: '2026-09-10',
        maxParticipants: 16,
        currentRegisteredTeams: 12,
        entryFee: 7500,
        entryFeeInPaise: 750000,
        currency: 'INR',
        status: TournamentStatus.registrationOpen,
        verificationStatus: TournamentVerificationStatus.verified,
        coverImage:
            'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
        prizePoolText: '₹3,50,000 Cash Prize + Trophy',
        rulesSummary: 'BCCI T20 Playing Conditions, White Leather Ball.',
        organizer: organizer,
        isOfficialVerified: true,
        announcements: [],
        createdAt: DateTime(2026, 8, 1),
        updatedAt: DateTime.now(),
      ),
      Tournament(
        id: 'tourn_7',
        organizerId: 'org_1',
        name: 'Jaipur Badminton Open Championship 2026',
        description: 'Open singles and doubles badminton championship.',
        sportId: 'badminton',
        sportName: 'Badminton',
        level: TournamentLevel.district,
        format: CompetitionFormat.knockout,
        participantType: ParticipantType.individual,
        location: 'Sawai Mansingh Badminton Indoor Hall',
        city: 'Jaipur',
        state: 'Rajasthan',
        country: 'India',
        latitude: 26.8920,
        longitude: 75.8050,
        venueId: 'venue_7',
        venueName: 'SMS Indoor Hall',
        startDate: '2026-09-20',
        endDate: '2026-09-22',
        registrationStart: '2026-08-10',
        registrationEnd: '2026-09-15',
        maxParticipants: 32,
        currentRegisteredTeams: 24,
        entryFee: 1500,
        entryFeeInPaise: 150000,
        currency: 'INR',
        status: TournamentStatus.registrationOpen,
        verificationStatus: TournamentVerificationStatus.verified,
        coverImage:
            'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?w=800',
        prizePoolText: '₹1,20,000 Cash & Yonex Gear',
        rulesSummary: 'BWF 21-point 3-set scoring rules.',
        organizer: organizer,
        isOfficialVerified: true,
        announcements: [],
        createdAt: DateTime(2026, 8, 10),
        updatedAt: DateTime.now(),
      ),
      Tournament(
        id: 'tourn_8',
        organizerId: 'org_1',
        name: 'All India Pickleball Masters 2026',
        description: 'National level Pickleball tournament for all categories.',
        sportId: 'pickleball',
        sportName: 'Pickleball',
        level: TournamentLevel.national,
        format: CompetitionFormat.knockout,
        participantType: ParticipantType.individual,
        location: 'Urban Sports Arena',
        city: 'Jaipur',
        state: 'Rajasthan',
        country: 'India',
        latitude: 26.8850,
        longitude: 75.8010,
        venueId: 'venue_8',
        venueName: 'Urban Pickleball Arena',
        startDate: '2026-10-01',
        endDate: '2026-10-04',
        registrationStart: '2026-08-15',
        registrationEnd: '2026-09-25',
        maxParticipants: 48,
        currentRegisteredTeams: 36,
        entryFee: 2000,
        entryFeeInPaise: 200000,
        currency: 'INR',
        status: TournamentStatus.registrationOpen,
        verificationStatus: TournamentVerificationStatus.verified,
        coverImage:
            'https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?w=800',
        prizePoolText: '₹1,50,000 Cash & Trophies',
        rulesSummary: 'USAPA official pickleball rules, 11-point sets.',
        organizer: organizer,
        isOfficialVerified: true,
        announcements: [],
        createdAt: DateTime(2026, 8, 15),
        updatedAt: DateTime.now(),
      ),
    ]);

    // Mock Teams
    _teams.addAll([
      const SportsTeam(
        id: 'team_1',
        name: 'Jaipur Royals CC',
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
            userId: 'usr_101',
            name: 'Rahul Sharma',
            avatar: '👤',
            sportId: 'cricket',
            position: 'Captain / All-Rounder',
            skillLevel: 'State Level',
            experienceYears: 6,
            age: 26,
            phone: '+91 98290 12345',
            email: 'rahul.sharma@sports.org',
            jerseyNumber: 18,
          ),
          SportsPlayerProfile(
            userId: 'usr_102',
            name: 'Virat Meena',
            avatar: '👤',
            sportId: 'cricket',
            position: 'Opening Batsman',
            skillLevel: 'Advanced',
            experienceYears: 4,
            age: 23,
            phone: '+91 98290 67890',
            email: 'virat.m@sports.org',
            jerseyNumber: 7,
          ),
          SportsPlayerProfile(
            userId: 'usr_103',
            name: 'Suresh Kumar',
            avatar: '👤',
            sportId: 'cricket',
            position: 'Fast Bowler',
            skillLevel: 'Advanced',
            experienceYears: 5,
            age: 25,
            phone: '+91 98290 11223',
            email: 'suresh.k@sports.org',
            jerseyNumber: 99,
          ),
          SportsPlayerProfile(
            userId: 'usr_104',
            name: 'Anish Verma',
            avatar: '👤',
            sportId: 'cricket',
            position: 'Wicket Keeper',
            skillLevel: 'Intermediate',
            experienceYears: 3,
            age: 21,
            phone: '+91 98290 44556',
            email: 'anish.v@sports.org',
            jerseyNumber: 1,
          ),
        ],
      ),
      const SportsTeam(
        id: 'team_2',
        name: 'Pink City Strikers',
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
            userId: 'usr_201',
            name: 'Karan Patel',
            avatar: '👤',
            sportId: 'cricket',
            position: 'Captain / Right-Arm Off-Spinner',
            skillLevel: 'State Level',
            experienceYears: 7,
            age: 28,
            phone: '+91 94140 98765',
            email: 'karan.patel@sports.org',
            jerseyNumber: 45,
          ),
          SportsPlayerProfile(
            userId: 'usr_202',
            name: 'Manish Rawat',
            avatar: '👤',
            sportId: 'cricket',
            position: 'Middle Order Batter',
            skillLevel: 'Advanced',
            experienceYears: 4,
            age: 24,
            phone: '+91 94140 54321',
            email: 'manish.r@sports.org',
            jerseyNumber: 12,
          ),
          SportsPlayerProfile(
            userId: 'usr_203',
            name: 'Praveen Shekhawat',
            avatar: '👤',
            sportId: 'cricket',
            position: 'Left-Arm Medium Pacer',
            skillLevel: 'Advanced',
            experienceYears: 5,
            age: 26,
            phone: '+91 94140 11223',
            email: 'praveen.s@sports.org',
            jerseyNumber: 23,
          ),
        ],
      ),
    ]);

    // Mock Reschedule Requests
    _rescheduleRequests.add(
      const RescheduleRequest(
        id: 'rr_1',
        matchId: 'match_101',
        oldTime: '2026-08-27 10:00 AM',
        newTime: '2026-08-27 02:00 PM',
        reason: 'Heavy monsoon morning rain forecast',
        requestedBy: 'Captain Rahul Sharma',
        status: 'pending',
      ),
    );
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
      teamName: teamId != null ? getTeamById(teamId)?.name : null,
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
