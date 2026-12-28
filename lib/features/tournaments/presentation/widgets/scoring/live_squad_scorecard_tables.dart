import 'package:flutter/material.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/widgets/player_avatar.dart';

import '../../../../../core/localization/app_localizations.dart';
class LiveSquadScorecardSection extends StatefulWidget {
  final String sportName;
  final String homeTeamName;
  final String awayTeamName;
  final String homeTeamId;
  final String awayTeamId;
  final String activeInnings;
  final Map<String, dynamic>? striker;
  final Map<String, dynamic>? nonStriker;
  final Map<String, dynamic>? bowler;
  final List<Map<String, dynamic>> registeredPlayers;
  final VoidCallback onOpenFullScorecard;
  final bool isFullView;

  const LiveSquadScorecardSection({
    super.key,
    required this.sportName,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.activeInnings,
    required this.striker,
    required this.nonStriker,
    required this.bowler,
    required this.registeredPlayers,
    required this.onOpenFullScorecard,
    this.isFullView = false,
  });

  @override
  State<LiveSquadScorecardSection> createState() =>
      _LiveSquadScorecardSectionState();
}

class _LiveSquadScorecardSectionState extends State<LiveSquadScorecardSection> {
  String _scorecardViewTeamId = '';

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
    return 'General';
  }

  @override
  Widget build(BuildContext context) {
    final normSport = _getNormalizedSport(widget.sportName);
    final isCricket = normSport == 'Cricket';
    final isFootball = normSport == 'Football';
    final isBasketball = normSport == 'Basketball';
    final isKabaddi = normSport == 'Kabaddi';

    final isFirstInnings = widget.activeInnings == 'INNINGS_1';
    final currentBattingTeamId =
        isFirstInnings ? widget.homeTeamId : widget.awayTeamId;
    final currentBowlingTeamId =
        isFirstInnings ? widget.awayTeamId : widget.homeTeamId;

    final selectedBattingTeamId = _scorecardViewTeamId.isNotEmpty
        ? _scorecardViewTeamId
        : currentBattingTeamId;
    final selectedBowlingTeamId = _scorecardViewTeamId.isNotEmpty
        ? (_scorecardViewTeamId == widget.homeTeamId
            ? widget.awayTeamId
            : widget.homeTeamId)
        : currentBowlingTeamId;

    final battingTeamName = selectedBattingTeamId == widget.homeTeamId
        ? widget.homeTeamName
        : widget.awayTeamName;
    final bowlingTeamName = selectedBowlingTeamId == widget.homeTeamId
        ? widget.homeTeamName
        : widget.awayTeamName;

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
                      isCricket
                          ? Icons.sports_cricket_rounded
                          : isFootball
                              ? Icons.sports_soccer_rounded
                              : Icons.scoreboard_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr('LIVE SQUAD SCORECARD'),
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            letterSpacing: 0.5),
                      ),
                    ),
                    if (!widget.isFullView)
                      TextButton.icon(
                        onPressed: widget.onOpenFullScorecard,
                        icon: const Icon(Icons.fullscreen_rounded, size: 14),
                        label: Text(context.tr('Full View'),
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.bold)),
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
                        label: Text(
                          context.tr('Current Innings'),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: _scorecardViewTeamId.isEmpty
                                ? AppColors.primary
                                : Colors.black87,
                          ),
                        ),
                        selected: _scorecardViewTeamId.isEmpty,
                        checkmarkColor: AppColors.primary,
                        selectedColor: AppColors.primary.withAlpha(32),
                        backgroundColor: Colors.grey.shade100,
                        side: BorderSide(
                          color: _scorecardViewTeamId.isEmpty
                              ? AppColors.primary
                              : Colors.grey.shade300,
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _scorecardViewTeamId = '');
                        },
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: Text(
                          widget.homeTeamName,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: _scorecardViewTeamId == widget.homeTeamId
                                ? AppColors.primary
                                : Colors.black87,
                          ),
                        ),
                        selected: _scorecardViewTeamId == widget.homeTeamId,
                        checkmarkColor: AppColors.primary,
                        selectedColor: AppColors.primary.withAlpha(32),
                        backgroundColor: Colors.grey.shade100,
                        side: BorderSide(
                          color: _scorecardViewTeamId == widget.homeTeamId
                              ? AppColors.primary
                              : Colors.grey.shade300,
                        ),
                        onSelected: (val) {
                          if (val) {
                            setState(
                                () => _scorecardViewTeamId = widget.homeTeamId);
                          }
                        },
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: Text(
                          widget.awayTeamName,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: _scorecardViewTeamId == widget.awayTeamId
                                ? AppColors.primary
                                : Colors.black87,
                          ),
                        ),
                        selected: _scorecardViewTeamId == widget.awayTeamId,
                        checkmarkColor: AppColors.primary,
                        selectedColor: AppColors.primary.withAlpha(32),
                        backgroundColor: Colors.grey.shade100,
                        side: BorderSide(
                          color: _scorecardViewTeamId == widget.awayTeamId
                              ? AppColors.primary
                              : Colors.grey.shade300,
                        ),
                        onSelected: (val) {
                          if (val) {
                            setState(
                                () => _scorecardViewTeamId = widget.awayTeamId);
                          }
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Text(context.tr('🏏 Batting:'),
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 6),
                  Text(battingTeamName,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary)),
                ],
              ),
            ),
            CricketBattingTable(
              teamId: selectedBattingTeamId,
              registeredPlayers: widget.registeredPlayers,
              striker: widget.striker,
              nonStriker: widget.nonStriker,
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Text(context.tr('⚾ Bowling:'),
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 6),
                  Text(bowlingTeamName,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange)),
                ],
              ),
            ),
            CricketBowlingTable(
              teamId: selectedBowlingTeamId,
              registeredPlayers: widget.registeredPlayers,
              bowler: widget.bowler,
            ),
          ] else if (isFootball) ...[
            SportSquadTable(
                title: '⚽ ${widget.homeTeamName}',
                teamId: widget.homeTeamId,
                sportType: 'football',
                registeredPlayers: widget.registeredPlayers),
            const Divider(height: 1),
            SportSquadTable(
                title: '⚽ ${widget.awayTeamName}',
                teamId: widget.awayTeamId,
                sportType: 'football',
                registeredPlayers: widget.registeredPlayers),
          ] else if (isBasketball) ...[
            SportSquadTable(
                title: '🏀 ${widget.homeTeamName}',
                teamId: widget.homeTeamId,
                sportType: 'basketball',
                registeredPlayers: widget.registeredPlayers),
            const Divider(height: 1),
            SportSquadTable(
                title: '🏀 ${widget.awayTeamName}',
                teamId: widget.awayTeamId,
                sportType: 'basketball',
                registeredPlayers: widget.registeredPlayers),
          ] else if (isKabaddi) ...[
            SportSquadTable(
                title: '🤼 ${widget.homeTeamName}',
                teamId: widget.homeTeamId,
                sportType: 'kabaddi',
                registeredPlayers: widget.registeredPlayers),
            const Divider(height: 1),
            SportSquadTable(
                title: '🤼 ${widget.awayTeamName}',
                teamId: widget.awayTeamId,
                sportType: 'kabaddi',
                registeredPlayers: widget.registeredPlayers),
          ] else ...[
            SportSquadTable(
                title: '🎯 ${widget.homeTeamName}',
                teamId: widget.homeTeamId,
                sportType: 'general',
                registeredPlayers: widget.registeredPlayers),
            const Divider(height: 1),
            SportSquadTable(
                title: '🎯 ${widget.awayTeamName}',
                teamId: widget.awayTeamId,
                sportType: 'general',
                registeredPlayers: widget.registeredPlayers),
          ],
        ],
      ),
    );
  }
}

