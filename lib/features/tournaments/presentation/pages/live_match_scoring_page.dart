import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../organizer/presentation/providers/organizer_auth_providers.dart';
import '../providers/tournament_providers.dart';
import '../../../matches/presentation/providers/match_providers.dart';
import '../widgets/scoring/cricket_active_batters_bowler_card.dart';
import '../widgets/scoring/cricket_player_selection_sheets.dart';
import '../widgets/scoring/cricket_quick_keypad.dart';
import '../widgets/scoring/cricket_wicket_sheet.dart';
import '../widgets/scoring/live_squad_scorecard_tables.dart';
import '../widgets/scoring/match_scoring_header_desk.dart';
import '../widgets/scoring/sport_scoring_registry.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/export_excel_sheet.dart';
class LiveMatchScoringPage extends ConsumerStatefulWidget {
  final String matchId;
  const LiveMatchScoringPage({super.key, required this.matchId});

  @override
  ConsumerState<LiveMatchScoringPage> createState() =>
      _LiveMatchScoringPageState();
}

class _LiveMatchScoringPageState extends ConsumerState<LiveMatchScoringPage> {
  bool _isLoading = true;
  bool _isSaving = false;

  // Match Header & Score State
  String _sportName = 'Cricket';
  String _statusMessage = 'In Progress';
  String _homeTeamName = 'Home Team';
  String _awayTeamName = 'Away Team';
  String? _homeTeamLogo;
  String? _awayTeamLogo;
  String _homeTeamId = '';
  String _awayTeamId = '';
  String _tournamentId = '';

  int _homeScore = 0;
  int _homeWickets = 0;
  String _homeOvers = '0.0';

  int _awayScore = 0;
  int _awayWickets = 0;
  String _awayOvers = '0.0';

  int _maxOvers = 20;
  bool _isOverComplete = false;

  // Sport-specific state
  bool _isHomeTeamSelected = true;
  String _activeInnings = 'INNINGS_1';
  String _matchPeriod = '1st Half';
  String _battingTeamId = '';
  String _bowlingTeamId = '';

  // Active Players State
  Map<String, dynamic>? _striker;
  Map<String, dynamic>? _nonStriker;
  Map<String, dynamic>? _bowler;
  Map<String, dynamic>? _lastWicketInfo;

  List<Map<String, dynamic>> _registeredPlayers = [];
  List<Map<String, dynamic>> _recentEvents = [];
  String? _lastEventId;
  String? _selectedScorerId;

  String get _currentBattingTeamId {
    if (_battingTeamId.isNotEmpty) return _battingTeamId;
    return _activeInnings == 'INNINGS_1' ? _homeTeamId : _awayTeamId;
  }

  String get _currentBowlingTeamId {
    if (_bowlingTeamId.isNotEmpty) return _bowlingTeamId;
    return _activeInnings == 'INNINGS_1' ? _awayTeamId : _homeTeamId;
  }

  String get _currentBattingTeamName {
    final bId = _currentBattingTeamId;
    if (bId == _homeTeamId) return _homeTeamName;
    if (bId == _awayTeamId) return _awayTeamName;
    return _activeInnings == 'INNINGS_1' ? _homeTeamName : _awayTeamName;
  }

  String get _currentBowlingTeamName {
    final bId = _currentBowlingTeamId;
    if (bId == _homeTeamId) return _homeTeamName;
    if (bId == _awayTeamId) return _awayTeamName;
    return _activeInnings == 'INNINGS_1' ? _awayTeamId : _homeTeamName;
  }

  String _getNormalizedSport(String raw) {
    final s = raw.toLowerCase().trim();
    if (s.contains('cricket')) return 'Cricket';
    if (s.contains('foot') || s.contains('soccer')) return 'Football';
    if (s.contains('hockey')) return 'Hockey';
    if (s.contains('basket')) return 'Basketball';
    if (s.contains('volley')) return 'Volleyball';
    if (s.contains('badminton')) return 'Badminton';
    if (s.contains('table') || s.contains('ping')) return 'Table Tennis';
    if (s.contains('tennis')) return 'Tennis';
    if (s.contains('kabaddi')) return 'Kabaddi';
    if (s.contains('box') ||
        s.contains('mma') ||
        s.contains('karate') ||
        s.contains('taekwondo') ||
        s.contains('wrestl') ||
        s.contains('combat')) {
      return 'Combat Sports';
    }
    if (s.contains('esport') ||
        s.contains('gaming') ||
        s.contains('bgmi') ||
        s.contains('valorant') ||
        s.contains('fifa')) {
      return 'Esports';
    }
    return 'General';
  }

  @override
  void initState() {
    super.initState();
    _loadScorecard();
  }

