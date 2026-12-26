import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../matches/domain/entities/match_enums.dart';
import '../../../matches/domain/entities/sports_match.dart';
import '../../domain/entities/points_table.dart';
import '../../domain/entities/tournament.dart';
import '../../domain/entities/tournament_enums.dart';
import '../../domain/entities/tournament_organizer.dart';
import '../../domain/entities/tournament_registration.dart';
import '../../domain/entities/tournament_standing.dart';
import '../../domain/entities/tournament_stats_and_leaderboard.dart';
import '../../../sports/presentation/utils/sport_image_resolver.dart';
import '../../../organizer/domain/entities/sport_config.dart';

abstract class TournamentRemoteDataSource {
  Future<List<Tournament>> getTournaments({
    String? sportId,
    String? city,
    String? status,
    String? search,
    String? organizerId,
  });
  Future<Tournament?> getTournamentById(String id);
  Future<Tournament> createTournament(Tournament tournament);
  Future<List<SportsMatch>> getTournamentFixtures(String tournamentId);
  Future<List<TournamentStanding>> getTournamentStandings(String tournamentId);
  Future<PointsTable> getPointsTable(String tournamentId);
  Future<TournamentLeaderboard> getLeaderboard(String tournamentId);
  Future<List<TournamentPlayerStat>> getPlayerStats(String tournamentId);
  Future<TournamentRegistration> registerTournament({
    required String tournamentId,
    required String userId,
    String? teamId,
    required RegistrationType registrationType,
    required String paymentId,
    required int amountInPaise,
    required int platformFeeInPaise,
    required int taxInPaise,
    required int totalAmountInPaise,
  });
  Future<List<TournamentRegistration>> getMyRegistrations({required String userId});
  Future<Map<String, dynamic>> registerCaptainTeam({
    required String tournamentId,
    required String teamName,
    required List<String> playerUserIds,
    String? captainName,
    String? logo,
    String? homeLocation,
    List<Map<String, dynamic>>? rosterDetails,
    String? paymentMethod,
    String? paymentTransactionId,
    double? amountPaid,
  });
  Future<List<Map<String, dynamic>>> getApprovedTeams(String tournamentId);
  Future<List<Map<String, dynamic>>> getOrganizerPendingRegistrations({String? organizerId});
  Future<Map<String, dynamic>> updateRegistrationStatus({
    required String tournamentId,
    required String registrationId,
    required String status,
    String? rejectionReason,
  });
  Future<Map<String, dynamic>> updateTournamentStatus({
    required String tournamentId,
    required String status,
  });
  Future<Map<String, dynamic>> generateFixtures(String tournamentId);
  Future<Map<String, dynamic>> createStandingAdjustment({
    required String tournamentId,
    required String teamId,
    int? pointsAdjustment,
    int? playedAdjustment,
    int? wonAdjustment,
    int? drawnAdjustment,
    int? lostAdjustment,
    int? scoreForAdjustment,
    int? scoreAgainstAdjustment,
    String? reason,
  });
  Future<Map<String, dynamic>> createCustomFixture({
    required String tournamentId,
    required String teamAName,
    required String teamBName,
    String? title,
    String? teamAId,
    String? teamBId,
    String? scheduledAt,
    String? venue,
    String? roundOrGroup,
  });
  Future<Map<String, dynamic>> payEventFee(String registrationId);
  Future<bool> deleteTournament(String tournamentId);
  Future<bool> deleteFixture({
    required String tournamentId,
    required String matchId,
  });
  bool followTournament(String userId, String tournamentId);
  bool unfollowTournament(String userId, String tournamentId);
  bool isTournamentFollowed(String userId, String tournamentId);
  List<String> getFollowedTournamentIds(String userId);
  Future<Map<String, dynamic>> getLiveScorecard(String matchId);
  Future<Map<String, dynamic>> postMatchEvent({
    required String matchId,
    required String eventType,
    int eventValue = 0,
    String? teamId,
    String? playerId,
    String? period,
    Map<String, dynamic>? metadata,
    String? clientEventId,
  });
  Future<Map<String, dynamic>> undoMatchEvent({
    required String matchId,
    required String eventId,
  });
  Future<Map<String, dynamic>> updateActivePlayers({
    required String matchId,
    String? strikerId,
    String? nonStrikerId,
    String? bowlerId,
    String? innings,
    String? battingTeamId,
    String? bowlingTeamId,
  });
  Future<List<Map<String, dynamic>>> getMatchEvents(String matchId);
  Future<Map<String, dynamic>> updateFixture({
    required String tournamentId,
    required String matchId,
    String? teamAId,
    String? teamBId,
    String? scheduledAt,
    String? venue,
    String? status,
    int? roundNumber,
  });
  Future<Map<String, dynamic>> updateMatchScoreAndResult({
    required String matchId,
    required String team1Id,
    required String team1Score,
    required String team2Id,
    required String team2Score,
    String? winnerTeamId,
    String? resultText,
    String? status,
  });
  Future<String> uploadTournamentImage(String filePath);
}

