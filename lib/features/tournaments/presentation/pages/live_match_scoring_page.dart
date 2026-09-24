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

  // Active Players State
  Map<String, dynamic>? _striker;
  Map<String, dynamic>? _nonStriker;
  Map<String, dynamic>? _bowler;

  List<Map<String, dynamic>> _registeredPlayers = [];
  List<Map<String, dynamic>> _recentEvents = [];
  String? _lastEventId;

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
        _sportName = (scorecard['sport']?['name'] ?? scorecard['sportId'] ?? 'Cricket').toString();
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

        // Auto-assign active batters/bowlers from roster if not set
        _initializeActivePlayers(activeState);

        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _initializeActivePlayers([Map<String, dynamic>? activeState]) {
    if (_registeredPlayers.isEmpty) return;

    final battingTeamPlayers = _registeredPlayers.where((p) => p['teamId'] == _homeTeamId || _homeTeamId.isEmpty).toList();
    final bowlingTeamPlayers = _registeredPlayers.where((p) => p['teamId'] == _awayTeamId || _awayTeamId.isEmpty).toList();

    if (activeState != null) {
      final sId = activeState['strikerId']?.toString();
      final nsId = activeState['nonStrikerId']?.toString();
      final bId = activeState['bowlerId']?.toString();

      if (sId != null && sId.isNotEmpty) {
        final found = _registeredPlayers.firstWhere((p) => p['id']?.toString() == sId, orElse: () => {});
        if (found.isNotEmpty) {
          final pId = found['id'].toString();
          final shortCode = pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
          _striker = {
            'id': found['id'],
            'name': found['name'] ?? 'Striker',
            'code': 'PX-IND-$shortCode',
            'runs': 0,
            'balls': 0,
            'fours': 0,
            'sixes': 0,
            'sr': 0.0,
          };
        }
      }

      if (nsId != null && nsId.isNotEmpty) {
        final found = _registeredPlayers.firstWhere((p) => p['id']?.toString() == nsId, orElse: () => {});
        if (found.isNotEmpty) {
          final pId = found['id'].toString();
          final shortCode = pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
          _nonStriker = {
            'id': found['id'],
            'name': found['name'] ?? 'Non-Striker',
            'code': 'PX-IND-$shortCode',
            'runs': 0,
            'balls': 0,
            'fours': 0,
            'sixes': 0,
            'sr': 0.0,
          };
        }
      }

      if (bId != null && bId.isNotEmpty) {
        final found = _registeredPlayers.firstWhere((p) => p['id']?.toString() == bId, orElse: () => {});
        if (found.isNotEmpty) {
          final pId = found['id'].toString();
          final shortCode = pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
          _bowler = {
            'id': found['id'],
            'name': found['name'] ?? 'Bowler',
            'code': 'PX-IND-$shortCode',
            'overs': '0.0',
            'runs': 0,
            'wickets': 0,
            'economy': 0.0,
          };
        }
      }
    }

    if (_striker == null && battingTeamPlayers.isNotEmpty) {
      final pId = battingTeamPlayers.first['id'].toString();
      final shortCode = pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
      _striker = {
        'id': battingTeamPlayers.first['id'],
        'name': battingTeamPlayers.first['name'] ?? 'Striker',
        'code': 'PX-IND-$shortCode',
        'runs': 0,
        'balls': 0,
        'fours': 0,
        'sixes': 0,
        'sr': 0.0,
      };
    }

    if (_nonStriker == null && battingTeamPlayers.length > 1) {
      final pId = battingTeamPlayers[1]['id'].toString();
      final shortCode = pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
      _nonStriker = {
        'id': battingTeamPlayers[1]['id'],
        'name': battingTeamPlayers[1]['name'] ?? 'Non-Striker',
        'code': 'PX-IND-$shortCode',
        'runs': 0,
        'balls': 0,
        'fours': 0,
        'sixes': 0,
        'sr': 0.0,
      };
    }

    if (_bowler == null && bowlingTeamPlayers.isNotEmpty) {
      final pId = bowlingTeamPlayers.first['id'].toString();
      final shortCode = pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase();
      _bowler = {
        'id': bowlingTeamPlayers.first['id'],
        'name': bowlingTeamPlayers.first['name'] ?? 'Bowler',
        'code': 'PX-IND-$shortCode',
        'overs': '0.0',
        'runs': 0,
        'wickets': 0,
        'economy': 0.0,
      };
    }
  }

  Future<void> _sendScoringEvent({
    required String eventType,
    required int eventValue,
    String? extraType,
    Map<String, dynamic>? extraMetadata,
  }) async {
    setState(() => _isSaving = true);
    final clientEventId = '${widget.matchId}_${DateTime.now().millisecondsSinceEpoch}';

    final metadata = <String, dynamic>{
      if (extraType != null) 'extraType': extraType,
      if (extraMetadata != null) ...extraMetadata,
      'strikerId': _striker?['id'],
      'nonStrikerId': _nonStriker?['id'],
      'bowlerId': _bowler?['id'],
    };

    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      final res = await remoteDs.postMatchEvent(
        matchId: widget.matchId,
        eventType: eventType,
        eventValue: eventValue,
        teamId: _homeTeamId.isNotEmpty ? _homeTeamId : null,
        playerId: _striker?['id']?.toString(),
        clientEventId: clientEventId,
        metadata: metadata,
      );

      if (!mounted) return;

      // Update local player stats dynamically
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
  void _openSelectBatterSheet({required bool isStriker}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final battingTeamPlayers = _registeredPlayers.where((p) => p['teamId'] == _homeTeamId || _homeTeamId.isEmpty).toList();
        final displayList = battingTeamPlayers.isNotEmpty ? battingTeamPlayers : _registeredPlayers;

        return Container(
          padding: const EdgeInsets.all(16),
          height: MediaQuery.of(context).size.height * 0.65,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isStriker ? 'SELECT STRIKER BATTER' : 'SELECT NON-STRIKER BATTER',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Text(
                'Showing registered squad for ${_homeTeamName.isNotEmpty ? _homeTeamName : "Batting Team"}',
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
                          final pCode = p['code']?.toString() ?? 'PX-IND-${pId.substring(0, 4).toUpperCase()}';
                          final isCurrentStriker = _striker?['id'] == pId;
                          final isCurrentNonStriker = _nonStriker?['id'] == pId;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            color: isCurrentStriker || isCurrentNonStriker ? AppColors.primary.withAlpha(15) : null,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.primary.withAlpha(30),
                                child: Text(pName.substring(0, 1).toUpperCase()),
                              ),
                              title: Row(
                                children: [
                                  Expanded(child: Text(pName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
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
                              subtitle: Text('ID: $pCode • ${p['teamName'] ?? "Squad"}'),
                              trailing: isCurrentStriker
                                  ? const Chip(label: Text('⭐ Striker', style: TextStyle(fontSize: 9, color: Colors.white)), backgroundColor: AppColors.primary)
                                  : isCurrentNonStriker
                                      ? const Chip(label: Text('Non-Striker', style: TextStyle(fontSize: 9)))
                                      : const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
                              onTap: () {
                                setState(() {
                                  final selected = {
                                    'id': pId,
                                    'name': pName,
                                    'code': pCode,
                                    'runs': 0,
                                    'balls': 0,
                                    'fours': 0,
                                    'sixes': 0,
                                    'sr': 0.0,
                                  };
                                  if (isStriker) {
                                    _striker = selected;
                                  } else {
                                    _nonStriker = selected;
                                  }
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

  void _openSelectBowlerSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final bowlingTeamPlayers = _registeredPlayers.where((p) => p['teamId'] == _awayTeamId || _awayTeamId.isEmpty).toList();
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
                'Showing registered squad for ${_awayTeamName.isNotEmpty ? _awayTeamName : "Bowling Team"}',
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
                                    'overs': '0.0',
                                    'runs': 0,
                                    'wickets': 0,
                                    'economy': 0.0,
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
    String wicketType = 'Bowled';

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
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('WICKET / DISMISSAL FLOW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.red)),
                  const SizedBox(height: 12),
                  const Text('1. Select Dismissed Batter:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: Text(_striker?['name'] ?? 'Striker'),
                          selected: selectedDismissed == (_striker?['name'] ?? 'Striker'),
                          onSelected: (val) => setSheetState(() => selectedDismissed = _striker?['name'] ?? 'Striker'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: Text(_nonStriker?['name'] ?? 'Non-Striker'),
                          selected: selectedDismissed == (_nonStriker?['name'] ?? 'Non-Striker'),
                          onSelected: (val) => setSheetState(() => selectedDismissed = _nonStriker?['name'] ?? 'Non-Striker'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text('2. Select Wicket Type:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: ['Bowled', 'Caught', 'LBW', 'Run Out', 'Stumped', 'Hit Wicket', 'Retired Out'].map((type) {
                      return ChoiceChip(
                        label: Text(type, style: const TextStyle(fontSize: 11)),
                        selected: wicketType == type,
                        onSelected: (val) => setSheetState(() => wicketType = type),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _sendScoringEvent(
                          eventType: 'WICKET',
                          eventValue: 0,
                          extraMetadata: {
                            'dismissedBatter': selectedDismissed,
                            'wicketType': wicketType,
                          },
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Confirm Wicket', style: TextStyle(fontWeight: FontWeight.bold)),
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
    final isCricket = _sportName.toLowerCase().contains('cricket');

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
                    // 2. Current Batters Section
                    _buildCurrentBattersSection(isOrganizer),
                    const SizedBox(height: 16),

                    // 3. Current Bowler Section
                    _buildCurrentBowlerSection(isOrganizer),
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
                  ] else ...[
                    // Non-Cricket Dynamic Sport Scoring View
                    _buildNonCricketScoringView(isOrganizer),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderDeskCard(bool isOrganizer) {
    return Card(
      color: Colors.blue.shade900,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Text(
              isOrganizer ? 'OFFICIAL PLAYXERA SCORING DESK' : 'LIVE MATCH SCORECARD (READ ONLY)',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber, letterSpacing: 0.8),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(_homeTeamName, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('$_homeScore/$_homeWickets', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text('($_homeOvers ov)', style: const TextStyle(fontSize: 11, color: Colors.white70)),
                  ],
                ),
                const Text('VS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber)),
                Column(
                  children: [
                    Text(_awayTeamName, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('$_awayScore/$_awayWickets', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text('($_awayOvers ov)', style: const TextStyle(fontSize: 11, color: Colors.white70)),
                  ],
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
                _statusMessage,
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
            Expanded(child: _buildBatterCard(batter: _striker, isStriker: true)),
            const SizedBox(width: 8),
            Expanded(child: _buildBatterCard(batter: _nonStriker, isStriker: false)),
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

  Widget _buildBatterCard({required Map<String, dynamic>? batter, required bool isStriker}) {
    final name = batter?['name'] ?? (isStriker ? 'Select Striker' : 'Select Non-Striker');
    final code = batter?['code'] ?? 'ID: PX-IND-XXXX';
    final runs = batter?['runs'] ?? 0;
    final balls = batter?['balls'] ?? 0;
    final fours = batter?['fours'] ?? 0;
    final sixes = batter?['sixes'] ?? 0;
    final sr = batter?['sr'] ?? 0.0;

    return Card(
      elevation: isStriker ? 2 : 0,
      color: isStriker ? AppColors.primary.withAlpha(12) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isStriker ? AppColors.primary : Colors.grey.shade300),
      ),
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
    );
  }

  Widget _buildCurrentBowlerSection(bool isOrganizer) {
    final bName = _bowler?['name'] ?? 'Select Bowler';
    final bCode = _bowler?['code'] ?? 'ID: PX-IND-XXXX';
    final bOvers = _bowler?['overs'] ?? '0.0';
    final bRuns = _bowler?['runs'] ?? 0;
    final bWickets = _bowler?['wickets'] ?? 0;
    final bEco = _bowler?['economy'] ?? 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('CURRENT BOWLER', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.6)),
        const SizedBox(height: 8),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.orange.shade300),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.orange,
                  radius: 18,
                  child: Icon(Icons.sports_baseball_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(bName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Text('$bCode • $bOvers Overs', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      Text('$bRuns Runs  •  $bWickets Wickets  •  Economy: $bEco', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.orange)),
                    ],
                  ),
                ),
                if (isOrganizer)
                  OutlinedButton.icon(
                    onPressed: _openSelectBowlerSheet,
                    icon: const Icon(Icons.swap_horiz_rounded, size: 14),
                    label: const Text('Change', style: TextStyle(fontSize: 10)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickScoringSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('QUICK SCORING', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.6)),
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
    return SizedBox(
      width: double.infinity,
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

  Widget _buildMoreSection() {
    return Row(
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
            onPressed: () {},
            icon: const Icon(Icons.bar_chart_rounded, size: 14),
            label: const Text('Scorecard', style: TextStyle(fontSize: 10)),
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

  Widget _buildNonCricketScoringView(bool isOrganizer) {
    final sport = _sportName.toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$sport LIVE SCORING ENGINE', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary)),
        const SizedBox(height: 12),
        if (isOrganizer) ...[
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 1),
                icon: const Icon(Icons.add),
                label: const Text('+1 Point / Goal'),
              ),
              ElevatedButton.icon(
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 2),
                icon: const Icon(Icons.add),
                label: const Text('+2 Points'),
              ),
              ElevatedButton.icon(
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 3),
                icon: const Icon(Icons.add),
                label: const Text('+3 Points'),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[800]),
                onPressed: () => _sendScoringEvent(eventType: 'FOUL', eventValue: 0),
                icon: const Icon(Icons.warning_amber_rounded),
                label: const Text('Foul / Yellow Card'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
