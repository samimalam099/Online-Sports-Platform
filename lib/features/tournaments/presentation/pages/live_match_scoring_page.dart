import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../organizer/presentation/providers/organizer_auth_providers.dart';
import '../providers/tournament_providers.dart';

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
  String _homeTeamId = '';
  String _awayTeamId = '';

  int _homeScore = 0;
  int _homeWickets = 0;
  String _homeOvers = '0.0';

  int _awayScore = 0;
  int _awayWickets = 0;
  String _awayOvers = '0.0';

  // Sport-specific state
  bool _isHomeTeamSelected = true;
  String _activeInnings = 'INNINGS_1';
  String _matchPeriod = '1st Half';
  String _scorecardViewTeamId = '';

  // Active Players State
  Map<String, dynamic>? _striker;
  Map<String, dynamic>? _nonStriker;
  Map<String, dynamic>? _bowler;
  Map<String, dynamic>? _lastWicketInfo;

  List<Map<String, dynamic>> _registeredPlayers = [];
  List<Map<String, dynamic>> _recentEvents = [];
  String? _lastEventId;
  String? _selectedScorerId;

  String _getNormalizedSport(String raw) {
    final s = raw.toLowerCase().trim();
    if (s.contains('cricket')) return 'Cricket';
    if (s.contains('foot') || s.contains('soccer')) return 'Football';
    if (s.contains('basket')) return 'Basketball';
    if (s.contains('badminton')) return 'Badminton';
    if (s.contains('tennis')) return 'Tennis';
    if (s.contains('volley')) return 'Volleyball';
    if (s.contains('kabaddi')) return 'Kabaddi';
    if (s.contains('table') || s.contains('ping')) return 'Table Tennis';
    if (s.contains('hockey')) return 'Hockey';
    return 'Cricket';
  }

  String _getSportEmoji(String sport) {
    final s = sport.toLowerCase();
    if (s.contains('cricket')) return '🏏';
    if (s.contains('foot') || s.contains('soccer')) return '⚽';
    if (s.contains('basket')) return '🏀';
    if (s.contains('badminton')) return '🏸';
    if (s.contains('tennis')) return '🎾';
    if (s.contains('volley')) return '🏐';
    if (s.contains('kabaddi')) return '🤼';
    if (s.contains('table') || s.contains('ping')) return '🏓';
    if (s.contains('hockey')) return '🏑';
    return '🎯';
  }

  @override
  void initState() {
    super.initState();
    _loadScorecard();
  }

  Future<void> _loadScorecard() async {
    setState(() => _isLoading = true);
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      final scorecard = await remoteDs.getLiveScorecard(widget.matchId);

      if (!mounted) return;

      final score = scorecard['score'] is Map ? scorecard['score'] as Map : {};
      final teams = scorecard['teams'] is List ? scorecard['teams'] as List : [];
      final players = scorecard['players'] is List ? scorecard['players'] as List : [];
      final recentEvents = scorecard['recentEvents'] is List ? scorecard['recentEvents'] as List : [];

      setState(() {
        final rawSport = (scorecard['sportName'] ?? scorecard['sport']?['name'] ?? scorecard['sport']?['title'] ?? '').toString();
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
        _statusMessage = (score['statusText'] ?? scorecard['status'] ?? 'Live Match').toString();

        if (teams.isNotEmpty && teams[0] is Map) {
          _homeTeamName = (teams[0]['name'] ?? 'Home Team').toString();
          _homeTeamId = (teams[0]['id'] ?? '').toString();
        }
        if (teams.length > 1 && teams[1] is Map) {
          _awayTeamName = (teams[1]['name'] ?? 'Away Team').toString();
          _awayTeamId = (teams[1]['id'] ?? '').toString();
        }

        _registeredPlayers = players.map((p) => Map<String, dynamic>.from(p as Map)).toList();
        _recentEvents = recentEvents.map((e) => Map<String, dynamic>.from(e as Map)).toList();

        if (_recentEvents.isNotEmpty) {
          _lastEventId = _recentEvents.first['id']?.toString();
        }

        final activeState = scorecard['activeState'] is Map
            ? scorecard['activeState'] as Map<String, dynamic>
            : scorecard['activePlayerState'] is Map
                ? scorecard['activePlayerState'] as Map<String, dynamic>
                : null;

        if (activeState != null && activeState['innings'] != null && activeState['innings'].toString().isNotEmpty) {
          _activeInnings = activeState['innings'].toString();
        } else if (_awayScore > 0 || _awayWickets > 0 || (_awayOvers != '0.0' && _awayOvers != '0')) {
          _activeInnings = 'INNINGS_2';
        }
        _isHomeTeamSelected = (_activeInnings == 'INNINGS_1');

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
            _striker!['sr'] = (updatedS['strikeRate'] as num?)?.toDouble() ?? 0.0;
          }
        }
        if (_nonStriker != null) {
          final nsId = _nonStriker!['id']?.toString();
          final updatedNS = _registeredPlayers.firstWhere(
            (p) => p['id']?.toString() == nsId || p['name'] == _nonStriker!['name'],
            orElse: () => {},
          );
          if (updatedNS.isNotEmpty) {
            _nonStriker!['runs'] = ((updatedNS['runs'] ?? 0) as num).toInt();
            _nonStriker!['balls'] = ((updatedNS['balls'] ?? 0) as num).toInt();
            _nonStriker!['fours'] = ((updatedNS['fours'] ?? 0) as num).toInt();
            _nonStriker!['sixes'] = ((updatedNS['sixes'] ?? 0) as num).toInt();
            _nonStriker!['sr'] = (updatedNS['strikeRate'] as num?)?.toDouble() ?? 0.0;
          }
        }
        if (_bowler != null) {
          final bId = _bowler!['id']?.toString();
          final updatedB = _registeredPlayers.firstWhere(
            (p) => p['id']?.toString() == bId || p['name'] == _bowler!['name'],
            orElse: () => {},
          );
          if (updatedB.isNotEmpty) {
            _bowler!['overs'] = (updatedB['overs'] ?? updatedB['oversText'] ?? '0.0').toString();
            _bowler!['runs'] = ((updatedB['runsConceded'] ?? updatedB['runs'] ?? 0) as num).toInt();
            _bowler!['wickets'] = ((updatedB['wicketsTaken'] ?? updatedB['wickets'] ?? 0) as num).toInt();
            _bowler!['economy'] = (updatedB['economy'] as num?)?.toDouble() ?? 0.0;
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
    if (lowerStatus.contains('completed') || lowerStatus.contains('won') || lowerStatus.contains('tied') || lowerStatus.contains('finished')) {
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

    final isLegal = extraType != 'WIDE' && extraType != 'NO_BALL';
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
        final idx = _registeredPlayers.indexWhere((p) => p['id']?.toString() == bId);
        if (idx != -1) {
          _registeredPlayers[idx]['overs'] = newOversStr;
          _registeredPlayers[idx]['runsConceded'] = newRuns;
          _registeredPlayers[idx]['runs'] = newRuns;
          _registeredPlayers[idx]['wicketsTaken'] = newWickets;
          _registeredPlayers[idx]['wickets'] = newWickets;
          _registeredPlayers[idx]['economy'] = double.parse(newEconomy.toStringAsFixed(2));
        }
      }
    });
  }

  void _initializeActivePlayers([Map<String, dynamic>? activeState]) {
    if (_registeredPlayers.isEmpty) return;

    final isFirstInnings = _activeInnings == 'INNINGS_1';
    final activeBattingTeamId = isFirstInnings ? _homeTeamId : _awayTeamId;
    final activeBowlingTeamId = isFirstInnings ? _awayTeamId : _homeTeamId;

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
        final found = battingTeamPlayers.firstWhere((p) => p['id']?.toString() == sId || p['name'] == sId, orElse: () => {});
        if (found.isNotEmpty) {
          final pId = found['id'].toString();
          final shortCode = pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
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
        final found = battingTeamPlayers.firstWhere((p) => p['id']?.toString() == nsId || p['name'] == nsId, orElse: () => {});
        if (found.isNotEmpty) {
          final pId = found['id'].toString();
          final shortCode = pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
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
        final found = bowlingTeamPlayers.firstWhere((p) => p['id']?.toString() == bId || p['name'] == bId, orElse: () => {});
        if (found.isNotEmpty) {
          final pId = found['id'].toString();
          final shortCode = pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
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
      final shortCode = pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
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
      final shortCode = pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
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
      final shortCode = pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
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
    setState(() => _isSaving = true);
    final clientEventId = '${widget.matchId}_${DateTime.now().millisecondsSinceEpoch}';

    final normSport = _getNormalizedSport(_sportName);
    final isCricket = normSport == 'Cricket';
    final bool targetIsHome = isHome ?? (isCricket ? (_activeInnings == 'INNINGS_1') : _isHomeTeamSelected);
    final String targetTeamId = targetIsHome ? _homeTeamId : _awayTeamId;

    final metadata = <String, dynamic>{
      if (extraType != null) 'extraType': extraType,
      if (extraMetadata != null) ...extraMetadata,
      'teamType': targetIsHome ? 'HOME' : 'AWAY',
      'isAway': !targetIsHome,
      'sport': _sportName,
      'period': isCricket ? _activeInnings : _matchPeriod,
      'strikerId': _striker?['id'],
      'nonStrikerId': _nonStriker?['id'],
      'bowlerId': _bowler?['id'],
    };

    try {
      final String? activePlayerId = isCricket
          ? (_striker != null ? _striker!['id']?.toString() : null)
          : _selectedScorerId;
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

      // Update local player stats dynamically
      if (isCricket) {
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
          final fours = eventValue == 4 ? (_striker!['fours'] as int) + 1 : (_striker!['fours'] as int);
          final sixes = eventValue == 6 ? (_striker!['sixes'] as int) + 1 : (_striker!['sixes'] as int);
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
          if (res['eventId'] != null) {
            _lastEventId = res['eventId'].toString();
          }
        });
      } else {
        await _loadScorecard();
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Scoring event ($eventType +$eventValue) published!'),
          backgroundColor: AppColors.primaryGreen,
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to publish score: $e'),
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
        const SnackBar(content: Text('No recent scoring event to undo')),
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
        const SnackBar(
          content: Text('Last ball reversed successfully!'),
          backgroundColor: Colors.orange,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Undo failed: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // Bottom Sheets
  Future<void> _chooseNextBatter({
    required String pId,
    required String pName,
    required String pCode,
    required Map<String, dynamic> p,
    required bool isStriker,
    required BuildContext ctx,
  }) async {
    Navigator.pop(ctx);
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
        'bowlerId': _bowler?['id'],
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
      );
    } catch (_) {}

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ $pName is now at the crease (${isStriker ? "Striker" : "Non-Striker"})'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );
    }
  }

  void _openSelectBatterSheet({required bool isStriker, bool isNewBatterAfterWicket = false}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final isFirstInnings = _activeInnings == 'INNINGS_1';
        final activeBattingTeamId = isFirstInnings ? _homeTeamId : _awayTeamId;
        final activeBattingTeamName = isFirstInnings ? _homeTeamName : _awayTeamName;
        final battingTeamPlayers = _registeredPlayers
            .where((p) => p['teamId'] == activeBattingTeamId || activeBattingTeamId.isEmpty)
            .toList();
        final displayList = battingTeamPlayers.isNotEmpty ? battingTeamPlayers : _registeredPlayers;

        return Container(
          padding: const EdgeInsets.all(16),
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isNewBatterAfterWicket ? Colors.red.withAlpha(25) : AppColors.primary.withAlpha(25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          isNewBatterAfterWicket ? Icons.person_add_alt_1_rounded : Icons.sports_cricket_rounded,
                          color: isNewBatterAfterWicket ? Colors.red : AppColors.primary,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isNewBatterAfterWicket
                            ? 'SELECT NEXT INCOMING BATTER'
                            : (isStriker ? 'SELECT STRIKER BATTER' : 'SELECT NON-STRIKER BATTER'),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                          color: isNewBatterAfterWicket ? Colors.red : null,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Text(
                'Showing registered squad for $activeBattingTeamName • Tap to send in batter',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const Divider(),
              Expanded(
                child: displayList.isEmpty
                    ? const Center(child: Text('No registered batters found for this team'))
                    : ListView.builder(
                        itemCount: displayList.length,
                        itemBuilder: (context, index) {
                          final p = displayList[index];
                          final pId = p['id'].toString();
                          final pName = p['name']?.toString() ?? 'Player ${index + 1}';
                          final pRole = p['role']?.toString() ?? 'Batter';
                          final pCode = p['code']?.toString() ?? 'PX-IND-${pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase()}';
                          final isCurrentStriker = _striker?['id'] == pId;
                          final isCurrentNonStriker = _nonStriker?['id'] == pId;
                          final isOut = p['isOut'] == true;
                          final isCurrentlyAtCrease = isCurrentStriker || isCurrentNonStriker;
                          final isAvailable = !isOut && !isCurrentlyAtCrease;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            color: isOut
                                ? Colors.red.withAlpha(10)
                                : isCurrentlyAtCrease
                                    ? AppColors.primary.withAlpha(15)
                                    : Colors.green.withAlpha(10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: isOut
                                    ? Colors.red.withAlpha(40)
                                    : isCurrentlyAtCrease
                                        ? AppColors.primary.withAlpha(50)
                                        : Colors.green.withAlpha(50),
                              ),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isOut
                                    ? Colors.red.withAlpha(30)
                                    : isCurrentlyAtCrease
                                        ? AppColors.primary.withAlpha(30)
                                        : Colors.green.withAlpha(30),
                                child: Text(
                                  isOut ? '✕' : pName.substring(0, 1).toUpperCase(),
                                  style: TextStyle(
                                    color: isOut
                                        ? Colors.red
                                        : isCurrentlyAtCrease
                                            ? AppColors.primary
                                            : Colors.green.shade800,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      pName,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: isOut ? Colors.grey : null,
                                        decoration: isOut ? TextDecoration.lineThrough : null,
                                      ),
                                    ),
                                  ),
                                  if (isOut)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade100,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: Colors.red.shade300),
                                      ),
                                      child: Text(
                                        (p['dismissalText'] ?? 'OUT').toString().toUpperCase(),
                                        style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Colors.red.shade900),
                                      ),
                                    )
                                  else
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade50,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: Colors.blue.shade200),
                                      ),
                                      child: Text(
                                        pRole.toUpperCase(),
                                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
                                      ),
                                    ),
                                ],
                              ),
                              subtitle: Text(
                                isOut
                                    ? 'Dismissed • ${p['runs'] ?? 0} runs (${p['balls'] ?? 0} balls)'
                                    : 'ID: $pCode • ${p['teamName'] ?? "Squad"}',
                                style: TextStyle(fontSize: 10, color: isOut ? Colors.red.shade700 : Colors.grey),
                              ),
                              trailing: isOut
                                  ? const Chip(
                                      label: Text('DISMISSED', style: TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold)),
                                      backgroundColor: Colors.red,
                                    )
                                  : isCurrentStriker
                                      ? const Chip(label: Text('⭐ Striker', style: TextStyle(fontSize: 9, color: Colors.white)), backgroundColor: AppColors.primary)
                                      : isCurrentNonStriker
                                          ? const Chip(label: Text('Non-Striker', style: TextStyle(fontSize: 9)))
                                          : ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppColors.primaryGreen,
                                                foregroundColor: Colors.white,
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                minimumSize: Size.zero,
                                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              ),
                                              onPressed: () => _chooseNextBatter(
                                                pId: pId,
                                                pName: pName,
                                                pCode: pCode,
                                                p: p,
                                                isStriker: isStriker,
                                                ctx: ctx,
                                              ),
                                              icon: const Icon(Icons.sports_cricket_rounded, size: 12),
                                              label: const Text('Send In', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                            ),
                              onTap: isAvailable
                                  ? () => _chooseNextBatter(
                                        pId: pId,
                                        pName: pName,
                                        pCode: pCode,
                                        p: p,
                                        isStriker: isStriker,
                                        ctx: ctx,
                                      )
                                  : null,
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openSelectBowlerSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final isFirstInnings = _activeInnings == 'INNINGS_1';
        final activeBowlingTeamId = isFirstInnings ? _awayTeamId : _homeTeamId;
        final activeBowlingTeamName = isFirstInnings ? _awayTeamName : _homeTeamName;
        final bowlingTeamPlayers = _registeredPlayers
            .where((p) => p['teamId'] == activeBowlingTeamId || activeBowlingTeamId.isEmpty)
            .toList();
        final displayList = bowlingTeamPlayers.isNotEmpty ? bowlingTeamPlayers : _registeredPlayers;

        return Container(
          padding: const EdgeInsets.all(16),
          height: MediaQuery.of(context).size.height * 0.65,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('SELECT BOWLER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Text(
                'Showing registered squad for $activeBowlingTeamName',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const Divider(),
              Expanded(
                child: displayList.isEmpty
                    ? const Center(child: Text('No registered bowlers found for bowling team'))
                    : ListView.builder(
                        itemCount: displayList.length,
                        itemBuilder: (context, index) {
                          final p = displayList[index];
                          final pId = p['id'].toString();
                          final pName = p['name']?.toString() ?? 'Bowler ${index + 1}';
                          final pRole = p['role']?.toString() ?? 'Bowler';
                          final pCode = p['code']?.toString() ?? 'PX-IND-${pId.substring(0, 4).toUpperCase()}';
                          final isCurrentBowler = _bowler?['id'] == pId;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            color: isCurrentBowler ? Colors.orange.withAlpha(15) : null,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.orange.withAlpha(30),
                                child: Text(pName.substring(0, 1).toUpperCase(), style: const TextStyle(color: Colors.orange)),
                              ),
                              title: Row(
                                children: [
                                  Expanded(child: Text(pName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade50,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: Colors.orange.shade200),
                                    ),
                                    child: Text(
                                      pRole.toUpperCase(),
                                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.orange.shade900),
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Text('ID: $pCode • ${p['teamName'] ?? "Squad"}'),
                              trailing: isCurrentBowler
                                  ? const Chip(label: Text('⚾ Bowler', style: TextStyle(fontSize: 9, color: Colors.white)), backgroundColor: Colors.orange)
                                  : const Icon(Icons.add_circle_outline_rounded, color: Colors.orange),
                              onTap: () {
                                setState(() {
                                  _bowler = {
                                    'id': pId,
                                    'name': pName,
                                    'code': pCode,
                                    'overs': p['overs'] ?? '0.0',
                                    'runs': p['runsConceded'] ?? p['runs'] ?? 0,
                                    'wickets': p['wicketsTaken'] ?? p['wickets'] ?? 0,
                                    'economy': (p['economy'] as num?)?.toDouble() ?? 0.0,
                                  };
                                });
                                Navigator.pop(ctx);
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openWicketSheet() {
    String selectedDismissed = _striker?['name'] ?? 'Striker';
    bool isStrikerDismissed = true;
    String wicketType = 'Bowled';
    final fielderController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.red.withAlpha(25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.cancel_rounded, color: Colors.red, size: 20),
                        ),
                        const SizedBox(width: 8),
                        const Text('WICKET / DISMISSAL FLOW',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.red)),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // 1. Who got out?
                    const Text('1. Which batter got out? (Kaun Out Hua):',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: Text(
                              'Striker: ${_striker?['name'] ?? "Striker"}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            selected: isStrikerDismissed,
                            selectedColor: Colors.red.withAlpha(35),
                            onSelected: (val) {
                              setSheetState(() {
                                isStrikerDismissed = true;
                                selectedDismissed = _striker?['name'] ?? 'Striker';
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: Text(
                              'Non-Striker: ${_nonStriker?['name'] ?? "Non-Striker"}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            selected: !isStrikerDismissed,
                            selectedColor: Colors.red.withAlpha(35),
                            onSelected: (val) {
                              setSheetState(() {
                                isStrikerDismissed = false;
                                selectedDismissed = _nonStriker?['name'] ?? 'Non-Striker';
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // 2. Wicket Type
                    const Text('2. Dismissal Type (Out Ka Type):',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: ['Bowled', 'Caught', 'LBW', 'Run Out', 'Stumped', 'Hit Wicket', 'Retired Out'].map((type) {
                        final isSel = wicketType == type;
                        return ChoiceChip(
                          label: Text(type, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                          selected: isSel,
                          selectedColor: Colors.red.withAlpha(35),
                          onSelected: (val) => setSheetState(() => wicketType = type),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    // 3. Fielder / Helper info for Caught, Run Out, Stumped
                    if (wicketType == 'Caught' || wicketType == 'Run Out' || wicketType == 'Stumped') ...[
                      Text(
                        wicketType == 'Caught'
                            ? '3. Catch Taken By (Fielder):'
                            : wicketType == 'Run Out'
                                ? '3. Run Out Executed By (Fielder):'
                                : '3. Stumped By (Wicket Keeper):',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: fielderController,
                        decoration: InputDecoration(
                          hintText: 'Enter fielder or keeper name...',
                          prefixIcon: const Icon(Icons.sports_handball_rounded, size: 18),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // 4. Confirm Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          final dismissedBatterId = isStrikerDismissed
                              ? (_striker != null ? _striker!['id']?.toString() : null)
                              : (_nonStriker != null ? _nonStriker!['id']?.toString() : null);
                          final dismissedName = selectedDismissed;
                          final fielder = fielderController.text.trim();

                          // Record wicket alert banner and clear dismissed batter
                          setState(() {
                            _lastWicketInfo = {
                              'name': dismissedName,
                              'id': dismissedBatterId,
                              'wicketType': wicketType,
                              'bowler': _bowler?['name'] ?? '',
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
                              'bowler': _bowler?['name'] ?? '',
                              'bowlerId': _bowler?['id'] ?? '',
                              if (fielder.isNotEmpty) 'fielder': fielder,
                            },
                          );

                          // Sync active players on backend (clear dismissed player)
                          try {
                            final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
                            remoteDs.updateActivePlayers(
                              matchId: widget.matchId,
                              strikerId: isStrikerDismissed ? '' : _striker?['id']?.toString(),
                              nonStrikerId: !isStrikerDismissed ? '' : _nonStriker?['id']?.toString(),
                              bowlerId: _bowler?['id']?.toString(),
                              innings: _activeInnings,
                            );
                          } catch (_) {}

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('🚨 WICKET! $dismissedName out ($wicketType). Choose next batter.'),
                              backgroundColor: Colors.red,
                              duration: const Duration(seconds: 4),
                            ),
                          );

                          // Automatically open next incoming batter sheet
                          Future.delayed(const Duration(milliseconds: 350), () {
                            if (mounted) {
                              _openSelectBatterSheet(isStriker: isStrikerDismissed, isNewBatterAfterWicket: true);
                            }
                          });
                        },
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: Text('Confirm Wicket ($selectedDismissed Out)',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openBallByBallSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(16),
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('BALL-BY-BALL MATCH STREAM', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: _recentEvents.isEmpty
                    ? const Center(child: Text('No match events recorded yet'))
                    : ListView.builder(
                        itemCount: _recentEvents.length,
                        itemBuilder: (ctx, index) {
                          final evt = _recentEvents[index];
                          final type = (evt['eventType'] ?? '').toString();
                          final val = evt['eventValue'] ?? 0;
                          final period = (evt['period'] ?? '').toString();
                          final meta = evt['metadata'] is Map ? evt['metadata'] as Map : {};

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              dense: true,
                              leading: CircleAvatar(
                                radius: 14,
                                backgroundColor: type == 'WICKET'
                                    ? Colors.red
                                    : type == 'SIX' || type == 'FOUR'
                                        ? AppColors.primaryGreen
                                        : Colors.blue,
                                child: Text(
                                  type == 'WICKET' ? 'W' : '$val',
                                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ),
                              title: Text('$type (+$val runs) • $period', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              subtitle: Text('Details: ${meta['extraType'] ?? meta['wicketType'] ?? "Standard delivery"}'),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOrganizer = ref.watch(organizerAuthStateProvider).isAuthenticated;
    final normSport = _getNormalizedSport(_sportName);
    final isCricket = normSport == 'Cricket';
    final isFootball = normSport == 'Football';
    final isBasketball = normSport == 'Basketball';
    final isBadmintonOrTennis = normSport == 'Badminton' || normSport == 'Tennis' || normSport == 'Volleyball' || normSport == 'Table Tennis';
    final isKabaddi = normSport == 'Kabaddi';

    return Scaffold(
      appBar: AppBar(
        title: Text(isOrganizer ? 'Playxera Scoring Desk' : 'Match Center'),
        actions: [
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
                  _buildHeaderDeskCard(isOrganizer),
                  const SizedBox(height: 16),

                  if (isCricket) ...[
                    // 1. Unified Side-by-Side Current Batting Team & Current Bowler
                    _buildCricketBattingAndBowlerHeader(isOrganizer),
                    const SizedBox(height: 12),

                    // Wicket Fallen Alert Banner (Highlighted whenever a wicket falls or batter is vacant)
                    if (_lastWicketInfo != null || _striker == null || _nonStriker == null) ...[
                      _buildWicketFallenAlertBanner(isOrganizer),
                      const SizedBox(height: 12),
                    ],

                    // 2. Current Batters Section
                    _buildCurrentBattersSection(isOrganizer),
                    const SizedBox(height: 16),

                    if (isOrganizer) ...[
                      // 4. Quick Scoring Controls
                      _buildQuickScoringSection(),
                      const SizedBox(height: 16),

                      // 5. Extras Controls
                      _buildExtrasSection(),
                      const SizedBox(height: 16),

                      // 6. Wicket Button
                      _buildWicketSection(),
                      const SizedBox(height: 16),

                      // 7. This Over Stream & Undo
                      _buildThisOverSection(),
                      const SizedBox(height: 16),

                      // 8. More Options / Bottom Sheets
                      _buildMoreSection(),
                      const SizedBox(height: 16),

                      // 9. Publish Score Update
                      _buildPublishButton(),
                    ],
                  ] else if (isFootball) ...[
                    _buildFootballScoringSection(isOrganizer),
                    const SizedBox(height: 16),
                    _buildPublishButton(),
                  ] else if (isBasketball) ...[
                    _buildBasketballScoringSection(isOrganizer),
                    const SizedBox(height: 16),
                    _buildPublishButton(),
                  ] else if (isBadmintonOrTennis) ...[
                    _buildBadmintonTennisScoringSection(isOrganizer),
                    const SizedBox(height: 16),
                    _buildPublishButton(),
                  ] else if (isKabaddi) ...[
                    _buildKabaddiScoringSection(isOrganizer),
                    const SizedBox(height: 16),
                    _buildPublishButton(),
                  ] else ...[
                    _buildGeneralScoringSection(isOrganizer),
                    const SizedBox(height: 16),
                    _buildPublishButton(),
                  ],
                  const SizedBox(height: 20),
                  _buildLiveSquadScorecardSection(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderDeskCard(bool isOrganizer) {
    final normSport = _getNormalizedSport(_sportName);
    final isCricket = normSport == 'Cricket';
    final isFootball = normSport == 'Football';
    final isBasketball = normSport == 'Basketball';
    final isBadmintonOrTennis = normSport == 'Badminton' || normSport == 'Tennis' || normSport == 'Volleyball' || normSport == 'Table Tennis';

    return Card(
      color: Colors.blue.shade900,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isOrganizer ? 'OFFICIAL PLAYXERA SCORING DESK' : 'LIVE MATCH SCORECARD',
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.amber, letterSpacing: 0.8),
                ),
                PopupMenuButton<String>(
                  onSelected: (val) {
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
                  color: const Color(0xFF1E293B),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.withAlpha(90)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${_getSportEmoji(_sportName)} $_sportName',
                          style: const TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_drop_down, color: Colors.amber, size: 16),
                      ],
                    ),
                  ),
                  itemBuilder: (ctx) => [
                    'Cricket',
                    'Football',
                    'Basketball',
                    'Badminton',
                    'Tennis',
                    'Volleyball',
                    'Kabaddi',
                    'General',
                  ].map((s) => PopupMenuItem(
                    value: s,
                    child: Text('${_getSportEmoji(s)} $s', style: const TextStyle(color: Colors.white, fontSize: 12)),
                  )).toList(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        _homeTeamName,
                        style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isCricket
                            ? '$_homeScore/$_homeWickets'
                            : '$_homeScore',
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      if (isCricket)
                        Text('($_homeOvers ov)', style: const TextStyle(fontSize: 11, color: Colors.white70))
                      else
                        Text(
                          isFootball ? 'Goals' : (isBasketball ? 'Points' : (isBadmintonOrTennis ? 'Points' : 'Points')),
                          style: const TextStyle(fontSize: 10, color: Colors.white60),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      const Text('VS', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.amber)),
                      if (!isCricket) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(25),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _matchPeriod,
                            style: const TextStyle(fontSize: 9.5, color: Colors.white70, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        _awayTeamName,
                        style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isCricket
                            ? '$_awayScore/$_awayWickets'
                            : '$_awayScore',
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      if (isCricket)
                        Text('($_awayOvers ov)', style: const TextStyle(fontSize: 11, color: Colors.white70))
                      else
                        Text(
                          isFootball ? 'Goals' : (isBasketball ? 'Points' : (isBadmintonOrTennis ? 'Points' : 'Points')),
                          style: const TextStyle(fontSize: 10, color: Colors.white60),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.amber.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _getDynamicMatchStatus(),
                style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.amberAccent, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentBattersSection(bool isOrganizer) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('CURRENT BATTERS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.6)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _buildBatterCard(batter: _striker, isStriker: true, isOrganizer: isOrganizer)),
            const SizedBox(width: 8),
            Expanded(child: _buildBatterCard(batter: _nonStriker, isStriker: false, isOrganizer: isOrganizer)),
          ],
        ),
        if (isOrganizer) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openSelectBatterSheet(isStriker: true),
                  icon: const Icon(Icons.person_add_rounded, size: 14),
                  label: const Text('Change Striker', style: TextStyle(fontSize: 11)),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _swapStriker,
                child: const Text('Swap ⇄', style: TextStyle(fontSize: 11)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openSelectBatterSheet(isStriker: false),
                  icon: const Icon(Icons.person_add_rounded, size: 14),
                  label: const Text('Change Non-Striker', style: TextStyle(fontSize: 11)),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildWicketFallenAlertBanner(bool isOrganizer) {
    final dismissedName = _lastWicketInfo?['name'] ?? 'Batter';
    final wicketType = _lastWicketInfo?['wicketType'] ?? 'Out';
    final bowlerName = _lastWicketInfo?['bowler'] ?? '';
    final isStrikerVacant = _striker == null;
    final isNonStrikerVacant = _nonStriker == null;

    if (!isStrikerVacant && !isNonStrikerVacant && _lastWicketInfo == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade900.withAlpha(35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade400, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.warning_rounded, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🚨 WICKET HAS FALLEN! (विकेट गिर गया)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.redAccent),
                    ),
                    if (_lastWicketInfo != null)
                      Text(
                        '$dismissedName OUT ($wicketType${bowlerName.isNotEmpty ? " • b $bowlerName" : ""})',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (isOrganizer && (isStrikerVacant || isNonStrikerVacant)) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  _openSelectBatterSheet(
                    isStriker: isStrikerVacant,
                    isNewBatterAfterWicket: true,
                  );
                },
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                label: Text(
                  isStrikerVacant ? 'CHOOSE NEXT STRIKER BATTER 🏏' : 'CHOOSE NEXT NON-STRIKER BATTER 🏏',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBatterCard({required Map<String, dynamic>? batter, required bool isStriker, required bool isOrganizer}) {
    if (batter == null) {
      // WICKET FALLEN / VACANT BATTER SLOT - HIGHLIGHT CLEARLY IN RED!
      return Card(
        elevation: 2,
        color: Colors.red.withAlpha(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Colors.red, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: isOrganizer ? () => _openSelectBatterSheet(isStriker: isStriker, isNewBatterAfterWicket: true) : null,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isStriker ? '⭐ STRIKER OUT' : 'NON-STRIKER OUT',
                        style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                    const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 16),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Wicket Fallen!',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.red),
                ),
                const SizedBox(height: 2),
                Text(
                  isOrganizer ? 'Tap to choose next batter' : 'Awaiting next batter',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
                if (isOrganizer) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_add_alt_1_rounded, color: Colors.white, size: 13),
                        SizedBox(width: 4),
                        Text(
                          'Choose Batter',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    final name = batter['name'] ?? (isStriker ? 'Select Striker' : 'Select Non-Striker');
    final code = batter['code'] ?? 'ID: PX-IND-XXXX';
    final runs = batter['runs'] ?? 0;
    final balls = batter['balls'] ?? 0;
    final fours = batter['fours'] ?? 0;
    final sixes = batter['sixes'] ?? 0;
    final sr = batter['sr'] ?? 0.0;

    return Card(
      elevation: isStriker ? 2 : 0,
      color: isStriker ? AppColors.primary.withAlpha(12) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isStriker ? AppColors.primary : Colors.grey.shade300),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isOrganizer ? () => _openSelectBatterSheet(isStriker: isStriker) : null,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(isStriker ? '⭐ STRIKER' : 'NON-STRIKER', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: isStriker ? AppColors.primary : Colors.grey)),
                ],
              ),
              const SizedBox(height: 4),
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), overflow: TextOverflow.ellipsis),
              Text(code, style: const TextStyle(fontSize: 9.5, color: Colors.grey)),
              const SizedBox(height: 6),
              Text('$runs Runs ($balls Balls)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primaryGreen)),
              Text('$fours × 4  •  $sixes × 6  •  SR: $sr', style: const TextStyle(fontSize: 9.5, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCricketBattingAndBowlerHeader(bool isOrganizer) {
    final isFirstInnings = _activeInnings == 'INNINGS_1';
    final battingTeamName = isFirstInnings ? _homeTeamName : _awayTeamName;
    final bowlingTeamName = isFirstInnings ? _awayTeamName : _homeTeamName;
    final bName = _bowler?['name'] ?? 'Select Bowler';
    final bOvers = _bowler?['overs'] ?? '0.0';
    final bRuns = _bowler?['runs'] ?? 0;
    final bWkts = _bowler?['wickets'] ?? 0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column: CURRENT BATTING TEAM
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary.withAlpha(45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.sports_cricket_rounded, color: AppColors.primary, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isFirstInnings ? '1st Innings (Batting)' : '2nd Innings (Batting)',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  battingTeamName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Bowling: $bowlingTeamName',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isOrganizer) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: _toggleInnings,
                    icon: const Icon(Icons.swap_horiz_rounded, size: 13),
                    label: const Text('Switch Innings', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Right Column: CURRENT BOWLER
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withAlpha(15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.orange.withAlpha(50)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.sports_baseball_rounded, color: Colors.deepOrange, size: 16),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Current Bowler',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.deepOrange),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  bName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '$bOvers ov • $bWkts wkt / $bRuns runs',
                  style: const TextStyle(fontSize: 10, color: Colors.deepOrange, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isOrganizer) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: _openSelectBowlerSheet,
                    icon: const Icon(Icons.sports_baseball_outlined, size: 13),
                    label: const Text('Change Bowler', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _toggleInnings() {
    final isFirstInnings = _activeInnings == 'INNINGS_1';
    final newInnings = isFirstInnings ? 'INNINGS_2' : 'INNINGS_1';
    setState(() {
      _activeInnings = newInnings;
      _isHomeTeamSelected = !isFirstInnings;
      _striker = null;
      _nonStriker = null;
      _bowler = null;
      _initializeActivePlayers();
    });

    // Update active players on server for the new innings
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      remoteDs.updateActivePlayers(
        matchId: widget.matchId,
        strikerId: _striker?['id']?.toString(),
        nonStrikerId: _nonStriker?['id']?.toString(),
        bowlerId: _bowler?['id']?.toString(),
        innings: newInnings,
      );
    } catch (_) {}

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Switched to ${newInnings == 'INNINGS_1' ? "1st" : "2nd"} Innings (${!isFirstInnings ? _homeTeamName : _awayTeamName} Batting)',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildQuickScoringSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('QUICK SCORING', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.6)),
            TextButton.icon(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: _isSaving ? null : () => _sendScoringEvent(eventType: 'DEDUCT_RUN', eventValue: 1),
              icon: const Icon(Icons.remove_circle_outline, size: 13, color: Colors.orange),
              label: const Text('-1 Run (Deduct)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.orange)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildScoreButton('0', () => _sendScoringEvent(eventType: 'RUN', eventValue: 0)),
            const SizedBox(width: 6),
            _buildScoreButton('+1', () => _sendScoringEvent(eventType: 'RUN', eventValue: 1)),
            const SizedBox(width: 6),
            _buildScoreButton('+2', () => _sendScoringEvent(eventType: 'RUN', eventValue: 2)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _buildScoreButton('+3', () => _sendScoringEvent(eventType: 'RUN', eventValue: 3)),
            const SizedBox(width: 6),
            _buildScoreButton('+4', () => _sendScoringEvent(eventType: 'FOUR', eventValue: 4), color: AppColors.primaryGreen),
            const SizedBox(width: 6),
            _buildScoreButton('+6', () => _sendScoringEvent(eventType: 'SIX', eventValue: 6), color: Colors.deepPurple),
          ],
        ),
      ],
    );
  }

  Widget _buildScoreButton(String label, VoidCallback onPressed, {Color? color}) {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: _isSaving ? null : onPressed,
        child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildExtrasSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('EXTRAS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.6)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: OutlinedButton(onPressed: _isSaving ? null : () => _sendScoringEvent(eventType: 'EXTRA', eventValue: 1, extraType: 'WIDE'), child: const Text('Wide'))),
            const SizedBox(width: 6),
            Expanded(child: OutlinedButton(onPressed: _isSaving ? null : () => _sendScoringEvent(eventType: 'EXTRA', eventValue: 1, extraType: 'NO_BALL'), child: const Text('No Ball'))),
            const SizedBox(width: 6),
            Expanded(child: OutlinedButton(onPressed: _isSaving ? null : () => _sendScoringEvent(eventType: 'EXTRA', eventValue: 1, extraType: 'BYE'), child: const Text('Bye'))),
            const SizedBox(width: 6),
            Expanded(child: OutlinedButton(onPressed: _isSaving ? null : () => _sendScoringEvent(eventType: 'EXTRA', eventValue: 1, extraType: 'LEG_BYE'), child: const Text('Leg Bye'))),
          ],
        ),
      ],
    );
  }

  Widget _buildWicketSection() {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _isSaving ? null : _openWicketSheet,
            icon: const Icon(Icons.remove_circle_outline_rounded),
            label: const Text('+ WICKET', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _isSaving ? null : () => _sendScoringEvent(eventType: 'DEDUCT_WICKET', eventValue: 1),
            icon: const Icon(Icons.undo_rounded, size: 16),
            label: const Text('-1 Wicket', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildThisOverSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.withAlpha(15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('THIS OVER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
              TextButton.icon(
                onPressed: _isSaving ? null : _undoLastEvent,
                icon: const Icon(Icons.undo_rounded, size: 14, color: Colors.orange),
                label: const Text('Undo Last Ball', style: TextStyle(fontSize: 11, color: Colors.orange)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: _recentEvents.take(6).map((evt) {
              final type = (evt['eventType'] ?? '').toString();
              final val = evt['eventValue'] ?? 0;
              final isWicket = type == 'WICKET';
              final text = isWicket ? 'W' : '$val';

              return Container(
                margin: const EdgeInsets.only(right: 8),
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isWicket ? Colors.red : type == 'SIX' || type == 'FOUR' ? AppColors.primaryGreen : AppColors.primary,
                ),
                child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _openFullScorecardSheet() {
    String selectedTeamId = _homeTeamId;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final isHome = selectedTeamId == _homeTeamId;
            final teamName = isHome ? _homeTeamName : _awayTeamName;
            final teamScore = isHome ? '$_homeScore/$_homeWickets' : '$_awayScore/$_awayWickets';
            final teamOvers = isHome ? _homeOvers : _awayOvers;

            final bowlingTeamId = isHome ? _awayTeamId : _homeTeamId;
            final bowlingTeamName = isHome ? _awayTeamName : _homeTeamName;

            return Container(
              padding: const EdgeInsets.all(16),
              height: MediaQuery.of(context).size.height * 0.85,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.bar_chart_rounded, color: AppColors.primary, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'FULL MATCH SCORECARD',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Team selector tabs (Home vs Away)
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          avatar: const Icon(Icons.shield_rounded, size: 16),
                          label: Text(
                            _homeTeamName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: isHome ? FontWeight.bold : FontWeight.normal,
                              color: isHome ? Colors.white : null,
                            ),
                          ),
                          selected: isHome,
                          selectedColor: AppColors.primary,
                          onSelected: (val) {
                            if (val) setSheetState(() => selectedTeamId = _homeTeamId);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          avatar: const Icon(Icons.shield_outlined, size: 16),
                          label: Text(
                            _awayTeamName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: !isHome ? FontWeight.bold : FontWeight.normal,
                              color: !isHome ? Colors.white : null,
                            ),
                          ),
                          selected: !isHome,
                          selectedColor: AppColors.primary,
                          onSelected: (val) {
                            if (val) setSheetState(() => selectedTeamId = _awayTeamId);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Team Score Header Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withAlpha(50)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              teamName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary),
                            ),
                            Text(
                              'Innings • $teamOvers overs',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                        Text(
                          teamScore,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Batting Scorecard Table
                          Row(
                            children: [
                              const Text('🏏 Batting Performance', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                              const Spacer(),
                              Text(teamName, style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _buildCricketBattingTable(selectedTeamId),
                          const SizedBox(height: 16),
                          const Divider(),

                          // Bowling Scorecard Table
                          Row(
                            children: [
                              const Text('⚾ Bowling Performance', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                              const Spacer(),
                              Text(bowlingTeamName, style: const TextStyle(fontSize: 11, color: Colors.deepOrange, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _buildCricketBowlingTable(bowlingTeamId),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openDeclareWinnerSheet() {
    String selectedWinnerId = _homeTeamId;
    String winnerResultText = '🏆 $_homeTeamName won match!';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.emoji_events_rounded, color: Colors.amber, size: 22),
                          SizedBox(width: 8),
                          Text(
                            'DECLARE MATCH WINNER',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Select Winner Team:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 8),
                  Column(
                    children: [
                      RadioListTile<String>(
                        title: Text(_homeTeamName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Score: $_homeScore/$_homeWickets ($_homeOvers)'),
                        value: _homeTeamId,
                        groupValue: selectedWinnerId,
                        onChanged: (val) {
                          if (val != null) {
                            setSheetState(() {
                              selectedWinnerId = val;
                              winnerResultText = '🏆 $_homeTeamName won match!';
                            });
                          }
                        },
                      ),
                      RadioListTile<String>(
                        title: Text(_awayTeamName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Score: $_awayScore/$_awayWickets ($_awayOvers)'),
                        value: _awayTeamId,
                        groupValue: selectedWinnerId,
                        onChanged: (val) {
                          if (val != null) {
                            setSheetState(() {
                              selectedWinnerId = val;
                              winnerResultText = '🏆 $_awayTeamName won match!';
                            });
                          }
                        },
                      ),
                      RadioListTile<String>(
                        title: const Text('Match Tied / No Result', style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text('Mark as Draw / Tied'),
                        value: 'TIED',
                        groupValue: selectedWinnerId,
                        onChanged: (val) {
                          if (val != null) {
                            setSheetState(() {
                              selectedWinnerId = val;
                              winnerResultText = '🤝 Match Tied!';
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _isSaving
                          ? null
                          : () async {
                              Navigator.pop(ctx);
                              setState(() => _isSaving = true);
                              try {
                                final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
                                final isCricket = _getNormalizedSport(_sportName) == 'Cricket';
                                final t1Score = isCricket ? '$_homeScore/$_homeWickets ($_homeOvers)' : '$_homeScore';
                                final t2Score = isCricket ? '$_awayScore/$_awayWickets ($_awayOvers)' : '$_awayScore';

                                await remoteDs.updateMatchScoreAndResult(
                                  matchId: widget.matchId,
                                  team1Id: _homeTeamId,
                                  team1Score: t1Score,
                                  team2Id: _awayTeamId,
                                  team2Score: t2Score,
                                  winnerTeamId: selectedWinnerId == 'TIED' ? null : selectedWinnerId,
                                  resultText: winnerResultText,
                                  status: 'COMPLETED',
                                );

                                if (mounted) {
                                  setState(() {
                                    _statusMessage = winnerResultText;
                                    _isSaving = false;
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Match finished: $winnerResultText')),
                                  );
                                }
                              } catch (e) {
                                if (mounted) {
                                  setState(() => _isSaving = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Failed to update result: $e')),
                                  );
                                }
                              }
                            },
                      icon: const Icon(Icons.check_circle_rounded),
                      label: const Text('CONFIRM & END MATCH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMoreSection() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _openBallByBallSheet,
                icon: const Icon(Icons.format_list_bulleted_rounded, size: 14),
                label: const Text('Ball-by-Ball', style: TextStyle(fontSize: 10)),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _openFullScorecardSheet,
                icon: const Icon(Icons.bar_chart_rounded, size: 14),
                label: const Text('Scorecard', style: TextStyle(fontSize: 10)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber[800],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            onPressed: _openDeclareWinnerSheet,
            icon: const Icon(Icons.emoji_events_rounded, size: 16),
            label: const Text('🏆 DECLARE WINNER / END MATCH', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildPublishButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryGreen),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.bolt_rounded, color: AppColors.primaryGreen, size: 20),
          const SizedBox(width: 8),
          const Text(
            '⚡ Live Backend Auto-Sync Active',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 18, color: AppColors.primaryGreen),
            onPressed: _isSaving ? null : _loadScorecard,
            tooltip: 'Sync Now',
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTeamSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withAlpha(40)),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _isHomeTeamSelected = true),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                decoration: BoxDecoration(
                  color: _isHomeTeamSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isHomeTeamSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                      size: 15,
                      color: _isHomeTeamSelected ? Colors.white : Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _homeTeamName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _isHomeTeamSelected ? Colors.white : Colors.grey[800],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _isHomeTeamSelected = false),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                decoration: BoxDecoration(
                  color: !_isHomeTeamSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      !_isHomeTeamSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                      size: 15,
                      color: !_isHomeTeamSelected ? Colors.white : Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _awayTeamName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: !_isHomeTeamSelected ? Colors.white : Colors.grey[800],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFootballScoringSection(bool isOrganizer) {
    final activeTeamName = _isHomeTeamSelected ? _homeTeamName : _awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('ACTIVE TEAM FOR SCORING'),
        const SizedBox(height: 8),
        _buildActiveTeamSelector(),
        const SizedBox(height: 12),
        _buildActivePlayerScorerSelector(),
        const SizedBox(height: 8),
        _buildSectionHeader('MATCH PERIOD'),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['1st Half', 'Halftime', '2nd Half', 'Extra Time', 'Full Time'].map((period) {
              final isSel = _matchPeriod == period;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(period, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) setState(() => _matchPeriod = period);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        _buildSectionHeader('MATCH ACTIONS ($activeTeamName)'),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'GOAL', eventValue: 1),
              icon: const Icon(Icons.sports_soccer_rounded, size: 18),
              label: const Text('⚽ Goal (+1)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'PENALTY', eventValue: 1),
              icon: const Icon(Icons.gps_fixed_rounded, size: 18),
              label: const Text('🎯 Penalty (+1)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[800], foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'YELLOW_CARD', eventValue: 0),
              icon: const Icon(Icons.style_rounded, size: 18),
              label: const Text('🟨 Yellow Card', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'RED_CARD', eventValue: 0),
              icon: const Icon(Icons.style_rounded, size: 18),
              label: const Text('🟥 Red Card', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'OWN_GOAL', eventValue: 1),
              icon: const Icon(Icons.undo_rounded, size: 18),
              label: const Text('↩️ Own Goal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'CORNER', eventValue: 0),
              icon: const Icon(Icons.flag_rounded, size: 18),
              label: const Text('🚩 Corner Kick', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => _sendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: const Text('-1 Goal (Deduct)', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _undoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: const Text('Undo Last Event', style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBasketballScoringSection(bool isOrganizer) {
    final activeTeamName = _isHomeTeamSelected ? _homeTeamName : _awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('ACTIVE TEAM FOR SCORING'),
        const SizedBox(height: 8),
        _buildActiveTeamSelector(),
        const SizedBox(height: 12),
        _buildActivePlayerScorerSelector(),
        const SizedBox(height: 8),
        _buildSectionHeader('QUARTER / PERIOD'),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['Q1', 'Q2', 'Halftime', 'Q3', 'Q4', 'Overtime', 'Final'].map((quarter) {
              final isSel = _matchPeriod == quarter;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(quarter, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) setState(() => _matchPeriod = quarter);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        _buildSectionHeader('BASKETBALL POINTS ($activeTeamName)'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 1),
                child: const Column(
                  children: [
                    Text('+1', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('Free Throw', style: TextStyle(fontSize: 10)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 2),
                child: const Column(
                  children: [
                    Text('+2', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('Field Goal', style: TextStyle(fontSize: 10)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 3),
                child: const Column(
                  children: [
                    Text('+3', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('3-Pointer', style: TextStyle(fontSize: 10)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[800], foregroundColor: Colors.white),
                onPressed: () => _sendScoringEvent(eventType: 'FOUL', eventValue: 0),
                icon: const Icon(Icons.warning_amber_rounded, size: 16),
                label: const Text('Team Foul', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
                onPressed: () => _sendScoringEvent(eventType: 'TIMEOUT', eventValue: 0),
                icon: const Icon(Icons.pause_circle_outline, size: 16),
                label: const Text('Timeout', style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => _sendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: const Text('-1 Pt', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _undoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: const Text('Undo Last Event', style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBadmintonTennisScoringSection(bool isOrganizer) {
    final activeTeamName = _isHomeTeamSelected ? _homeTeamName : _awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('ACTIVE PLAYER / TEAM FOR SCORING'),
        const SizedBox(height: 8),
        _buildActiveTeamSelector(),
        const SizedBox(height: 12),
        _buildActivePlayerScorerSelector(),
        const SizedBox(height: 8),
        _buildSectionHeader('GAME / SET CONTROL'),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['Set 1', 'Set 2', 'Set 3', 'Decider Set', 'Match Completed'].map((set) {
              final isSel = _matchPeriod == set;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(set, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) setState(() => _matchPeriod = set);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        _buildSectionHeader('POINTS & ACTIONS ($activeTeamName)'),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('+1 Point', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[800], foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'ACE', eventValue: 1),
              icon: const Icon(Icons.flash_on_rounded, size: 18),
              label: const Text('⚡ Service Ace (+1)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SET_WON', eventValue: 1),
              icon: const Icon(Icons.emoji_events_rounded, size: 18),
              label: const Text('🏆 Set Won', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'FAULT', eventValue: 0),
              icon: const Icon(Icons.block_rounded, size: 18),
              label: const Text('❌ Fault / Out', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => _sendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: const Text('-1 Point', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _undoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: const Text('Undo Last Point', style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKabaddiScoringSection(bool isOrganizer) {
    final activeTeamName = _isHomeTeamSelected ? _homeTeamName : _awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('ACTIVE RAIDING TEAM'),
        const SizedBox(height: 8),
        _buildActiveTeamSelector(),
        const SizedBox(height: 12),
        _buildActivePlayerScorerSelector(),
        const SizedBox(height: 8),
        _buildSectionHeader('MATCH HALF'),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['1st Half', 'Halftime', '2nd Half', 'Full Time'].map((half) {
              final isSel = _matchPeriod == half;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(half, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) setState(() => _matchPeriod = half);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        _buildSectionHeader('KABADDI ACTIONS ($activeTeamName)'),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.touch_app_rounded, size: 18),
              label: const Text('Touch Point (+1)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.star_rounded, size: 18),
              label: const Text('Bonus Point (+1)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 3),
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: const Text('⚡ Super Raid (+3)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.shield_rounded, size: 18),
              label: const Text('Tackle Point (+1)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 2),
              icon: const Icon(Icons.security_rounded, size: 18),
              label: const Text('Super Tackle (+2)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 2),
              icon: const Icon(Icons.people_alt_rounded, size: 18),
              label: const Text('All-Out (+2)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => _sendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: const Text('-1 Pt', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _undoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: const Text('Undo Last Raid/Tackle', style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGeneralScoringSection(bool isOrganizer) {
    final activeTeamName = _isHomeTeamSelected ? _homeTeamName : _awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('ACTIVE TEAM FOR SCORING'),
        const SizedBox(height: 8),
        _buildActiveTeamSelector(),
        const SizedBox(height: 12),
        _buildActivePlayerScorerSelector(),
        const SizedBox(height: 8),
        _buildSectionHeader('SCORE POINTS ($activeTeamName)'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 1),
                child: const Text('+1 Point', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 2),
                child: const Text('+2 Points', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 3),
                child: const Text('+3 Points', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[800], foregroundColor: Colors.white),
                onPressed: () => _sendScoringEvent(eventType: 'FOUL', eventValue: 0),
                icon: const Icon(Icons.warning_amber_rounded, size: 16),
                label: const Text('Foul / Warning', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => _sendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: const Text('-1 Point', style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _undoLastEvent,
            icon: const Icon(Icons.undo, size: 16),
            label: const Text('Undo Last Score Event', style: TextStyle(fontSize: 12)),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.6),
    );
  }

  Widget _buildActivePlayerScorerSelector() {
    final activeTeamId = _isHomeTeamSelected ? _homeTeamId : _awayTeamId;
    final teamPlayers = _registeredPlayers.where((p) => p['teamId'] == activeTeamId || activeTeamId.isEmpty).toList();
    if (teamPlayers.isEmpty) return const SizedBox.shrink();

    if (_selectedScorerId == null || !teamPlayers.any((p) => p['id']?.toString() == _selectedScorerId)) {
      _selectedScorerId = teamPlayers.first['id']?.toString();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('ATTRIBUTED PLAYER (SELECT WHO SCORED / ACTED)'),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.primary.withAlpha(40)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedScorerId,
              isExpanded: true,
              items: teamPlayers.map((p) {
                final pName = p['name'] ?? 'Player';
                final pRole = p['role'] ?? 'Player';
                return DropdownMenuItem<String>(
                  value: p['id']?.toString(),
                  child: Row(
                    children: [
                      const Icon(Icons.person_outline_rounded, size: 16, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          pName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.primary.withAlpha(20), borderRadius: BorderRadius.circular(4)),
                        child: Text(pRole, style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedScorerId = val);
              },
            ),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _buildLiveSquadScorecardSection() {
    final normSport = _getNormalizedSport(_sportName);
    final isCricket = normSport == 'Cricket';
    final isFootball = normSport == 'Football';
    final isBasketball = normSport == 'Basketball';
    final isKabaddi = normSport == 'Kabaddi';

    final isFirstInnings = _activeInnings == 'INNINGS_1';
    final currentBattingTeamId = isFirstInnings ? _homeTeamId : _awayTeamId;
    final currentBowlingTeamId = isFirstInnings ? _awayTeamId : _homeTeamId;

    final selectedBattingTeamId = _scorecardViewTeamId.isNotEmpty
        ? _scorecardViewTeamId
        : currentBattingTeamId;
    final selectedBowlingTeamId = _scorecardViewTeamId.isNotEmpty
        ? (_scorecardViewTeamId == _homeTeamId ? _awayTeamId : _homeTeamId)
        : currentBowlingTeamId;

    final battingTeamName = selectedBattingTeamId == _homeTeamId ? _homeTeamName : _awayTeamName;
    final bowlingTeamName = selectedBowlingTeamId == _homeTeamId ? _homeTeamName : _awayTeamName;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withAlpha(50)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isCricket ? Icons.sports_cricket_rounded : isFootball ? Icons.sports_soccer_rounded : Icons.scoreboard_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'LIVE SQUAD SCORECARD',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _openFullScorecardSheet,
                      icon: const Icon(Icons.fullscreen_rounded, size: 14),
                      label: const Text('Full View', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Team Switcher Choice Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Current Innings', style: TextStyle(fontSize: 10.5)),
                        selected: _scorecardViewTeamId.isEmpty,
                        selectedColor: AppColors.primary.withAlpha(40),
                        onSelected: (val) {
                          if (val) setState(() => _scorecardViewTeamId = '');
                        },
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: Text(_homeTeamName, style: const TextStyle(fontSize: 10.5)),
                        selected: _scorecardViewTeamId == _homeTeamId,
                        selectedColor: AppColors.primary.withAlpha(40),
                        onSelected: (val) {
                          if (val) setState(() => _scorecardViewTeamId = _homeTeamId);
                        },
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: Text(_awayTeamName, style: const TextStyle(fontSize: 10.5)),
                        selected: _scorecardViewTeamId == _awayTeamId,
                        selectedColor: AppColors.primary.withAlpha(40),
                        onSelected: (val) {
                          if (val) setState(() => _scorecardViewTeamId = _awayTeamId);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          if (isCricket) ...[
            // Cricket Batting Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  const Text('🏏 Batting:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 6),
                  Text(battingTeamName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                ],
              ),
            ),
            _buildCricketBattingTable(selectedBattingTeamId),

            const SizedBox(height: 10),
            const Divider(height: 1),

            // Cricket Bowling Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  const Text('⚾ Bowling:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 6),
                  Text(bowlingTeamName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                ],
              ),
            ),
            _buildCricketBowlingTable(selectedBowlingTeamId),
          ] else if (isFootball) ...[
            _buildSportSquadTable(title: '⚽ $_homeTeamName', teamId: _homeTeamId, sportType: 'football'),
            const Divider(height: 1),
            _buildSportSquadTable(title: '⚽ $_awayTeamName', teamId: _awayTeamId, sportType: 'football'),
          ] else if (isBasketball) ...[
            _buildSportSquadTable(title: '🏀 $_homeTeamName', teamId: _homeTeamId, sportType: 'basketball'),
            const Divider(height: 1),
            _buildSportSquadTable(title: '🏀 $_awayTeamName', teamId: _awayTeamId, sportType: 'basketball'),
          ] else if (isKabaddi) ...[
            _buildSportSquadTable(title: '🤼 $_homeTeamName', teamId: _homeTeamId, sportType: 'kabaddi'),
            const Divider(height: 1),
            _buildSportSquadTable(title: '🤼 $_awayTeamName', teamId: _awayTeamId, sportType: 'kabaddi'),
          ] else ...[
            _buildSportSquadTable(title: '🎯 $_homeTeamName', teamId: _homeTeamId, sportType: 'general'),
            const Divider(height: 1),
            _buildSportSquadTable(title: '🎯 $_awayTeamName', teamId: _awayTeamId, sportType: 'general'),
          ],
        ],
      ),
    );
  }

  Widget _buildCricketBattingTable(String teamId) {
    final teamBatters = _registeredPlayers.where((p) => p['teamId'] == teamId || teamId.isEmpty).toList();
    if (teamBatters.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text('No registered batters found', style: TextStyle(fontSize: 11, color: Colors.grey)),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 16,
        horizontalMargin: 14,
        headingRowHeight: 32,
        dataRowMinHeight: 36,
        dataRowMaxHeight: 40,
        headingTextStyle: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.grey),
        columns: const [
          DataColumn(label: Text('BATTER')),
          DataColumn(label: Text('STATUS')),
          DataColumn(label: Text('R', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('B')),
          DataColumn(label: Text('4s')),
          DataColumn(label: Text('6s')),
          DataColumn(label: Text('SR')),
        ],
        rows: teamBatters.map((p) {
          final pId = p['id']?.toString() ?? '';
          final pName = p['name']?.toString() ?? 'Player';
          final isStriker = _striker?['id'] == pId;
          final isNonStriker = _nonStriker?['id'] == pId;
          final runs = isStriker ? (_striker?['runs'] ?? 0) : isNonStriker ? (_nonStriker?['runs'] ?? 0) : (p['runs'] ?? 0);
          final balls = isStriker ? (_striker?['balls'] ?? 0) : isNonStriker ? (_nonStriker?['balls'] ?? 0) : (p['balls'] ?? 0);
          final fours = isStriker ? (_striker?['fours'] ?? 0) : isNonStriker ? (_nonStriker?['fours'] ?? 0) : (p['fours'] ?? 0);
          final sixes = isStriker ? (_striker?['sixes'] ?? 0) : isNonStriker ? (_nonStriker?['sixes'] ?? 0) : (p['sixes'] ?? 0);
          final sr = balls > 0 ? (runs / balls) * 100 : 0.0;
          final isOut = p['isOut'] == true;
          final dismissalText = isOut
              ? (p['dismissalText'] ?? 'out')
              : (isStriker || isNonStriker ? 'batting' : (balls > 0 ? 'not out' : 'yet to bat'));

          return DataRow(
            color: WidgetStateProperty.resolveWith<Color?>((states) {
              if (isOut) return Colors.red.withAlpha(20);
              if (isStriker) return AppColors.primary.withAlpha(20);
              if (isNonStriker) return Colors.blue.withAlpha(12);
              return null;
            }),
            cells: [
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isStriker) const Text('⭐ ', style: TextStyle(fontSize: 10)),
                    Text(
                      pName,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: (isStriker || isNonStriker || isOut) ? FontWeight.bold : FontWeight.w500,
                        color: isOut ? Colors.red : (isStriker ? AppColors.primary : null),
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(
                isOut
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.withAlpha(25),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.red.withAlpha(90)),
                        ),
                        child: Text(
                          dismissalText.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 9.5,
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : Text(
                        dismissalText,
                        style: TextStyle(
                          fontSize: 10,
                          color: (isStriker || isNonStriker) ? AppColors.primaryGreen : Colors.grey,
                          fontWeight: (isStriker || isNonStriker) ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
              ),
              DataCell(Text('$runs', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5))),
              DataCell(Text('$balls', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$fours', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$sixes', style: const TextStyle(fontSize: 11))),
              DataCell(Text(sr.toStringAsFixed(1), style: const TextStyle(fontSize: 10.5, color: Colors.grey))),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCricketBowlingTable(String teamId) {
    final teamBowlers = _registeredPlayers.where((p) => p['teamId'] == teamId || teamId.isEmpty).toList();
    if (teamBowlers.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text('No registered bowlers found', style: TextStyle(fontSize: 11, color: Colors.grey)),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 20,
        horizontalMargin: 14,
        headingRowHeight: 32,
        dataRowMinHeight: 36,
        dataRowMaxHeight: 40,
        headingTextStyle: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.grey),
        columns: const [
          DataColumn(label: Text('BOWLER')),
          DataColumn(label: Text('O')),
          DataColumn(label: Text('R')),
          DataColumn(label: Text('W', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('ECON')),
        ],
        rows: teamBowlers.map((p) {
          final pId = p['id']?.toString() ?? '';
          final pName = p['name']?.toString() ?? 'Player';
          final isCurrent = _bowler?['id'] == pId;
          final overs = isCurrent ? (_bowler?['overs'] ?? '0.0') : (p['overs'] ?? '0.0');
          final runs = isCurrent ? (_bowler?['runs'] ?? 0) : (p['runsConceded'] ?? p['runs'] ?? 0);
          final wickets = isCurrent ? (_bowler?['wickets'] ?? 0) : (p['wicketsTaken'] ?? p['wickets'] ?? 0);
          final econ = isCurrent ? (_bowler?['economy'] ?? 0.0) : ((p['economy'] as num?)?.toDouble() ?? 0.0);

          return DataRow(
            color: WidgetStateProperty.resolveWith<Color?>((states) {
              if (isCurrent) return Colors.orange.withAlpha(20);
              return null;
            }),
            cells: [
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isCurrent) const Text('⚾ ', style: TextStyle(fontSize: 10)),
                    Text(
                      pName,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                        color: isCurrent ? Colors.deepOrange : null,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(Text('$overs', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$runs', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$wickets', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: Colors.red))),
              DataCell(Text(econ.toStringAsFixed(1), style: const TextStyle(fontSize: 10.5, color: Colors.grey))),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSportSquadTable({required String title, required String teamId, required String sportType}) {
    final teamPlayers = _registeredPlayers.where((p) => p['teamId'] == teamId || teamId.isEmpty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
        ),
        if (teamPlayers.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('No players registered for this team', style: TextStyle(fontSize: 11, color: Colors.grey)),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 16,
              horizontalMargin: 14,
              headingRowHeight: 32,
              dataRowMinHeight: 36,
              dataRowMaxHeight: 40,
              headingTextStyle: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.grey),
              columns: sportType == 'football'
                  ? const [
                      DataColumn(label: Text('PLAYER')),
                      DataColumn(label: Text('ROLE')),
                      DataColumn(label: Text('⚽ GOALS')),
                      DataColumn(label: Text('🟨 YEL')),
                      DataColumn(label: Text('🟥 RED')),
                    ]
                  : sportType == 'basketball'
                      ? const [
                          DataColumn(label: Text('PLAYER')),
                          DataColumn(label: Text('ROLE')),
                          DataColumn(label: Text('PTS')),
                          DataColumn(label: Text('3PM')),
                          DataColumn(label: Text('FT')),
                          DataColumn(label: Text('FOULS')),
                        ]
                      : sportType == 'kabaddi'
                          ? const [
                              DataColumn(label: Text('PLAYER')),
                              DataColumn(label: Text('ROLE')),
                              DataColumn(label: Text('TOTAL')),
                              DataColumn(label: Text('RAID')),
                              DataColumn(label: Text('TACKLE')),
                            ]
                          : const [
                              DataColumn(label: Text('PLAYER')),
                              DataColumn(label: Text('ROLE')),
                              DataColumn(label: Text('POINTS')),
                              DataColumn(label: Text('FOULS')),
                            ],
              rows: teamPlayers.map((p) {
                final pName = p['name']?.toString() ?? 'Player';
                final pRole = p['role']?.toString() ?? 'Player';
                final isSelected = _selectedScorerId == p['id']?.toString();

                if (sportType == 'football') {
                  final goals = p['goals'] ?? 0;
                  final yellow = p['yellowCards'] ?? 0;
                  final red = p['redCards'] ?? 0;
                  return DataRow(
                    selected: isSelected,
                    onSelectChanged: (_) => setState(() => _selectedScorerId = p['id']?.toString()),
                    cells: [
                      DataCell(Text(pName, style: TextStyle(fontSize: 11.5, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500))),
                      DataCell(Text(pRole, style: const TextStyle(fontSize: 10, color: Colors.grey))),
                      DataCell(Text('$goals', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: AppColors.primaryGreen))),
                      DataCell(Text('$yellow', style: const TextStyle(fontSize: 11, color: Colors.amber))),
                      DataCell(Text('$red', style: const TextStyle(fontSize: 11, color: Colors.red))),
                    ],
                  );
                } else if (sportType == 'basketball') {
                  final pts = p['points'] ?? 0;
                  final tpm = p['threePointers'] ?? 0;
                  final ft = p['freeThrows'] ?? 0;
                  final fouls = p['fouls'] ?? 0;
                  return DataRow(
                    selected: isSelected,
                    onSelectChanged: (_) => setState(() => _selectedScorerId = p['id']?.toString()),
                    cells: [
                      DataCell(Text(pName, style: TextStyle(fontSize: 11.5, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500))),
                      DataCell(Text(pRole, style: const TextStyle(fontSize: 10, color: Colors.grey))),
                      DataCell(Text('$pts', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: Colors.orange))),
                      DataCell(Text('$tpm', style: const TextStyle(fontSize: 11))),
                      DataCell(Text('$ft', style: const TextStyle(fontSize: 11))),
                      DataCell(Text('$fouls', style: const TextStyle(fontSize: 11, color: Colors.red))),
                    ],
                  );
                } else if (sportType == 'kabaddi') {
                  final total = p['points'] ?? p['totalPoints'] ?? 0;
                  final raid = p['touchPoints'] ?? p['raidPoints'] ?? 0;
                  final tackle = p['tacklePoints'] ?? 0;
                  return DataRow(
                    selected: isSelected,
                    onSelectChanged: (_) => setState(() => _selectedScorerId = p['id']?.toString()),
                    cells: [
                      DataCell(Text(pName, style: TextStyle(fontSize: 11.5, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500))),
                      DataCell(Text(pRole, style: const TextStyle(fontSize: 10, color: Colors.grey))),
                      DataCell(Text('$total', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: Colors.deepPurple))),
                      DataCell(Text('$raid', style: const TextStyle(fontSize: 11))),
                      DataCell(Text('$tackle', style: const TextStyle(fontSize: 11))),
                    ],
                  );
                } else {
                  final pts = p['points'] ?? p['score'] ?? 0;
                  final fouls = p['fouls'] ?? p['faults'] ?? 0;
                  return DataRow(
                    selected: isSelected,
                    onSelectChanged: (_) => setState(() => _selectedScorerId = p['id']?.toString()),
                    cells: [
                      DataCell(Text(pName, style: TextStyle(fontSize: 11.5, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500))),
                      DataCell(Text(pRole, style: const TextStyle(fontSize: 10, color: Colors.grey))),
                      DataCell(Text('$pts', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: AppColors.primary))),
                      DataCell(Text('$fouls', style: const TextStyle(fontSize: 11, color: Colors.red))),
                    ],
                  );
                }
              }).toList(),
            ),
          ),
      ],
    );
  }

}