  Future<void> _loadScorecard({bool silent = false}) async {
    if (!silent) {
      setState(() => _isLoading = true);
    }
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      final scorecard = await remoteDs.getLiveScorecard(widget.matchId);

      if (!mounted) return;

      final score = scorecard['score'] is Map ? scorecard['score'] as Map : {};
      final teams =
          scorecard['teams'] is List ? scorecard['teams'] as List : [];
      final players =
          scorecard['players'] is List ? scorecard['players'] as List : [];
      final recentEvents = scorecard['recentEvents'] is List
          ? scorecard['recentEvents'] as List
          : [];

      setState(() {
        final rawSport = (scorecard['sportName'] ??
                scorecard['sport']?['name'] ??
                scorecard['sport']?['title'] ??
                '')
            .toString();
        if (rawSport.isNotEmpty && !rawSport.contains('-')) {
          _sportName = _getNormalizedSport(rawSport);
        } else if (_sportName.contains('-') || _sportName.isEmpty) {
          _sportName = 'Cricket';
        }

        _homeScore = score['homeScore'] ?? 0;
        _awayScore = score['awayScore'] ?? 0;
        _homeWickets = score['homeWickets'] ?? 0;
        _awayWickets = score['awayWickets'] ?? 0;
        _homeOvers = (score['homeOvers'] ?? '0.0').toString();
        _awayOvers = (score['awayOvers'] ?? '0.0').toString();
        _maxOvers = (scorecard['maxOvers'] ?? score['maxOvers'] ?? _maxOvers) as int;
        _isOverComplete = (scorecard['isOverComplete'] ?? score['isOverComplete'] ?? false) as bool;
        _tournamentId = (scorecard['tournamentId'] ?? _tournamentId).toString();
        _statusMessage =
            (score['statusText'] ?? scorecard['status'] ?? 'Live Match')
                .toString();

        if (teams.isNotEmpty && teams[0] is Map) {
          _homeTeamName = (teams[0]['name'] ?? 'Home Team').toString();
          _homeTeamId = (teams[0]['id'] ?? '').toString();
          final hLogo = (teams[0]['logo'] ?? '').toString().trim();
          _homeTeamLogo = hLogo.isNotEmpty ? hLogo : null;
        }
        if (teams.length > 1 && teams[1] is Map) {
          _awayTeamName = (teams[1]['name'] ?? 'Away Team').toString();
          _awayTeamId = (teams[1]['id'] ?? '').toString();
          final aLogo = (teams[1]['logo'] ?? '').toString().trim();
          _awayTeamLogo = aLogo.isNotEmpty ? aLogo : null;
        }

        _registeredPlayers =
            players.map((p) => Map<String, dynamic>.from(p as Map)).toList();
        _syncSelectedScorer(targetTeamId: _isHomeTeamSelected ? _homeTeamId : _awayTeamId);
        _recentEvents = recentEvents
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

        if (_recentEvents.isNotEmpty) {
          _lastEventId = _recentEvents.first['id']?.toString();
        }

        final activeState = scorecard['activeState'] is Map
            ? scorecard['activeState'] as Map<String, dynamic>
            : scorecard['activePlayerState'] is Map
                ? scorecard['activePlayerState'] as Map<String, dynamic>
                : null;

        if (activeState != null &&
            activeState['innings'] != null &&
            activeState['innings'].toString().isNotEmpty) {
          _activeInnings = activeState['innings'].toString();
        } else if (_awayScore > 0 ||
            _awayWickets > 0 ||
            (_awayOvers != '0.0' && _awayOvers != '0')) {
          _activeInnings = 'INNINGS_2';
        }

        if (activeState != null) {
          final bTeam = activeState['battingTeamId']?.toString();
          final bowlTeam = activeState['bowlingTeamId']?.toString();
          if (bTeam != null && bTeam.isNotEmpty) {
            _battingTeamId = bTeam;
          }
          if (bowlTeam != null && bowlTeam.isNotEmpty) {
            _bowlingTeamId = bowlTeam;
          }
        }
        if (_battingTeamId.isEmpty) {
          _battingTeamId = _activeInnings == 'INNINGS_1' ? _homeTeamId : _awayTeamId;
          _bowlingTeamId = _activeInnings == 'INNINGS_1' ? _awayTeamId : _homeTeamId;
        }

        _isHomeTeamSelected = (_currentBattingTeamId == _homeTeamId);

        // Auto-assign active batters/bowlers from roster if not set
        _initializeActivePlayers(activeState);

        // Sync active striker, non-striker, and bowler stats from _registeredPlayers
        if (_striker != null) {
          final sId = _striker!['id']?.toString();
          final updatedS = _registeredPlayers.firstWhere(
            (p) => p['id']?.toString() == sId || p['name'] == _striker!['name'],
            orElse: () => {},
          );
          if (updatedS.isNotEmpty) {
            _striker!['runs'] = ((updatedS['runs'] ?? 0) as num).toInt();
            _striker!['balls'] = ((updatedS['balls'] ?? 0) as num).toInt();
            _striker!['fours'] = ((updatedS['fours'] ?? 0) as num).toInt();
            _striker!['sixes'] = ((updatedS['sixes'] ?? 0) as num).toInt();
            _striker!['sr'] =
                (updatedS['strikeRate'] as num?)?.toDouble() ?? 0.0;
          }
        }
        if (_nonStriker != null) {
          final nsId = _nonStriker!['id']?.toString();
          final updatedNS = _registeredPlayers.firstWhere(
            (p) =>
                p['id']?.toString() == nsId ||
                p['name'] == _nonStriker!['name'],
            orElse: () => {},
          );
          if (updatedNS.isNotEmpty) {
            _nonStriker!['runs'] = ((updatedNS['runs'] ?? 0) as num).toInt();
            _nonStriker!['balls'] = ((updatedNS['balls'] ?? 0) as num).toInt();
            _nonStriker!['fours'] = ((updatedNS['fours'] ?? 0) as num).toInt();
            _nonStriker!['sixes'] = ((updatedNS['sixes'] ?? 0) as num).toInt();
            _nonStriker!['sr'] =
                (updatedNS['strikeRate'] as num?)?.toDouble() ?? 0.0;
          }
        }
        if (_bowler != null) {
          final bId = _bowler!['id']?.toString();
          final updatedB = _registeredPlayers.firstWhere(
            (p) => p['id']?.toString() == bId || p['name'] == _bowler!['name'],
            orElse: () => {},
          );
          if (updatedB.isNotEmpty) {
            _bowler!['overs'] =
                (updatedB['overs'] ?? updatedB['oversText'] ?? '0.0')
                    .toString();
            _bowler!['runs'] =
                ((updatedB['runsConceded'] ?? updatedB['runs'] ?? 0) as num)
                    .toInt();
            _bowler!['wickets'] =
                ((updatedB['wicketsTaken'] ?? updatedB['wickets'] ?? 0) as num)
                    .toInt();
            _bowler!['economy'] =
                (updatedB['economy'] as num?)?.toDouble() ?? 0.0;
          }
        }

        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getDynamicMatchStatus() {
    final lowerStatus = _statusMessage.toLowerCase();
    if (lowerStatus.contains('complete') ||
        lowerStatus.contains('completed') ||
        lowerStatus.contains('won') ||
        lowerStatus.contains('tied') ||
        lowerStatus.contains('finished')) {
      return _statusMessage;
    }

    final normSport = _getNormalizedSport(_sportName);
    if (normSport != 'Cricket') {
      if (_homeScore > _awayScore) {
        return '$_homeTeamName leading by ${_homeScore - _awayScore}';
      } else if (_awayScore > _homeScore) {
        return '$_awayTeamName leading by ${_awayScore - _homeScore}';
      } else {
        return 'Scores Level ($_homeScore - $_awayScore)';
      }
    }

    final isFirstInnings = _activeInnings == 'INNINGS_1';

    if (isFirstInnings) {
      final homeParts = _homeOvers.split('.');
      final homeOv = int.tryParse(homeParts[0]) ?? 0;
      if (_isOverComplete || (homeOv >= _maxOvers && (homeParts.length < 2 || (int.tryParse(homeParts[1]) ?? 0) == 0))) {
        return 'Complete Over • 1st Innings Finished ($_maxOvers Ov) • Target: ${_homeScore + 1}';
      }
      if (_homeScore == 0 && _homeWickets == 0 && _homeOvers == '0.0') {
        return '1st Innings • $_homeTeamName Batting';
      }
      return '1st Innings in Progress • $_homeTeamName Batting';
    }

    final target = _homeScore + 1;
    final runsNeeded = target - _awayScore;

    if (_awayScore >= target) {
      final wicketsRemaining = 10 - _awayWickets;
      return '🏆 $_awayTeamName won by $wicketsRemaining wicket${wicketsRemaining == 1 ? '' : 's'}!';
    } else if (_awayWickets >= 10) {
      final margin = _homeScore - _awayScore;
      if (margin > 0) {
        return '🏆 $_homeTeamName won by $margin run${margin == 1 ? '' : 's'}!';
      } else if (margin == 0) {
        return '🤝 Match Tied!';
      }
    } else {
      final awayParts = _awayOvers.split('.');
      final awayOv = int.tryParse(awayParts[0]) ?? 0;
      if (_isOverComplete || (awayOv >= _maxOvers && (awayParts.length < 2 || (int.tryParse(awayParts[1]) ?? 0) == 0))) {
        final margin = _homeScore - _awayScore;
        if (margin > 0) {
          return '🏆 $_homeTeamName won by $margin run${margin == 1 ? '' : 's'} (Complete Over)';
        } else if (margin == 0) {
          return '🤝 Match Tied! (Complete Over)';
        }
      }
    }

    if (runsNeeded > 0) {
      return '$_awayTeamName need $runsNeeded run${runsNeeded == 1 ? '' : 's'} to win (Target: $target)';
    }

    return _statusMessage;
  }

  void _updateBowlerStatsLocally({
    required String eventType,
    required int eventValue,
    String? extraType,
    String? wicketType,
  }) {
    if (_bowler == null) return;

    final evUpper = eventType.toUpperCase();
    final isDeliveryType = evUpper == 'RUN' ||
        evUpper == 'FOUR' ||
        evUpper == 'SIX' ||
        evUpper == 'DOT' ||
        evUpper == 'SCORE' ||
        evUpper == 'BYE' ||
        evUpper == 'LEG_BYE' ||
        evUpper == 'WICKET' ||
        evUpper == 'EXTRA';
    final isLegal = isDeliveryType && extraType != 'WIDE' && extraType != 'NO_BALL';
    final currentOversStr = (_bowler!['overs'] ?? '0.0').toString();
    final parts = currentOversStr.split('.');
    final completedOvers = int.tryParse(parts[0]) ?? 0;
    final ballsInOver = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

    int totalLegalBalls = (completedOvers * 6) + ballsInOver;
    if (isLegal) {
      totalLegalBalls += 1;
    }

    final newOversStr = '${totalLegalBalls ~/ 6}.${totalLegalBalls % 6}';

    int runsAddedToBowler = 0;
    if (eventType == 'RUN' || eventType == 'FOUR' || eventType == 'SIX') {
      runsAddedToBowler = eventValue;
    }
    if (extraType == 'WIDE' || extraType == 'NO_BALL') {
      runsAddedToBowler += 1 + eventValue;
    }

    final currentRuns = (_bowler!['runs'] as num?)?.toInt() ?? 0;
    final newRuns = currentRuns + runsAddedToBowler;

    final isWicket = eventType == 'WICKET' && wicketType != 'Run Out';
    final currentWkts = (_bowler!['wickets'] as num?)?.toInt() ?? 0;
    final newWickets = currentWkts + (isWicket ? 1 : 0);

    final oversDecimal = (totalLegalBalls ~/ 6) + (totalLegalBalls % 6) / 6.0;
    final newEconomy = oversDecimal > 0 ? newRuns / oversDecimal : 0.0;

    setState(() {
      _bowler!['overs'] = newOversStr;
      _bowler!['runs'] = newRuns;
      _bowler!['wickets'] = newWickets;
      _bowler!['economy'] = double.parse(newEconomy.toStringAsFixed(2));

      final bId = _bowler!['id']?.toString();
      if (bId != null) {
        final idx =
            _registeredPlayers.indexWhere((p) => p['id']?.toString() == bId);
        if (idx != -1) {
          _registeredPlayers[idx]['overs'] = newOversStr;
          _registeredPlayers[idx]['runsConceded'] = newRuns;
          _registeredPlayers[idx]['runs'] = newRuns;
          _registeredPlayers[idx]['wicketsTaken'] = newWickets;
          _registeredPlayers[idx]['wickets'] = newWickets;
          _registeredPlayers[idx]['economy'] =
              double.parse(newEconomy.toStringAsFixed(2));
        }
      }
    });
  }

  void _initializeActivePlayers([Map<String, dynamic>? activeState]) {
    if (_registeredPlayers.isEmpty) return;

    if (activeState != null) {
      final bTeam = activeState['battingTeamId']?.toString();
      final bowlTeam = activeState['bowlingTeamId']?.toString();
      if (bTeam != null && bTeam.isNotEmpty) _battingTeamId = bTeam;
      if (bowlTeam != null && bowlTeam.isNotEmpty) _bowlingTeamId = bowlTeam;
    }

    final activeBattingTeamId = _currentBattingTeamId;
    final activeBowlingTeamId = _currentBowlingTeamId;

    final battingTeamPlayers = _registeredPlayers.where((p) {
      final tId = (p['teamId'] ?? '').toString();
      return activeBattingTeamId.isEmpty || tId == activeBattingTeamId;
    }).toList();

    final bowlingTeamPlayers = _registeredPlayers.where((p) {
      final tId = (p['teamId'] ?? '').toString();
      return activeBowlingTeamId.isEmpty || tId == activeBowlingTeamId;
    }).toList();

    if (activeState != null) {
      final sId = activeState['strikerId']?.toString();
      final nsId = activeState['nonStrikerId']?.toString();
      final bId = activeState['bowlerId']?.toString();

      if (sId != null && sId.isNotEmpty) {
        final found = battingTeamPlayers.firstWhere(
            (p) => p['id']?.toString() == sId || p['name'] == sId,
            orElse: () => {});
        if (found.isNotEmpty) {
          final pId = found['id'].toString();
          final shortCode =
              pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
          _striker = {
            'id': found['id'],
            'name': found['name'] ?? 'Striker',
            'code': found['code'] ?? 'PX-IND-$shortCode',
            'runs': found['runs'] ?? 0,
            'balls': found['balls'] ?? 0,
            'fours': found['fours'] ?? 0,
            'sixes': found['sixes'] ?? 0,
            'sr': (found['strikeRate'] as num?)?.toDouble() ?? 0.0,
          };
        }
      }

      if (nsId != null && nsId.isNotEmpty) {
        final found = battingTeamPlayers.firstWhere(
            (p) => p['id']?.toString() == nsId || p['name'] == nsId,
            orElse: () => {});
        if (found.isNotEmpty) {
          final pId = found['id'].toString();
          final shortCode =
              pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
          _nonStriker = {
            'id': found['id'],
            'name': found['name'] ?? 'Non-Striker',
            'code': found['code'] ?? 'PX-IND-$shortCode',
            'runs': found['runs'] ?? 0,
            'balls': found['balls'] ?? 0,
            'fours': found['fours'] ?? 0,
            'sixes': found['sixes'] ?? 0,
            'sr': (found['strikeRate'] as num?)?.toDouble() ?? 0.0,
          };
        }
      }

      if (bId != null && bId.isNotEmpty) {
        final found = bowlingTeamPlayers.firstWhere(
            (p) => p['id']?.toString() == bId || p['name'] == bId,
            orElse: () => {});
        if (found.isNotEmpty) {
          final pId = found['id'].toString();
          final shortCode =
              pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
          _bowler = {
            'id': found['id'],
            'name': found['name'] ?? 'Bowler',
            'code': found['code'] ?? 'PX-IND-$shortCode',
            'overs': found['overs'] ?? '0.0',
            'runs': found['runsConceded'] ?? found['runs'] ?? 0,
            'wickets': found['wicketsTaken'] ?? found['wickets'] ?? 0,
            'economy': (found['economy'] as num?)?.toDouble() ?? 0.0,
          };
        }
      }
    }

    if (_striker == null && battingTeamPlayers.isNotEmpty) {
      final p = battingTeamPlayers.firstWhere(
        (cand) => cand['isOut'] != true,
        orElse: () => battingTeamPlayers.first,
      );
      final pId = p['id'].toString();
      final shortCode =
          pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
      _striker = {
        'id': p['id'],
        'name': p['name'] ?? 'Striker',
        'code': p['code'] ?? 'PX-IND-$shortCode',
        'runs': p['runs'] ?? 0,
        'balls': p['balls'] ?? 0,
        'fours': p['fours'] ?? 0,
        'sixes': p['sixes'] ?? 0,
        'sr': (p['strikeRate'] as num?)?.toDouble() ?? 0.0,
      };
    }

    if (_nonStriker == null && battingTeamPlayers.length > 1) {
      final p = battingTeamPlayers.firstWhere(
        (cand) => cand['id'] != _striker?['id'] && cand['isOut'] != true,
        orElse: () => battingTeamPlayers.firstWhere(
          (cand) => cand['id'] != _striker?['id'],
          orElse: () => battingTeamPlayers[1],
        ),
      );
      final pId = p['id'].toString();
      final shortCode =
          pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
      _nonStriker = {
        'id': p['id'],
        'name': p['name'] ?? 'Non-Striker',
        'code': p['code'] ?? 'PX-IND-$shortCode',
        'runs': p['runs'] ?? 0,
        'balls': p['balls'] ?? 0,
        'fours': p['fours'] ?? 0,
        'sixes': p['sixes'] ?? 0,
        'sr': (p['strikeRate'] as num?)?.toDouble() ?? 0.0,
      };
    }

    if (_bowler == null && bowlingTeamPlayers.isNotEmpty) {
      final p = bowlingTeamPlayers.first;
      final pId = p['id'].toString();
      final shortCode =
          pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
      _bowler = {
        'id': p['id'],
        'name': p['name'] ?? 'Bowler',
        'code': p['code'] ?? 'PX-IND-$shortCode',
        'overs': p['overs'] ?? '0.0',
        'runs': p['runsConceded'] ?? p['runs'] ?? 0,
        'wickets': p['wicketsTaken'] ?? p['wickets'] ?? 0,
        'economy': (p['economy'] as num?)?.toDouble() ?? 0.0,
      };
    }
  }

  Future<void> _sendScoringEvent({
    required String eventType,
    required int eventValue,
    String? extraType,
    Map<String, dynamic>? extraMetadata,
    bool? isHome,
  }) async {
    final normSport = _getNormalizedSport(_sportName);
    final isCricket = normSport == 'Cricket';
    final String targetTeamId = isCricket
        ? _currentBattingTeamId
        : (isHome ?? _isHomeTeamSelected ? _homeTeamId : _awayTeamId);
    final bool targetIsHome = targetTeamId == _homeTeamId;

    // Over limit validation for Cricket
    if (isCricket) {
      final currentOversStr = targetIsHome ? _homeOvers : _awayOvers;
      final parts = currentOversStr.split('.');
      final completedOvers = int.tryParse(parts[0]) ?? 0;
      final ballsInOver = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
      final currentLegalBalls = (completedOvers * 6) + ballsInOver;
      final maxLegalBalls = _maxOvers * 6;

      final isBallDelivery = ['RUN', 'FOUR', 'SIX', 'DOT', 'WICKET', 'EXTRA'].contains(eventType.toUpperCase());
      if (currentLegalBalls >= maxLegalBalls && isBallDelivery) {
        setState(() {
          _isOverComplete = true;
          _statusMessage = _activeInnings == 'INNINGS_1'
              ? 'Complete Over • 1st Innings Finished ($_maxOvers Ov) • Target: ${_homeScore + 1}'
              : 'Complete Over • Match Finished ($_maxOvers Ov)';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('⚠️ Complete Over! Allotted {maxOvers} overs limit has been reached for this innings.', {'maxOvers': '$_maxOvers'}),
            ),
            backgroundColor: Colors.orange.shade900,
            duration: const Duration(seconds: 3),
          ),
        );
        return;
      }
    }

    setState(() => _isSaving = true);
    final clientEventId =
        '${widget.matchId}_${DateTime.now().millisecondsSinceEpoch}';

    final String? activePlayerId = isCricket
        ? (_striker != null ? _striker!['id']?.toString() : null)
        : _resolveActiveScorerId(targetTeamId);

    final evTypeUpper = eventType.toUpperCase();
    final isCricketDelivery = evTypeUpper == 'RUN' ||
        evTypeUpper == 'FOUR' ||
        evTypeUpper == 'SIX' ||
        evTypeUpper == 'DOT' ||
        evTypeUpper == 'SCORE' ||
        evTypeUpper == 'BYE' ||
        evTypeUpper == 'LEG_BYE' ||
        evTypeUpper == 'WICKET' ||
        evTypeUpper == 'EXTRA';
    final metadata = <String, dynamic>{
      if (extraType != null) 'extraType': extraType,
      if (extraMetadata != null) ...extraMetadata,
      'teamType': targetIsHome ? 'HOME' : 'AWAY',
      'isAway': !targetIsHome,
      'sport': _sportName,
      'period': isCricket ? _activeInnings : _matchPeriod,
      if (isCricket) 'strikerId': _striker?['id'],
      if (isCricket) 'nonStrikerId': _nonStriker?['id'],
      if (isCricket && isCricketDelivery) 'bowlerId': _bowler?['id'],
      if (isCricket && !isCricketDelivery) 'bowlerId': null,
      if (isCricket) 'battingTeamId': _currentBattingTeamId,
      if (isCricket) 'bowlingTeamId': _currentBowlingTeamId,
      if (!isCricket && activePlayerId != null)
        'playerId': activePlayerId,
    };

    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      final res = await remoteDs.postMatchEvent(
        matchId: widget.matchId,
        eventType: eventType,
        eventValue: eventValue,
        teamId: targetTeamId.isNotEmpty ? targetTeamId : null,
        playerId: activePlayerId,
        period: isCricket ? _activeInnings : _matchPeriod,
        clientEventId: clientEventId,
        metadata: metadata,
      );

      if (!mounted) return;

      // Handle backend rejection when over limit is reached
      if (res['success'] == false) {
        setState(() {
          _isOverComplete = true;
          if (res['score'] is Map) {
            final score = res['score'] as Map;
            _homeOvers = (score['homeOvers'] ?? _homeOvers).toString();
            _awayOvers = (score['awayOvers'] ?? _awayOvers).toString();
            _statusMessage = (score['statusText'] ?? 'Complete Over').toString();
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message']?.toString() ?? context.tr('Complete Over! Over limit reached.')),
            backgroundColor: Colors.orange.shade900,
          ),
        );
        return;
      }

      // Update local team overs and bowler stats dynamically
      if (isCricket) {
        final evUpper = eventType.toUpperCase();
    final isDeliveryType = evUpper == 'RUN' ||
        evUpper == 'FOUR' ||
        evUpper == 'SIX' ||
        evUpper == 'DOT' ||
        evUpper == 'SCORE' ||
        evUpper == 'BYE' ||
        evUpper == 'LEG_BYE' ||
        evUpper == 'WICKET' ||
        evUpper == 'EXTRA';
    final isLegal = isDeliveryType && extraType != 'WIDE' && extraType != 'NO_BALL';
        if (isLegal) {
          final currentOversStr = targetIsHome ? _homeOvers : _awayOvers;
          final parts = currentOversStr.split('.');
          final completedOvers = int.tryParse(parts[0]) ?? 0;
          final ballsInOver = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
          final newLegalBalls = (completedOvers * 6) + ballsInOver + 1;
          final newOversStr = '${newLegalBalls ~/ 6}.${newLegalBalls % 6}';
          if (targetIsHome) {
            _homeOvers = newOversStr;
          } else {
            _awayOvers = newOversStr;
          }
          if (newLegalBalls >= _maxOvers * 6) {
            _isOverComplete = true;
          }
        }

        _updateBowlerStatsLocally(
          eventType: eventType,
          eventValue: eventValue,
          extraType: extraType,
          wicketType: extraMetadata?['wicketType']?.toString(),
        );
      }

      if (eventType == 'RUN' || eventType == 'FOUR' || eventType == 'SIX') {
        if (_striker != null) {
          final runs = (_striker!['runs'] as int) + eventValue;
          final balls = extraType == 'WIDE' || extraType == 'NO_BALL'
              ? (_striker!['balls'] as int)
              : (_striker!['balls'] as int) + 1;
          final fours = eventValue == 4
              ? (_striker!['fours'] as int) + 1
              : (_striker!['fours'] as int);
          final sixes = eventValue == 6
              ? (_striker!['sixes'] as int) + 1
              : (_striker!['sixes'] as int);
          final sr = balls > 0 ? (runs / balls) * 100 : 0.0;

          _striker!['runs'] = runs;
          _striker!['balls'] = balls;
          _striker!['fours'] = fours;
          _striker!['sixes'] = sixes;
          _striker!['sr'] = double.parse(sr.toStringAsFixed(2));
        }

        // Swap striker on odd runs
        if (eventValue % 2 == 1 && _striker != null && _nonStriker != null) {
          _swapStriker();
        }
      }

      if (res['score'] is Map) {
        final score = res['score'] as Map;
        setState(() {
          _homeScore = score['homeScore'] ?? _homeScore;
          _awayScore = score['awayScore'] ?? _awayScore;
          _homeWickets = score['homeWickets'] ?? _homeWickets;
          _awayWickets = score['awayWickets'] ?? _awayWickets;
          _homeOvers = (score['homeOvers'] ?? _homeOvers).toString();
          _awayOvers = (score['awayOvers'] ?? _awayOvers).toString();
          _statusMessage = (score['statusText'] ?? _statusMessage).toString();
          _maxOvers = (score['maxOvers'] ?? res['maxOvers'] ?? _maxOvers) as int;
          _isOverComplete = (score['isOverComplete'] ?? res['isOverComplete'] ?? _isOverComplete) as bool;
          if (res['eventId'] != null) {
            _lastEventId = res['eventId'].toString();
          }
        });
        await _loadScorecard(silent: true);
        ref.invalidate(matchesListProvider);
      } else {
        await _loadScorecard(silent: true);
        ref.invalidate(matchesListProvider);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Scoring event ({eventType} +{eventValue}) published!', {'eventType': '$eventType', 'eventValue': '$eventValue'})),
          backgroundColor: AppColors.primaryGreen,
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Failed to publish score: {e}', {'e': '$e'})),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _swapStriker() {
    setState(() {
      final temp = _striker;
      _striker = _nonStriker;
      _nonStriker = temp;
    });
  }

  Future<void> _undoLastEvent() async {
    if (_lastEventId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('No recent scoring event to undo'))),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      await remoteDs.undoMatchEvent(
        matchId: widget.matchId,
        eventId: _lastEventId!,
      );

      if (!mounted) return;
      await _loadScorecard();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Last scoring action successfully undone!')),
          backgroundColor: Colors.orange,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Undo failed: {e}', {'e': '$e'})), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _chooseNextBatter({
    required String pId,
    required String pName,
    required String pCode,
    required Map<String, dynamic> p,
    required bool isStriker,
  }) async {
    final selected = {
      'id': pId,
      'name': pName,
      'code': pCode,
      'runs': p['runs'] ?? 0,
      'balls': p['balls'] ?? 0,
      'fours': p['fours'] ?? 0,
      'sixes': p['sixes'] ?? 0,
      'sr': (p['strikeRate'] as num?)?.toDouble() ?? 0.0,
    };
    setState(() {
      if (isStriker) {
        _striker = selected;
      } else {
        _nonStriker = selected;
      }
      _lastWicketInfo = null;
    });

    // 1. Post BATTER_CHANGE event for event history and spectators
    _sendScoringEvent(
      eventType: 'BATTER_CHANGE',
      eventValue: 0,
      extraMetadata: {
        'newBatterId': pId,
        'newBatterName': pName,
        'isStriker': isStriker,
        'strikerId': isStriker ? pId : _striker?['id'],
        'nonStrikerId': !isStriker ? pId : _nonStriker?['id'],
      },
    );

    // 2. Persist active players on server
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      await remoteDs.updateActivePlayers(
        matchId: widget.matchId,
        strikerId: isStriker ? pId : _striker?['id']?.toString(),
        nonStrikerId: !isStriker ? pId : _nonStriker?['id']?.toString(),
        bowlerId: _bowler?['id']?.toString(),
        innings: _activeInnings,
        battingTeamId: _currentBattingTeamId,
        bowlingTeamId: _currentBowlingTeamId,
      );
    } catch (_) {}

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '✅ $pName is now at the crease (${isStriker ? "Striker" : "Non-Striker"})'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );
    }
  }

  bool get _isCurrentInningsOverComplete {
    if (_maxOvers <= 0) return false;
    final oversStr = _activeInnings == 'INNINGS_1' ? _homeOvers : _awayOvers;
    final parts = oversStr.split('.');
    final ov = int.tryParse(parts[0]) ?? 0;
    final balls = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return (ov * 6 + balls) >= (_maxOvers * 6);
  }

  void _toggleInnings() {
    setState(() {
      _activeInnings =
          _activeInnings == 'INNINGS_1' ? 'INNINGS_2' : 'INNINGS_1';
      _isOverComplete = _isCurrentInningsOverComplete;
      final prevBatting = _currentBattingTeamId;
      final prevBowling = _currentBowlingTeamId;
      _battingTeamId = prevBowling;
      _bowlingTeamId = prevBatting;
      _striker = null;
      _nonStriker = null;
      _bowler = null;
      _lastWicketInfo = null;
      _initializeActivePlayers();
    });

    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      remoteDs.updateActivePlayers(
        matchId: widget.matchId,
        strikerId: _striker?['id']?.toString(),
        nonStrikerId: _nonStriker?['id']?.toString(),
        bowlerId: _bowler?['id']?.toString(),
        innings: _activeInnings,
        battingTeamId: _currentBattingTeamId,
        bowlingTeamId: _currentBowlingTeamId,
      );
    } catch (_) {}

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Switched to ${_activeInnings == "INNINGS_1" ? "1st" : "2nd"} Innings! ($_currentBattingTeamName Batting, $_currentBowlingTeamName Bowling)',
        ),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _openSelectBatterSheet(
      {required bool isStriker, bool isNewBatterAfterWicket = false}) {
    CricketPlayerSelectionSheets.openSelectBatterSheet(
      context: context,
      isStriker: isStriker,
      isNewBatterAfterWicket: isNewBatterAfterWicket,
      isFirstInnings: _activeInnings == 'INNINGS_1',
      homeTeamId: _homeTeamId,
      homeTeamName: _homeTeamName,
      awayTeamId: _awayTeamId,
      awayTeamName: _awayTeamName,
      explicitBattingTeamId: _currentBattingTeamId,
      explicitBattingTeamName: _currentBattingTeamName,
      registeredPlayers: _registeredPlayers,
      currentStrikerId: _striker?['id']?.toString(),
      currentNonStrikerId: _nonStriker?['id']?.toString(),
      onBatterSelected: (p, strikerFlag) => _chooseNextBatter(
        pId: p['id'].toString(),
        pName: p['name']?.toString() ?? 'Player',
        pCode: p['code']?.toString() ?? 'PX-IND',
        p: p,
        isStriker: strikerFlag,
      ),
    );
  }

  void _openSelectBowlerSheet() {
    CricketPlayerSelectionSheets.openSelectBowlerSheet(
      context: context,
      isFirstInnings: _activeInnings == 'INNINGS_1',
      homeTeamId: _homeTeamId,
      homeTeamName: _homeTeamName,
      awayTeamId: _awayTeamId,
      awayTeamName: _awayTeamName,
      explicitBowlingTeamId: _currentBowlingTeamId,
      explicitBowlingTeamName: _currentBowlingTeamName,
      registeredPlayers: _registeredPlayers,
      currentBowlerId: _bowler?['id']?.toString(),
      onBowlerSelected: (b) => setState(() => _bowler = b),
    );
  }

  void _openWicketSheet() {
    CricketWicketSheet.openWicketSheet(
      context: context,
      striker: _striker,
      nonStriker: _nonStriker,
      bowler: _bowler,
      onConfirmWicket: ({
        required bool isStrikerDismissed,
        required String dismissedName,
        required String? dismissedBatterId,
        required String wicketType,
        required String bowlerName,
        required String bowlerId,
        required String fielder,
      }) {
        setState(() {
          _lastWicketInfo = {
            'name': dismissedName,
            'id': dismissedBatterId,
            'wicketType': wicketType,
            'bowler': bowlerName,
            'isStriker': isStrikerDismissed,
            'time': DateTime.now(),
          };
          if (isStrikerDismissed) {
            _striker = null;
          } else {
            _nonStriker = null;
          }
        });

        _sendScoringEvent(
          eventType: 'WICKET',
          eventValue: 0,
          extraMetadata: {
            'dismissedBatter': dismissedName,
            'dismissedBatterId': dismissedBatterId,
            'isStriker': isStrikerDismissed,
            'wicketType': wicketType,
            'bowler': bowlerName,
            'bowlerId': bowlerId,
            if (fielder.isNotEmpty) 'fielder': fielder,
          },
        );

        try {
          final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
          remoteDs.updateActivePlayers(
            matchId: widget.matchId,
            strikerId: isStrikerDismissed ? '' : _striker?['id']?.toString(),
            nonStrikerId:
                !isStrikerDismissed ? '' : _nonStriker?['id']?.toString(),
            bowlerId: bowlerId,
            innings: _activeInnings,
          );
        } catch (_) {}

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                context.tr('🚨 WICKET! {dismissedName} out ({wicketType}). Choose next batter.', {'dismissedName': '$dismissedName', 'wicketType': '$wicketType'})),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );

        Future.delayed(const Duration(milliseconds: 350), () {
          if (mounted) {
            _openSelectBatterSheet(
              isStriker: isStrikerDismissed,
              isNewBatterAfterWicket: true,
            );
          }
        });
      },
    );
  }

  void _openBallByBallSheet() {
    CricketPlayerSelectionSheets.openBallByBallSheet(
      context: context,
      recentEvents: _recentEvents,
    );
  }

  void _openFullScorecardSheet() {
    if (_sportName.toLowerCase().contains('cricket')) {
      CricketPlayerSelectionSheets.openFullScorecardSheet(
        context: context,
        homeTeamId: _homeTeamId,
        homeTeamName: _homeTeamName,
        awayTeamId: _awayTeamId,
        awayTeamName: _awayTeamName,
        homeScore: _homeScore,
        homeWickets: _homeWickets,
        homeOvers: _homeOvers,
        awayScore: _awayScore,
        awayWickets: _awayWickets,
        awayOvers: _awayOvers,
        registeredPlayers: _registeredPlayers,
        striker: _striker,
        nonStriker: _nonStriker,
        bowler: _bowler,
      );
      return;
    }

    // Non-cricket sports (Kabaddi, Football, Basketball, etc.):
    // reuse the existing sport-specific LiveSquadScorecardSection instead of the Cricket batting/bowling sheet.
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        height: MediaQuery.of(sheetCtx).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.bar_chart_rounded,
                    color: AppColors.primary, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    sheetCtx.tr('FULL MATCH SCORECARD'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    sheetCtx.tr('Download'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () => ExcelExportSheet.show(
                    sheetCtx,
                    role: ExportDashboardRole.organizer,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(sheetCtx).pop(),
                ),
              ],
            ),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '$_homeTeamName: $_homeScore',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Text(
                    sheetCtx.tr('VS'),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '$_awayTeamName: $_awayScore',
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: LiveSquadScorecardSection(
                  sportName: _sportName,
                  homeTeamName: _homeTeamName,
                  awayTeamName: _awayTeamName,
                  homeTeamId: _homeTeamId,
                  awayTeamId: _awayTeamId,
                  activeInnings: _activeInnings,
                  striker: _striker,
                  nonStriker: _nonStriker,
                  bowler: _bowler,
                  registeredPlayers: _registeredPlayers,
                  isFullView: true,
                  onOpenFullScorecard: () => Navigator.of(sheetCtx).pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  void _openChooseBattingBowlingDialog() {
    String selectedBattingId = _currentBattingTeamId;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            final selectedBowlingId = selectedBattingId == _homeTeamId ? _awayTeamId : _homeTeamId;
            final selectedBattingName = selectedBattingId == _homeTeamId ? _homeTeamName : _awayTeamName;
            final selectedBowlingName = selectedBowlingId == _homeTeamId ? _homeTeamName : _awayTeamName;

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  const Icon(Icons.sports_cricket, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(ctx.tr('Choose Batting & Bowling'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ctx.tr('Select which team will BAT first. The other team will automatically BOWL.'),
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: selectedBattingId == _homeTeamId ? AppColors.primary : Colors.grey.shade300,
                        width: selectedBattingId == _homeTeamId ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      color: selectedBattingId == _homeTeamId ? AppColors.primary.withAlpha(15) : null,
                    ),
                    child: RadioListTile<String>(
                      title: Text(_homeTeamName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      subtitle: Text(
                        selectedBattingId == _homeTeamId ? ctx.tr('🏏 BATTING (Bowling: {awayTeamName})', {'awayTeamName': '$_awayTeamName'}) : ctx.tr('🥎 BOWLING'),
                        style: TextStyle(fontSize: 11, color: selectedBattingId == _homeTeamId ? AppColors.primary : Colors.grey),
                      ),
                      value: _homeTeamId,
                      groupValue: selectedBattingId,
                      onChanged: (val) {
                        if (val != null) setDialogState(() => selectedBattingId = val);
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: selectedBattingId == _awayTeamId ? AppColors.primary : Colors.grey.shade300,
                        width: selectedBattingId == _awayTeamId ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      color: selectedBattingId == _awayTeamId ? AppColors.primary.withAlpha(15) : null,
                    ),
                    child: RadioListTile<String>(
                      title: Text(_awayTeamName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      subtitle: Text(
                        selectedBattingId == _awayTeamId ? ctx.tr('🏏 BATTING (Bowling: {homeTeamName})', {'homeTeamName': '$_homeTeamName'}) : ctx.tr('🥎 BOWLING'),
                        style: TextStyle(fontSize: 11, color: selectedBattingId == _awayTeamId ? AppColors.primary : Colors.grey),
                      ),
                      value: _awayTeamId,
                      groupValue: selectedBattingId,
                      onChanged: (val) {
                        if (val != null) setDialogState(() => selectedBattingId = val);
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.withAlpha(15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.withAlpha(50)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, size: 16, color: Colors.blue),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            ctx.tr('Active setup: {selectedBattingName} Batting, {selectedBowlingName} Bowling', {'selectedBattingName': '$selectedBattingName', 'selectedBowlingName': '$selectedBowlingName'}),
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.blue),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: Text(ctx.tr('Cancel')),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () async {
                    Navigator.pop(dialogCtx);
                    setState(() {
                      _battingTeamId = selectedBattingId;
                      _bowlingTeamId = selectedBowlingId;
                      _striker = null;
                      _nonStriker = null;
                      _bowler = null;
                      _initializeActivePlayers();
                    });

                    try {
                      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
                      await remoteDs.updateActivePlayers(
                        matchId: widget.matchId,
                        battingTeamId: _battingTeamId,
                        bowlingTeamId: _bowlingTeamId,
                        innings: _activeInnings,
                      );
                    } catch (_) {}

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ctx.tr('✅ Set: {selectedBattingName} Batting • {selectedBowlingName} Bowling', {'selectedBattingName': '$selectedBattingName', 'selectedBowlingName': '$selectedBowlingName'})),
                          backgroundColor: AppColors.primaryGreen,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check, size: 16),
                  label: Text(ctx.tr('Confirm Choice')),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _openDeclareWinnerSheet() {
    CricketPlayerSelectionSheets.openDeclareWinnerSheet(
      context: context,
      homeTeamId: _homeTeamId,
      homeTeamName: _homeTeamName,
      awayTeamId: _awayTeamId,
      awayTeamName: _awayTeamName,
      homeScore: _homeScore,
      homeWickets: _homeWickets,
      homeOvers: _homeOvers,
      awayScore: _awayScore,
      awayWickets: _awayWickets,
      awayOvers: _awayOvers,
      isCricket: _getNormalizedSport(_sportName) == 'Cricket',
      sportName: _sportName,
      onDeclareWinner: (winnerId, resultText) async {
        setState(() => _isSaving = true);
        try {
          final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
          final isCricket = _getNormalizedSport(_sportName) == 'Cricket';
          final t1Score = isCricket
              ? '$_homeScore/$_homeWickets ($_homeOvers)'
              : '$_homeScore';
          final t2Score = isCricket
              ? '$_awayScore/$_awayWickets ($_awayOvers)'
              : '$_awayScore';

          await remoteDs.updateMatchScoreAndResult(
            matchId: widget.matchId,
            team1Id: _homeTeamId,
            team1Score: t1Score,
            team2Id: _awayTeamId,
            team2Score: t2Score,
            winnerTeamId: winnerId == 'TIED' ? null : winnerId,
            resultText: resultText,
            status: 'COMPLETED',
          );

          if (mounted) {
            setState(() {
              _statusMessage = resultText;
              _isSaving = false;
            });
            await _loadScorecard(silent: true);
            ref.invalidate(matchesListProvider);
            if (_tournamentId.isNotEmpty) {
              ref.invalidate(tournamentStandingsProvider(_tournamentId));
              ref.invalidate(pointsTableProvider(_tournamentId));
              ref.invalidate(tournamentFixturesProvider(_tournamentId));
            }
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.tr('Match finalized: {resultText}', {'resultText': '$resultText'})),
                action: SnackBarAction(
                  label: context.tr('View Performance'),
                  onPressed: () {
                    CricketPlayerSelectionSheets.openMatchPerformanceSheet(
                      context: context,
                      matchId: widget.matchId,
                      apiClient: ref.read(apiClientProvider),
                    );
                  },
                ),
                duration: const Duration(seconds: 8),
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            setState(() => _isSaving = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.tr('Failed to update result: {e}', {'e': '$e'}))),
            );
          }
        }
      },
    );
  }

  String? _resolveActiveScorerId(String targetTeamId) {
    final teamPlayers = _registeredPlayers
        .where((p) =>
            p['teamId']?.toString() == targetTeamId || targetTeamId.isEmpty)
        .toList();
    if (teamPlayers.isEmpty) return _selectedScorerId;
    if (_selectedScorerId != null &&
        teamPlayers.any((p) => p['id']?.toString() == _selectedScorerId)) {
      return _selectedScorerId;
    }
    return teamPlayers.first['id']?.toString();
  }

  void _syncSelectedScorer({required String targetTeamId}) {
    _selectedScorerId = _resolveActiveScorerId(targetTeamId);
  }

  void _selectTeam(bool isHome) {
    final targetTeamId = isHome ? _homeTeamId : _awayTeamId;
    setState(() {
      _isHomeTeamSelected = isHome;
      _syncSelectedScorer(targetTeamId: targetTeamId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isOrganizer = ref.watch(organizerAuthStateProvider).isAuthenticated;
    final normSport = _getNormalizedSport(_sportName);
    final isCricket = normSport == 'Cricket';

    return Scaffold(
      appBar: AppBar(
        title: Text(isOrganizer ? context.tr('Playxera Scoring Desk') : context.tr('Match Center')),
        actions: [
          IconButton(
            tooltip: context.tr('View Official Performances'),
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () {
              CricketPlayerSelectionSheets.openMatchPerformanceSheet(
                context: context,
                matchId: widget.matchId,
                apiClient: ref.read(apiClientProvider),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadScorecard,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Official Header Desk Card
                  MatchScoringHeaderDesk(
                    isOrganizer: isOrganizer,
                    sportName: _sportName,
                    homeTeamName: _homeTeamName,
                    awayTeamName: _awayTeamName,
                    homeTeamLogo: _homeTeamLogo,
                    awayTeamLogo: _awayTeamLogo,
                    homeScore: _homeScore,
                    homeWickets: _homeWickets,
                    homeOvers: _homeOvers,
                    awayScore: _awayScore,
                    awayWickets: _awayWickets,
                    awayOvers: _awayOvers,
                    maxOvers: _maxOvers,
                    isOverComplete: _isOverComplete,
                    matchPeriod: _matchPeriod,
                    dynamicMatchStatus: _getDynamicMatchStatus(),
                    onSportSelected: (val) {
                      setState(() {
                        _sportName = val;
                        _striker = null;
                        _nonStriker = null;
                        _bowler = null;
                        if (val == 'Cricket') {
                          _initializeActivePlayers();
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  if (isCricket) ...[
                    // Unified Side-by-Side Current Batting Team & Current Bowler
                    CricketBattingAndBowlerHeader(
                      isOrganizer: isOrganizer,
                      isFirstInnings: _activeInnings == 'INNINGS_1',
                      homeTeamName: _homeTeamName,
                      awayTeamName: _awayTeamName,
                      activeBattingTeamName: _currentBattingTeamName,
                      activeBowlingTeamName: _currentBowlingTeamName,
                      bowler: _bowler,
                      onToggleInnings: _toggleInnings,
                      onOpenSelectBowler: _openSelectBowlerSheet,
                      onChooseBattingBowling: _openChooseBattingBowlingDialog,
                    ),
                    const SizedBox(height: 12),

                    // Wicket Fallen Alert Banner
                    if (_lastWicketInfo != null ||
                        _striker == null ||
                        _nonStriker == null) ...[
                      CricketWicketFallenAlertBanner(
                        isOrganizer: isOrganizer,
                        lastWicketInfo: _lastWicketInfo,
                        isStrikerVacant: _striker == null,
                        isNonStrikerVacant: _nonStriker == null,
                        onSelectNextBatter: (isStriker) =>
                            _openSelectBatterSheet(
                          isStriker: isStriker,
                          isNewBatterAfterWicket: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Current Batters Section
                    CricketCurrentBattersSection(
                      isOrganizer: isOrganizer,
                      striker: _striker,
                      nonStriker: _nonStriker,
                      onSwapStriker: _swapStriker,
                      onOpenSelectBatter: (isStriker) =>
                          _openSelectBatterSheet(isStriker: isStriker),
                    ),
                    const SizedBox(height: 16),

                    if (isOrganizer) ...[
                      if (_isCurrentInningsOverComplete)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.amber.shade400),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.check_circle_rounded,
                                  color: Colors.amber.shade900, size: 32),
                              const SizedBox(height: 6),
                              Text(
                                _activeInnings == 'INNINGS_1'
                                    ? context.tr('1st Innings Completed ({maxOvers} / {maxOvers} ov)', {'maxOvers': '$_maxOvers'})
                                    : context.tr('2nd Innings Completed ({maxOvers} / {maxOvers} ov)', {'maxOvers': '$_maxOvers'}),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.amber.shade900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                context.tr('Scoring buttons are locked so no extra over can be added by mistake.'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 12, color: Colors.black54),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                height: 44,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _activeInnings == 'INNINGS_1'
                                        ? AppColors.primary
                                        : Colors.orange.shade800,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: _activeInnings == 'INNINGS_1'
                                      ? _toggleInnings
                                      : _openDeclareWinnerSheet,
                                  icon: Icon(
                                    _activeInnings == 'INNINGS_1'
                                        ? Icons.swap_horiz_rounded
                                        : Icons.emoji_events_rounded,
                                  ),
                                  label: Text(
                                    _activeInnings == 'INNINGS_1'
                                        ? context.tr('SWITCH TO 2ND INNINGS')
                                        : context.tr('DECLARE WINNER / END MATCH'),
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextButton.icon(
                                onPressed: _undoLastEvent,
                                icon: const Icon(Icons.undo_rounded, size: 16),
                                label: Text(context.tr('Undo Last Ball')),
                              ),
                            ],
                          ),
                        )
                      else
                        CricketQuickKeypad(
                          isSaving: _isSaving,
                          recentEvents: _recentEvents,
                          onSendScoringEvent: _sendScoringEvent,
                          onUndoLastEvent: _undoLastEvent,
                          onOpenWicketSheet: _openWicketSheet,
                          onOpenBallByBall: _openBallByBallSheet,
                          onOpenFullScorecard: _openFullScorecardSheet,
                          onOpenDeclareWinner: _openDeclareWinnerSheet,
                          onSyncNow: _loadScorecard,
                        ),
                    ],
                  ] else ...[
                    TailoredSportScoringPanel(
                      spec: SportScoringRegistry.resolve(_sportName),
                      isOrganizer: isOrganizer,
                      isHomeTeamSelected: _isHomeTeamSelected,
                      homeTeamName: _homeTeamName,
                      awayTeamName: _awayTeamName,
                      homeTeamId: _homeTeamId,
                      awayTeamId: _awayTeamId,
                      registeredPlayers: _registeredPlayers,
                      selectedScorerId: _selectedScorerId,
                      matchPeriod: _matchPeriod,
                      onTeamSelected: _selectTeam,
                      onPeriodChanged: (p) => setState(() => _matchPeriod = p),
                      onScorerChanged: (id) =>
                          setState(() => _selectedScorerId = id),
                      onSendScoringEvent: ({
                        required String eventType,
                        required int eventValue,
                      }) =>
                          _sendScoringEvent(
                              eventType: eventType, eventValue: eventValue),
                      onUndoLastEvent: _undoLastEvent,
                    ),
                  ],
                  if (isOrganizer &&
                      _getNormalizedSport(_sportName) != 'Cricket') ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _openDeclareWinnerSheet,
                        icon: const Icon(Icons.emoji_events_rounded),
                        label: Text(
                          context.tr('DECLARE WINNER / END MATCH'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  LiveSquadScorecardSection(
                    sportName: _sportName,
                    homeTeamName: _homeTeamName,
                    awayTeamName: _awayTeamName,
                    homeTeamId: _homeTeamId,
                    awayTeamId: _awayTeamId,
                    activeInnings: _activeInnings,
                    striker: _striker,
                    nonStriker: _nonStriker,
                    bowler: _bowler,
                    registeredPlayers: _registeredPlayers,
                    onOpenFullScorecard: _openFullScorecardSheet,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }
}