class TournamentRemoteDataSourceImpl implements TournamentRemoteDataSource {
  static const Map<String, String> _sportSlugAliases = <String, String>{
    'tennis-cricket': 'cricket',
    'tennis-ball-cricket': 'cricket',
    'box-cricket': 'cricket',
    'leather-cricket': 'cricket',
    'leather-ball-cricket': 'cricket',
    'futsal': 'football',
    'soccer': 'football',
    'ping-pong': 'table-tennis',
    'billiard': 'snooker',
    'billiards': 'snooker',
    'pool': 'snooker',
    'motor-sport': 'multi-sport',
    'motorsport': 'multi-sport',
    'go-kart': 'multi-sport',
    'karting': 'multi-sport',
    'karate': 'mma',
    'taekwondo': 'mma',
    'judo': 'wrestling',
    'custom-game': 'multi-sport',
  };

  static String _canonicalSportSlug(String raw) {
    final normalized = raw.trim().toLowerCase().replaceAll('_', '-');
    return _sportSlugAliases[normalized] ?? normalized;
  }

  final ApiClient _apiClient;
  final Set<String> _followed = {};

  TournamentRemoteDataSourceImpl(this._apiClient);

  List<dynamic> _unwrapList(dynamic res) {
    if (res == null) return [];
    if (res is List) return res;
    if (res is Map) {
      if (res['data'] is List) return res['data'] as List;
      if (res['data'] is Map && (res['data'] as Map)['data'] is List) {
        return (res['data'] as Map)['data'] as List;
      }
    }
    return [];
  }

  Map<String, dynamic>? _unwrapObject(dynamic res) {
    if (res == null || res is! Map) return null;
    var current = Map<String, dynamic>.from(res);
    while (current.containsKey('data') && current['data'] is Map) {
      current = Map<String, dynamic>.from(current['data'] as Map);
    }
    return current;
  }

  TournamentLevel _mapLevel(String? val) {
    final v = (val ?? '').toUpperCase();
    if (v == 'DISTRICT') return TournamentLevel.district;
    if (v == 'STATE') return TournamentLevel.state;
    if (v == 'NATIONAL') return TournamentLevel.national;
    return TournamentLevel.local;
  }

  CompetitionFormat _mapFormat(String? val) {
    final v = (val ?? '').toUpperCase();
    if (v == 'ROUNDROBIN' || v == 'ROUND_ROBIN') return CompetitionFormat.roundRobin;
    if (v == 'LEAGUE') return CompetitionFormat.league;
    if (v == 'GROUPKNOCKOUT' || v == 'GROUP_KNOCKOUT') return CompetitionFormat.groupKnockout;
    return CompetitionFormat.knockout;
  }

  TournamentStatus _mapStatus(String? val) {
    final v = (val ?? '').toUpperCase().replaceAll(' ', '_').trim();
    if (v == 'REGISTRATION_OPEN' ||
        v == 'OPEN' ||
        v == 'REGISTRATIONS_OPEN' ||
        v == 'UPCOMING') {
      return TournamentStatus.registrationOpen;
    }
    if (v == 'REGISTRATION_CLOSED' || v == 'CLOSED') {
      return TournamentStatus.registrationClosed;
    }
    if (v == 'ONGOING' || v == 'LIVE') return TournamentStatus.ongoing;
    if (v == 'COMPLETED' || v == 'FINISHED') return TournamentStatus.completed;
    if (v == 'CANCELLED') return TournamentStatus.cancelled;
    return TournamentStatus.draft;
  }