class CricketBattingTable extends StatelessWidget {
  final String teamId;
  final List<Map<String, dynamic>> registeredPlayers;
  final Map<String, dynamic>? striker;
  final Map<String, dynamic>? nonStriker;

  const CricketBattingTable({
    super.key,
    required this.teamId,
    required this.registeredPlayers,
    required this.striker,
    required this.nonStriker,
  });

  @override
  Widget build(BuildContext context) {
    final teamBatters = registeredPlayers
        .where((p) => p['teamId'] == teamId || teamId.isEmpty)
        .toList();
    if (teamBatters.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(12),
        child: Text(context.tr('No registered batters found'),
            style: TextStyle(fontSize: 11, color: Colors.grey)),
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
        headingTextStyle: const TextStyle(
            fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.grey),
        columns: [
          DataColumn(label: Text(context.tr('BATTER'))),
          DataColumn(label: Text(context.tr('STATUS'))),
          DataColumn(
              label: Text('R', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('B')),
          DataColumn(label: Text('4s')),
          DataColumn(label: Text('6s')),
          DataColumn(label: Text(context.tr('SR'))),
        ],
        rows: teamBatters.map((p) {
          final pId = p['id']?.toString() ?? '';
          final pName = p['name']?.toString() ?? 'Player';
          final isStriker = striker?['id'] == pId;
          final isNonStriker = nonStriker?['id'] == pId;
          final runs = isStriker
              ? (striker?['runs'] ?? 0)
              : isNonStriker
                  ? (nonStriker?['runs'] ?? 0)
                  : (p['runs'] ?? 0);
          final balls = isStriker
              ? (striker?['balls'] ?? 0)
              : isNonStriker
                  ? (nonStriker?['balls'] ?? 0)
                  : (p['balls'] ?? 0);
          final fours = isStriker
              ? (striker?['fours'] ?? 0)
              : isNonStriker
                  ? (nonStriker?['fours'] ?? 0)
                  : (p['fours'] ?? 0);
          final sixes = isStriker
              ? (striker?['sixes'] ?? 0)
              : isNonStriker
                  ? (nonStriker?['sixes'] ?? 0)
                  : (p['sixes'] ?? 0);
          final sr = balls > 0 ? (runs / balls) * 100 : 0.0;
          final isOut = p['isOut'] == true;
          final dismissalText = isOut
              ? (p['dismissalText'] ?? 'out')
              : (isStriker || isNonStriker
                  ? 'batting'
                  : (balls > 0 ? 'not out' : 'yet to bat'));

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
                    PlayerAvatar(
                      name: pName,
                      imageUrl: (p['avatar'] ?? p['profileImage'] ?? p['photoUrl'])?.toString(),
                      radius: 11,
                    ),
                    const SizedBox(width: 6),
                    if (isStriker)
                      const Text('⭐ ', style: TextStyle(fontSize: 10)),
                    Text(
                      pName,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: (isStriker || isNonStriker || isOut)
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: isOut
                            ? Colors.red
                            : (isStriker ? AppColors.primary : null),
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(
                isOut
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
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
                          color: (isStriker || isNonStriker)
                              ? AppColors.primaryGreen
                              : Colors.grey,
                          fontWeight: (isStriker || isNonStriker)
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
              ),
              DataCell(Text('$runs',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 11.5))),
              DataCell(Text('$balls', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$fours', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$sixes', style: const TextStyle(fontSize: 11))),
              DataCell(Text(sr.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 10.5, color: Colors.grey))),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class CricketBowlingTable extends StatelessWidget {
  final String teamId;
  final List<Map<String, dynamic>> registeredPlayers;
  final Map<String, dynamic>? bowler;

  const CricketBowlingTable({
    super.key,
    required this.teamId,
    required this.registeredPlayers,
    required this.bowler,
  });

  @override
  Widget build(BuildContext context) {
    final teamBowlers = registeredPlayers
        .where((p) => p['teamId'] == teamId || teamId.isEmpty)
        .toList();
    if (teamBowlers.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(12),
        child: Text(context.tr('No registered bowlers found'),
            style: TextStyle(fontSize: 11, color: Colors.grey)),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 18,
        horizontalMargin: 14,
        headingRowHeight: 32,
        dataRowMinHeight: 36,
        dataRowMaxHeight: 40,
        headingTextStyle: const TextStyle(
            fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.grey),
        columns: [
          DataColumn(label: Text(context.tr('BOWLER'))),
          DataColumn(label: Text('O')),
          DataColumn(label: Text('M')),
          DataColumn(label: Text('R')),
          DataColumn(
              label: Text('W', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text(context.tr('ECON'))),
        ],
        rows: teamBowlers.map((p) {
          final pId = p['id']?.toString() ?? '';
          final pName = p['name']?.toString() ?? 'Player';
          final isCurrentBowler = bowler?['id'] == pId;
          final overs = isCurrentBowler
              ? (bowler?['overs'] ?? '0.0')
              : (p['overs'] ?? '0.0');
          final maidens = p['maidens'] ?? 0;
          final runs = isCurrentBowler
              ? (bowler?['runs'] ?? 0)
              : (p['runsConceded'] ?? p['runs'] ?? 0);
          final wickets = isCurrentBowler
              ? (bowler?['wickets'] ?? 0)
              : (p['wicketsTaken'] ?? p['wickets'] ?? 0);
          final econ = isCurrentBowler
              ? (bowler?['economy'] ?? 0.0)
              : ((p['economy'] as num?)?.toDouble() ?? 0.0);

          return DataRow(
            color: WidgetStateProperty.resolveWith<Color?>((states) {
              if (isCurrentBowler) return Colors.orange.withAlpha(20);
              return null;
            }),
            cells: [
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PlayerAvatar(
                      name: pName,
                      imageUrl: (p['avatar'] ?? p['profileImage'] ?? p['photoUrl'])?.toString(),
                      radius: 11,
                    ),
                    const SizedBox(width: 6),
                    if (isCurrentBowler)
                      const Text('⚾ ', style: TextStyle(fontSize: 10)),
                    Text(
                      pName,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight:
                            isCurrentBowler ? FontWeight.bold : FontWeight.w500,
                        color: isCurrentBowler ? Colors.deepOrange : null,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(Text('$overs', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$maidens', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$runs', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$wickets',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11.5,
                      color: (wickets is num && wickets > 0)
                          ? Colors.deepOrange
                          : null))),
              DataCell(Text(econ.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 10.5, color: Colors.grey))),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class SportSquadTable extends StatelessWidget {
  final String title;
  final String teamId;
  final String sportType;
  final List<Map<String, dynamic>> registeredPlayers;

  const SportSquadTable({
    super.key,
    required this.title,
    required this.teamId,
    required this.sportType,
    required this.registeredPlayers,
  });

  @override
  Widget build(BuildContext context) {
    final teamPlayers = registeredPlayers
        .where((p) => p['teamId'] == teamId || teamId.isEmpty)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.primary)),
        ),
        if (teamPlayers.isEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Text(context.tr('No registered players for this squad'),
                style: TextStyle(fontSize: 11, color: Colors.grey)),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 18,
              horizontalMargin: 14,
              headingRowHeight: 32,
              dataRowMinHeight: 36,
              dataRowMaxHeight: 40,
              headingTextStyle: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey),
              columns: [
                DataColumn(label: Text(context.tr('PLAYER'))),
                DataColumn(label: Text(context.tr('ROLE'))),
                if (sportType == 'football') ...[
                  DataColumn(
                      label: Text(context.tr('GOALS'),
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text(context.tr('YELLOW'))),
                  DataColumn(label: Text(context.tr('RED'))),
                ] else if (sportType == 'basketball') ...[
                  DataColumn(
                      label: Text(context.tr('POINTS'),
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text(context.tr('FOULS'))),
                ] else if (sportType == 'kabaddi') ...[
                  DataColumn(
                      label: Text(context.tr('RAID PTS'),
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text(context.tr('TACKLE PTS'))),
                  DataColumn(label: Text(context.tr('TOTAL'))),
                ] else ...[
                  DataColumn(
                      label: Text(context.tr('POINTS'),
                          style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ],
              rows: teamPlayers.map((p) {
                final pName = p['name'] ?? 'Player';
                final pRole = p['role'] ?? 'Athlete';
                final pts = p['points'] ?? p['score'] ?? p['runs'] ?? 0;
                final goals = p['goals'] ?? 0;
                final yellows = p['yellowCards'] ?? 0;
                final reds = p['redCards'] ?? 0;
                final fouls = p['fouls'] ?? 0;
                final raidPts = p['raidPoints'] ?? 0;
                final tacklePts = p['tacklePoints'] ?? 0;

                return DataRow(
                  cells: [
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PlayerAvatar(
                            name: pName.toString(),
                            imageUrl: (p['avatar'] ?? p['profileImage'] ?? p['photoUrl'])?.toString(),
                            radius: 11,
                          ),
                          const SizedBox(width: 6),
                          Text(pName.toString(),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 11.5)),
                        ],
                      ),
                    ),
                    DataCell(Text(pRole,
                        style: const TextStyle(
                            fontSize: 10.5, color: Colors.grey))),
                    if (sportType == 'football') ...[
                      DataCell(Text('$goals',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11.5,
                              color: AppColors.primaryGreen))),
                      DataCell(Text('$yellows',
                          style: TextStyle(
                              fontSize: 11,
                              color: yellows > 0 ? Colors.amber[800] : null))),
                      DataCell(Text('$reds',
                          style: TextStyle(
                              fontSize: 11,
                              color: reds > 0 ? Colors.red : null))),
                    ] else if (sportType == 'basketball') ...[
                      DataCell(Text('$pts',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11.5,
                              color: AppColors.primary))),
                      DataCell(
                          Text('$fouls', style: const TextStyle(fontSize: 11))),
                    ] else if (sportType == 'kabaddi') ...[
                      DataCell(Text('$raidPts',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              color: AppColors.primaryGreen))),
                      DataCell(Text('$tacklePts',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              color: Colors.indigo))),
                      DataCell(Text('${raidPts + tacklePts}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11.5,
                              color: AppColors.primary))),
                    ] else ...[
                      DataCell(Text('$pts',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11.5,
                              color: AppColors.primary))),
                    ],
                  ],
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
