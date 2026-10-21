import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../organizer/presentation/providers/organizer_auth_providers.dart';
import '../utils/live_match_scoring_utils.dart';

part '../widgets/live_match_scoring_page_builders.dart';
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
          _sportName = LiveMatchScoringUtils.normalizeSport(rawSport);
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

    final normSport = LiveMatchScoringUtils.normalizeSport(_sportName);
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

    final normSport = LiveMatchScoringUtils.normalizeSport(_sportName);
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
    final normSport = LiveMatchScoringUtils.normalizeSport(_sportName);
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
                                final isCricket = LiveMatchScoringUtils.normalizeSport(_sportName) == 'Cricket';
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

}