  Tournament _mapJsonToTournament(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final name = (json['name'] ?? 'Tournament').toString();
    final desc = (json['description'] ?? '').toString();
    final sport = json['sport'] is Map ? json['sport'] as Map : {};
    final sportName = (sport['name'] ?? 'Cricket').toString();
    final sportId = (sport['slug'] ?? json['sportId'] ?? 'cricket').toString();
    final city = (json['city'] ?? json['locationCity'] ?? '').toString();
    final state = (json['state'] ?? json['locationState'] ?? '').toString();
    final country = (json['country'] ?? 'India').toString();
    final venueName = (json['location'] ?? json['venue'] ?? json['venueName'] ?? '').toString();
    final organizerMap = json['organizer'] is Map ? json['organizer'] as Map : {};

    final organizer = TournamentOrganizer(
      id: (organizerMap['id'] ?? json['organizerId'] ?? 'org_1').toString(),
      name: (organizerMap['name'] ?? (organizerMap['firstName'] != null
          ? '${organizerMap['firstName']} ${organizerMap['lastName'] ?? ''}'.trim()
          : 'Official Organizer')).toString(),
      logo: '🏆',
      description: 'Verified Sports Organizer',
      isVerified: true,
      rating: 4.8,
      tournamentsOrganized: 10,
    );

    final sDate = json['startDate']?.toString();
    final eDate = json['endDate']?.toString();
    final startDateStr = sDate != null ? sDate.split('T').first : '2026-09-14';
    final endDateStr = eDate != null ? eDate.split('T').first : '2026-09-20';

    final entryFee = (json['entryFee'] as num?)?.toInt() ?? 500;

    final rawImg = (json['logo'] ?? json['banner'] ?? json['coverImage'] ?? json['imageUrl'] ?? '').toString().trim();
    final String resolvedCoverImage;
    if (rawImg.isNotEmpty) {
      resolvedCoverImage = rawImg;
    } else {
      resolvedCoverImage = SportImageResolver.getSportImageUrl(sportName);
    }

    final registrationsRaw = json['registrations'];
    int computedRegs = 0;
    if (registrationsRaw is List) {
      computedRegs = registrationsRaw.where((r) {
        if (r is Map) {
          final s = (r['status'] ?? '').toString().toUpperCase();
          return s != 'REJECTED' && s != 'CANCELLED';
        }
        return true;
      }).length;
    }
    int? currentFromApi = (json['currentTeams'] as num?)?.toInt() ??
        (json['registeredTeamsCount'] as num?)?.toInt() ??
        (json['teamsCount'] as num?)?.toInt();
    if (currentFromApi == null || (currentFromApi == 0 && computedRegs > 0)) {
      currentFromApi = computedRegs;
    }
    final int currentTeamsCount = currentFromApi;

    // Extract optional prize pool & rules encoded in description (no dedicated DB columns).
    final rawPrizePool = (json['prizePool'] ?? '').toString().trim();
    final prizeMatch = RegExp(r'^Prize Pool:\s*(.+)$', multiLine: true).firstMatch(desc);
    final prizePoolText = rawPrizePool.isNotEmpty
        ? rawPrizePool
        : (prizeMatch?.group(1)?.trim() ?? '');
    var cleanDesc = prizeMatch != null
        ? desc.replaceFirst(prizeMatch.group(0)!, '').trim()
        : desc;

    final rulesBlockMatch = RegExp(r'^Rules:\r?\n([\s\S]*)$', multiLine: true).firstMatch(cleanDesc);
    final descRules = rulesBlockMatch?.group(1)?.trim() ?? '';
    if (rulesBlockMatch != null) {
      cleanDesc = cleanDesc.replaceFirst(rulesBlockMatch.group(0)!, '').trim();
    }

    final rawApiRules = (json['rules'] ??
            json['rulesSummary'] ??
            json['rulesAndRegulations'] ??
            json['termsAndConditions'] ??
            '')
        .toString()
        .trim();
    final String resolvedRules;
    if (rawApiRules.isNotEmpty) {
      resolvedRules = rawApiRules;
    } else if (descRules.isNotEmpty) {
      resolvedRules = descRules;
    } else {
      final normSlug = sportName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
      final cfg = SportConfigRegistry.allSports.firstWhere(
        (s) =>
            s.id.toLowerCase() == sportId.toLowerCase() ||
            s.id.toLowerCase() == normSlug ||
            s.name.toLowerCase() == sportName.toLowerCase(),
        orElse: () => SportConfigRegistry.getById(sportId),
      );
      resolvedRules = cfg.defaultRules.map((r) => '• $r').join('\n');
    }

    return Tournament(
      id: id,
      organizerId: organizer.id,
      name: name,
      description: cleanDesc,
      sportId: sportId,
      sportName: sportName,
      level: _mapLevel(json['level']?.toString()),
      format: _mapFormat(json['format']?.toString()),
      participantType: ParticipantType.team,
      location: '$venueName, $city',
      city: city,
      state: state,
      country: country.isNotEmpty ? country : 'India',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 26.9124,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 75.7873,
      venueId: 'venue_$id',
      venueName: venueName,
      startDate: startDateStr,
      endDate: endDateStr,
      registrationStart: startDateStr,
      registrationEnd: endDateStr,
      maxParticipants: (json['maxTeams'] as num?)?.toInt() ?? 16,
      currentRegisteredTeams: currentTeamsCount,
      entryFee: entryFee,
      entryFeeInPaise: entryFee * 100,
      currency: 'INR',
      status: _mapStatus(json['status']?.toString()),
      verificationStatus: TournamentVerificationStatus.verified,
      coverImage: resolvedCoverImage,
      prizePoolText: prizePoolText,
      categoryAgeGroup: 'Open Category',
      rulesSummary: resolvedRules,
      organizer: organizer,
      isOfficialVerified: true,
      announcements: const [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<List<Tournament>> getTournaments({
    String? sportId,
    String? city,
    String? status,
    String? search,
    String? organizerId,
  }) async {
    try {
      final queryParams = <String, dynamic>{'limit': 50};
      if (sportId != null && sportId.isNotEmpty) {
        queryParams['sportId'] = _canonicalSportSlug(sportId);
      }
      if (city != null && city.isNotEmpty) queryParams['city'] = city;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (organizerId != null && organizerId.isNotEmpty) queryParams['organizerId'] = organizerId;

      final res = await _apiClient.get('/tournaments', queryParameters: queryParams);
      final rawList = _unwrapList(res);
      return rawList
          .whereType<Map>()
          .map((item) => _mapJsonToTournament(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(
        message: 'Failed to fetch tournaments: $e',
      );
    }
  }

  @override
  Future<Tournament?> getTournamentById(String id) async {
    try {
      final res = await _apiClient.get('/tournaments/$id');
      final rawObj = _unwrapObject(res);
      if (rawObj == null) return null;
      return _mapJsonToTournament(rawObj);
    } catch (e) {
      if (e is AppException && e.statusCode == 404) return null;
      if (e is AppException) rethrow;
      throw ServerError(
        message: 'Failed to fetch tournament $id: $e',
      );
    }
  }

  @override
  Future<Tournament> createTournament(Tournament tournament) async {
    try {
      DateTime startDt;
      DateTime endDt;
      try {
        startDt = DateTime.parse(tournament.startDate);
      } catch (_) {
        startDt = DateTime.now().add(const Duration(days: 7));
      }
      try {
        endDt = DateTime.parse(tournament.endDate);
      } catch (_) {
        endDt = startDt.add(const Duration(days: 14));
      }

      String fmtStr = tournament.format.name.toUpperCase();
      if (!['LEAGUE', 'ROUND_ROBIN', 'GROUP_STAGE', 'KNOCKOUT', 'GROUP_AND_KNOCKOUT'].contains(fmtStr)) {
        fmtStr = 'LEAGUE';
      }

      final baseSlug = (tournament.name.isNotEmpty ? tournament.name : 'tournament')
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
          .replaceAll(RegExp(r'(^-|-$)+'), '');
      final slug = '$baseSlug-${DateTime.now().millisecondsSinceEpoch}';

      final organizerIdVal = tournament.organizerId.isNotEmpty
          ? tournament.organizerId
          : (tournament.organizer.id.isNotEmpty ? tournament.organizer.id : null);

      final descParts = <String>[
        if (tournament.description.trim().isNotEmpty) tournament.description.trim(),
        if (tournament.prizePoolText.trim().isNotEmpty)
          'Prize Pool: ${tournament.prizePoolText.trim()}',
        if (tournament.rulesSummary.trim().isNotEmpty)
          'Rules:\n${tournament.rulesSummary.trim()}',
      ];
      final combinedDesc = descParts.join('\n');

      final apiSportId = _canonicalSportSlug(tournament.sportId);

      final payload = {
        'name': tournament.name,
        'slug': slug,
        if (organizerIdVal != null && organizerIdVal.isNotEmpty) 'organizerId': organizerIdVal,
        'description': combinedDesc.isEmpty ? null : combinedDesc,
        'sportId': apiSportId,
        'format': fmtStr,
        'startDate': startDt.toIso8601String(),
        'endDate': endDt.toIso8601String(),
        'registrationStart': tournament.registrationStart.isNotEmpty ? tournament.registrationStart : startDt.toIso8601String(),
        'registrationEnd': tournament.registrationEnd.isNotEmpty ? tournament.registrationEnd : endDt.toIso8601String(),
        'city': tournament.city.trim().isEmpty ? null : tournament.city.trim(),
        'state': tournament.state.trim().isEmpty ? null : tournament.state.trim(),
        'country': tournament.country.trim().isEmpty ? 'India' : tournament.country.trim(),
        'location': (tournament.venueName.isNotEmpty ? tournament.venueName : tournament.location).trim().isEmpty ? null : (tournament.venueName.isNotEmpty ? tournament.venueName : tournament.location).trim(),
        'entryFee': tournament.entryFee.toDouble(),
        'maxTeams': tournament.maxParticipants > 0 ? tournament.maxParticipants : 16,
        'logo': tournament.coverImage.isEmpty ? null : tournament.coverImage,
      };
      final res = await _apiClient.post('/tournaments', data: payload);
      final rawObj = _unwrapObject(res);
      if (rawObj == null || rawObj['id'] == null) {
        throw const ServerError(message: 'Server returned an invalid tournament response');
      }
      return _mapJsonToTournament(rawObj);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to create tournament: $e');
    }
  }

  @override
  Future<List<SportsMatch>> getTournamentFixtures(String tournamentId) async {
    try {
      final res = await _apiClient.get('/tournaments/$tournamentId/fixtures');
      final rawList = _unwrapList(res);
      return rawList.whereType<Map>().map((f) {
        final matchMap = f['match'] is Map ? f['match'] as Map : f;
        final id = (matchMap['id'] ?? f['id'] ?? '').toString();
        final roundNum = f['roundNumber'] as int? ?? f['round'] as int? ?? 1;

        String teamA = 'Team 1';
        String teamB = 'Team 2';
        String teamAId = '';
        String teamBId = '';

        if (f['matchTeams'] is List && (f['matchTeams'] as List).length >= 2) {
          final mt1 = (f['matchTeams'] as List)[0];
          final mt2 = (f['matchTeams'] as List)[1];
          teamA = (mt1['team']?['name'] ?? mt1['teamName'] ?? 'Team A').toString();
          teamB = (mt2['team']?['name'] ?? mt2['teamName'] ?? 'Team B').toString();
          teamAId = (mt1['team']?['id'] ?? mt1['teamId'] ?? mt1['id'] ?? '').toString();
          teamBId = (mt2['team']?['id'] ?? mt2['teamId'] ?? mt2['id'] ?? '').toString();
        } else if (f['team1'] != null || f['team2'] != null) {
          teamA = (f['team1']?['name'] ?? f['teamAName'] ?? 'Team A').toString();
          teamB = (f['team2']?['name'] ?? f['teamBName'] ?? 'Team B').toString();
          teamAId = (f['team1']?['id'] ?? f['team1Id'] ?? f['teamAId'] ?? '').toString();
          teamBId = (f['team2']?['id'] ?? f['team2Id'] ?? f['teamBId'] ?? '').toString();
        } else if (f['teamAName'] != null && f['teamBName'] != null) {
          teamA = f['teamAName'].toString();
          teamB = f['teamBName'].toString();
          teamAId = (f['teamAId'] ?? f['team1Id'] ?? '').toString();
          teamBId = (f['teamBId'] ?? f['team2Id'] ?? '').toString();
        } else if (f['title'] != null && (f['title'] as String).contains(' vs ')) {
          final titleStr = f['title'] as String;
          final parts = titleStr.split(' vs ');
          teamA = parts[0].replaceAll(RegExp(r'.*:\s*'), '').replaceAll(RegExp(r'.*-\s*'), '').trim();
          teamB = parts[1].trim();
          teamAId = (f['teamAId'] ?? f['team1Id'] ?? '').toString();
          teamBId = (f['teamBId'] ?? f['team2Id'] ?? '').toString();
        }

        if (teamAId.isEmpty && f['teamAId'] != null) teamAId = f['teamAId'].toString();
        if (teamBId.isEmpty && f['teamBId'] != null) teamBId = f['teamBId'].toString();

        final venue = (f['venue'] ?? f['location'] ?? 'Tournament Arena').toString();
        final schedAt = f['scheduledAt']?.toString() ?? f['scheduledDate']?.toString();
        final dateStr = schedAt != null && schedAt.contains('T') ? schedAt.split('T').first : (schedAt ?? '2026-09-24');
        final timeStr = schedAt != null && schedAt.contains('T')
            ? schedAt.split('T').last.substring(0, 5)
            : '10:00 AM';

        final statusStr = (f['status'] ?? 'UPCOMING').toString().toUpperCase();

        final fSport = f['sport'] is Map ? (f['sport'] as Map) : null;
        final fTourn = f['tournament'] is Map ? (f['tournament'] as Map) : null;
        final fTournSport = fTourn?['sport'] is Map ? (fTourn!['sport'] as Map) : null;
        final rawSportName = (fSport?['name'] ?? fTournSport?['name'] ?? f['sportName'] ?? '').toString().trim();
        final fixtureSportName = rawSportName.isNotEmpty && rawSportName.toLowerCase() != 'null' ? rawSportName : 'Cricket';
        final fixtureSportId = (fSport?['id'] ?? fSport?['slug'] ?? f['sportId'] ?? 'cricket').toString();
        final actualTournamentTitle = fTourn?['name']?.toString() ?? (f['title'] ?? '$teamA vs $teamB').toString();

        return SportsMatch(
          id: id,
          tournamentId: tournamentId,
          tournamentName: actualTournamentTitle,
          sportId: fixtureSportId,
          sportName: fixtureSportName,
          teamAId: teamAId.isNotEmpty ? teamAId : (f['team1Id'] ?? 't1').toString(),
          teamAName: teamA,
          teamALogo: '🏏',
          teamBId: teamBId.isNotEmpty ? teamBId : (f['team2Id'] ?? 't2').toString(),
          teamBName: teamB,
          teamBLogo: '⚡',
          venueId: 'v1',
          venueName: venue,
          venueAddress: venue,
          latitude: 26.9124,
          longitude: 75.7873,
          scheduledDate: dateStr,
          startTime: timeStr,
          endTime: '01:00 PM',
          matchType: MatchType.tournament,
          round: roundNum == 1 ? FixtureRound.round1 : FixtureRound.quarterFinal,
          status: statusStr == 'LIVE'
              ? MatchStatus.live
              : statusStr == 'COMPLETED' || statusStr == 'FINISHED'
                  ? MatchStatus.completed
                  : MatchStatus.scheduled,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<TournamentStanding>> getTournamentStandings(String tournamentId) async {
    try {
      final res = await _apiClient.get('/tournaments/$tournamentId/standings');
      final rawList = _unwrapList(res);
      return rawList.whereType<Map>().map<TournamentStanding>((s) {
        final team = s['team'] is Map ? s['team'] as Map : {};
        return TournamentStanding(
          id: (s['id'] ?? 'stand_${s['teamId']}').toString(),
          tournamentId: tournamentId,
          teamId: (s['teamId'] ?? team['id'] ?? '').toString(),
          teamName: (s['teamName'] ?? team['name'] ?? 'Team').toString(),
          teamLogo: (s['logo'] ?? team['logo'] ?? '🏆').toString(),
          played: (s['played'] as num?)?.toInt() ?? 0,
          won: (s['won'] as num?)?.toInt() ?? 0,
          lost: (s['lost'] as num?)?.toInt() ?? 0,
          drawn: (s['drawn'] as num?)?.toInt() ?? 0,
          points: (s['points'] as num?)?.toInt() ?? 0,
          scoreDifference: (s['difference'] ?? s['scoreDifference'] as num?)?.toInt() ?? 0,
          netRunRate: (s['nrr'] ?? s['netRunRate'] as num?)?.toDouble() ?? 0.0,
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<PointsTable> getPointsTable(String tournamentId) async {
    final standings = await getTournamentStandings(tournamentId);
    int rank = 1;
    return PointsTable(
      tournamentId: tournamentId,
      groupName: 'Group A',
      entries: standings.map((s) => PointsTableEntry(
        rank: rank++,
        participantId: s.teamId,
        participantName: s.teamName,
        participantLogo: '🏆',
        played: s.played,
        won: s.won,
        drawn: s.drawn,
        lost: s.lost,
        points: s.points,
        netRunRate: s.netRunRate ?? 0.0,
      )).toList(),
    );
  }

  @override
  Future<TournamentLeaderboard> getLeaderboard(String tournamentId) async {
    return TournamentLeaderboard(
      tournamentId: tournamentId,
      topPlayers: const [],
      topTeams: const [],
    );
  }

  @override
  Future<List<TournamentPlayerStat>> getPlayerStats(String tournamentId) async {
    return [];
  }

  @override
  Future<TournamentRegistration> registerTournament({
    required String tournamentId,
    required String userId,
    String? teamId,
    required RegistrationType registrationType,
    required String paymentId,
    required int amountInPaise,
    required int platformFeeInPaise,
    required int taxInPaise,
    required int totalAmountInPaise,
  }) async {
    try {
      final res = await _apiClient.post(
        '/tournaments/$tournamentId/register',
        data: {
          if (teamId != null) 'teamId': teamId,
        },
      );
      final raw = _unwrapObject(res);
      if (raw == null || raw['id'] == null) {
        throw const ServerError(message: 'Server returned an invalid registration response');
      }

      final statusStr = (raw['status'] ?? 'PENDING').toString().toUpperCase();
      final registrationStatus = statusStr == 'APPROVED'
          ? RegistrationStatus.approved
          : statusStr == 'REJECTED'
              ? RegistrationStatus.rejected
              : RegistrationStatus.pending;

      return TournamentRegistration(
        id: raw['id'].toString(),
        tournamentId: tournamentId,
        tournamentName: raw['tournament']?['name']?.toString() ?? 'Tournament',
        userId: userId,
        teamId: teamId,
        registrationType: registrationType,
        status: registrationStatus,
        paymentId: paymentId,
        amountInPaise: amountInPaise,
        platformFeeInPaise: platformFeeInPaise,
        taxInPaise: taxInPaise,
        totalAmountInPaise: totalAmountInPaise,
        createdAt: raw['createdAt'] != null
            ? DateTime.tryParse(raw['createdAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to submit registration: $e');
    }
  }

  @override
  Future<List<TournamentRegistration>> getMyRegistrations({required String userId}) async {
    try {
      final res = await _apiClient.get('/tournaments/my-registrations', queryParameters: userId.isNotEmpty ? {'userId': userId} : null);
      final rawList = _unwrapList(res);
      if (rawList.isNotEmpty) {
        final remoteRegs = rawList.whereType<Map>().map((r) {
          final id = (r['id'] ?? '').toString();
          final tName = (r['tournament']?['name'] ?? 'Tournament').toString();
          final teamMap = r['team'] is Map ? r['team'] as Map : null;
          final orgMap = teamMap?['organizer'] is Map ? teamMap!['organizer'] as Map : null;
          final captainUserId = (teamMap?['organizerId'] ?? orgMap?['id'] ?? '').toString().trim();
          final teamName = (teamMap?['name'] ?? 'My Team').toString();
          final statusStr = (r['status'] ?? 'PENDING').toString().toUpperCase();
          return TournamentRegistration(
            id: id,
            tournamentId: (r['tournamentId'] ?? '').toString(),
            tournamentName: tName,
            userId: userId,
            captainUserId: captainUserId.isNotEmpty ? captainUserId : null,
            teamId: (r['teamId'] ?? '').toString(),
            teamName: teamName,
            registrationType: RegistrationType.team,
            status: statusStr == 'APPROVED'
                ? RegistrationStatus.approved
                : statusStr == 'REJECTED'
                    ? RegistrationStatus.rejected
                    : RegistrationStatus.pending,
            paymentId: 'pay_backend',
            amountInPaise: (((r['paymentAmount'] ?? r['amountPaid'] as num?)?.toDouble() ?? 0) * 100).toInt(),
            platformFeeInPaise: 0,
            taxInPaise: 0,
            totalAmountInPaise: (((r['paymentAmount'] ?? r['amountPaid'] as num?)?.toDouble() ?? 0) * 100).toInt(),
            createdAt: DateTime.now(),
          );
        }).toList();

        return remoteRegs;
      }
      return [];
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to load tournament registrations: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> registerCaptainTeam({
    required String tournamentId,
    required String teamName,
    required List<String> playerUserIds,
    String? captainName,
    String? logo,
    String? homeLocation,
    List<Map<String, dynamic>>? rosterDetails,
    String? paymentMethod,
    String? paymentTransactionId,
    double? amountPaid,
  }) async {
    try {
      final res = await _apiClient.post(
        '/tournaments/$tournamentId/register-captain-team',
        data: {
          'teamName': teamName,
          'captainName': captainName,
          'logo': logo,
          'homeLocation': homeLocation,
          'playerUserIds': playerUserIds,
          'rosterDetails': rosterDetails,
          if (paymentMethod != null) 'paymentMethod': paymentMethod,
          if (paymentTransactionId != null) 'paymentTransactionId': paymentTransactionId,
          if (amountPaid != null) 'amountPaid': amountPaid,
        },
      );
      final rawObj = _unwrapObject(res);
      if (rawObj == null || rawObj['teamId'] == null) {
        throw const ServerError(message: 'Server returned an invalid captain-team registration response');
      }
      return rawObj;
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to submit registration: $e');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getApprovedTeams(String tournamentId) async {
    try {
      final res = await _apiClient.get('/tournaments/$tournamentId/approved-teams');
      final rawList = _unwrapList(res);
      return rawList.whereType<Map>().map((m) {
        final map = Map<String, dynamic>.from(m);
        final teamMap = map['team'] is Map ? Map<String, dynamic>.from(map['team'] as Map) : null;
        final actualTeamId = (teamMap?['id'] ?? map['teamId'] ?? map['id'] ?? '').toString();
        final actualTeamName = (teamMap?['name'] ?? map['name'] ?? map['teamName'] ?? 'Team $actualTeamId').toString();
        return {
          ...map,
          'id': actualTeamId,
          'teamId': actualTeamId,
          'registrationId': (map['id'] ?? '').toString(),
          'name': actualTeamName,
          'teamName': actualTeamName,
          'team': teamMap ?? {
            'id': actualTeamId,
            'name': actualTeamName,
          },
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getOrganizerPendingRegistrations({String? organizerId}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (organizerId != null && organizerId.isNotEmpty) {
        queryParams['organizerId'] = organizerId;
      }
      final res = await _apiClient.get(
        '/tournaments/organizer/team-registrations',
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
      final rawList = _unwrapList(res);
      return rawList.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<Map<String, dynamic>> updateRegistrationStatus({
    required String tournamentId,
    required String registrationId,
    required String status,
    String? rejectionReason,
  }) async {
    try {
      final endpoint = (tournamentId.isNotEmpty && tournamentId != 'null')
          ? '/tournaments/$tournamentId/registrations/$registrationId'
          : '/tournaments/registrations/$registrationId';
      final res = await _apiClient.patch(
        endpoint,
        data: {
          'status': status,
          if (tournamentId.isNotEmpty && tournamentId != 'null') 'tournamentId': tournamentId,
          if (rejectionReason != null) 'rejectionReason': rejectionReason,
        },
      );
      return _unwrapObject(res) ?? {};
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to update registration status: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> updateTournamentStatus({
    required String tournamentId,
    required String status,
  }) async {
    try {
      final res = await _apiClient.patch(
        '/tournaments/$tournamentId/status',
        data: {'status': status},
      );
      return _unwrapObject(res) ?? {};
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to update tournament status: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> generateFixtures(String tournamentId) async {
    try {
      final res = await _apiClient.post('/tournaments/$tournamentId/generate-fixtures');
      return _unwrapObject(res) ?? {};
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to generate fixtures: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> createCustomFixture({
    required String tournamentId,
    required String teamAName,
    required String teamBName,
    String? title,
    String? teamAId,
    String? teamBId,
    String? scheduledAt,
    String? venue,
    String? roundOrGroup,
  }) async {
    try {
      final res = await _apiClient.post(
        '/tournaments/$tournamentId/custom-fixture',
        data: {
          'teamAName': teamAName,
          'teamBName': teamBName,
          if (title != null) 'title': title,
          if (teamAId != null) 'teamAId': teamAId,
          if (teamBId != null) 'teamBId': teamBId,
          if (scheduledAt != null) 'scheduledAt': scheduledAt,
          if (venue != null) 'venue': venue,
          if (roundOrGroup != null) 'roundOrGroup': roundOrGroup,
        },
      );
      return _unwrapObject(res) ?? {};
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to create custom fixture: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> createStandingAdjustment({
    required String tournamentId,
    required String teamId,
    int? pointsAdjustment,
    int? playedAdjustment,
    int? wonAdjustment,
    int? drawnAdjustment,
    int? lostAdjustment,
    int? scoreForAdjustment,
    int? scoreAgainstAdjustment,
    String? reason,
  }) async {
    try {
      final res = await _apiClient.post(
        '/tournaments/$tournamentId/standings-adjustments',
        data: {
          'teamId': teamId,
          if (pointsAdjustment != null) 'pointsAdjustment': pointsAdjustment,
          if (playedAdjustment != null) 'playedAdjustment': playedAdjustment,
          if (wonAdjustment != null) 'wonAdjustment': wonAdjustment,
          if (drawnAdjustment != null) 'drawnAdjustment': drawnAdjustment,
          if (lostAdjustment != null) 'lostAdjustment': lostAdjustment,
          if (scoreForAdjustment != null) 'scoreForAdjustment': scoreForAdjustment,
          if (scoreAgainstAdjustment != null) 'scoreAgainstAdjustment': scoreAgainstAdjustment,
          if (reason != null && reason.isNotEmpty) 'reason': reason,
        },
      );
      return _unwrapObject(res) ?? {};
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to save standings adjustment: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> payEventFee(String registrationId) async {
    try {
      final res = await _apiClient.post('/wallet/pay-event-fee/$registrationId');
      return _unwrapObject(res) ?? {};
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to complete wallet payment: $e');
    }
  }

  @override
  Future<bool> deleteTournament(String tournamentId) async {
    try {
      await _apiClient.delete('/tournaments/$tournamentId');
      return true;
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to delete tournament: $e');
    }
  }

  @override
  Future<bool> deleteFixture({
    required String tournamentId,
    required String matchId,
  }) async {
    try {
      await _apiClient.delete('/tournaments/$tournamentId/fixtures/$matchId');
      return true;
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to delete fixture: $e');
    }
  }

  @override
  bool followTournament(String userId, String tournamentId) {
    _followed.add(tournamentId);
    return true;
  }

  @override
  bool unfollowTournament(String userId, String tournamentId) {
    _followed.remove(tournamentId);
    return false;
  }

  @override
  bool isTournamentFollowed(String userId, String tournamentId) {
    return _followed.contains(tournamentId);
  }

  @override
  List<String> getFollowedTournamentIds(String userId) {
    return _followed.toList();
  }
  @override
  Future<Map<String, dynamic>> getLiveScorecard(String matchId) async {
    try {
      final res = await _apiClient.get('/matches/$matchId/scorecard');
      return _unwrapObject(res) ?? {};
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to fetch match scorecard: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> postMatchEvent({
    required String matchId,
    required String eventType,
    int eventValue = 0,
    String? teamId,
    String? playerId,
    String? period,
    Map<String, dynamic>? metadata,
    String? clientEventId,
  }) async {
    try {
      final res = await _apiClient.post(
        '/matches/$matchId/events',
        data: {
          'eventType': eventType,
          'eventValue': eventValue,
          if (teamId != null) 'teamId': teamId,
          if (playerId != null) 'playerId': playerId,
          if (period != null) 'period': period,
          if (metadata != null) 'metadata': metadata,
          if (clientEventId != null) 'clientEventId': clientEventId,
        },
      );
      return _unwrapObject(res) ?? {};
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to post scoring event: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> undoMatchEvent({
    required String matchId,
    required String eventId,
  }) async {
    try {
      final res = await _apiClient.post('/matches/$matchId/events/$eventId/undo');
      return _unwrapObject(res) ?? {};
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to undo scoring event: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> updateActivePlayers({
    required String matchId,
    String? strikerId,
    String? nonStrikerId,
    String? bowlerId,
    String? innings,
    String? battingTeamId,
    String? bowlingTeamId,
  }) async {
    try {
      final res = await _apiClient.post(
        '/matches/$matchId/active-players',
        data: {
          'strikerId': strikerId,
          'nonStrikerId': nonStrikerId,
          'bowlerId': bowlerId,
          if (innings != null) 'innings': innings,
          if (battingTeamId != null) 'battingTeamId': battingTeamId,
          if (bowlingTeamId != null) 'bowlingTeamId': bowlingTeamId,
        },
      );
      return _unwrapObject(res) ?? {};
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to update active players: $e');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getMatchEvents(String matchId) async {
    try {
      final res = await _apiClient.get('/matches/$matchId/events');
      final list = _unwrapList(res);
      return list.map((m) => Map<String, dynamic>.from(m)).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<Map<String, dynamic>> updateFixture({
    required String tournamentId,
    required String matchId,
    String? teamAId,
    String? teamBId,
    String? scheduledAt,
    String? venue,
    String? status,
    int? roundNumber,
  }) async {
    try {
      final res = await _apiClient.patch(
        '/tournaments/$tournamentId/fixtures/$matchId',
        data: {
          if (teamAId != null) 'teamAId': teamAId,
          if (teamBId != null) 'teamBId': teamBId,
          if (scheduledAt != null) 'scheduledAt': scheduledAt,
          if (venue != null) 'venue': venue,
          if (status != null) 'status': status,
          if (roundNumber != null) 'roundNumber': roundNumber,
        },
      );
      return _unwrapObject(res) ?? {};
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to update fixture: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> updateMatchScoreAndResult({
    required String matchId,
    required String team1Id,
    required String team1Score,
    required String team2Id,
    required String team2Score,
    String? winnerTeamId,
    String? resultText,
    String? status,
  }) async {
    try {
      final res = await _apiClient.patch(
        '/matches/$matchId/score',
        data: {
          'team1Id': team1Id,
          'team1Score': team1Score,
          'team2Id': team2Id,
          'team2Score': team2Score,
          if (winnerTeamId != null) 'winnerTeamId': winnerTeamId,
          if (resultText != null) 'resultText': resultText,
          if (status != null) 'status': status,
        },
      );
      return _unwrapObject(res) ?? {};
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerError(message: 'Failed to update match score/result: $e');
    }
  }

  @override
  Future<String> uploadTournamentImage(String filePath) async {
    try {
      final formData = await buildImageUploadFormData(filePath);
      final res = await _apiClient.upload('/tournaments/upload', formData: formData);
      final obj = _unwrapObject(res);
      return obj?['url']?.toString() ?? '';
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }
}