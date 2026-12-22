import 'package:flutter/material.dart';
import '../../../../../app/theme/app_colors.dart';
import 'live_squad_scorecard_tables.dart';

import '../../../../../core/localization/app_localizations.dart';
class CricketPlayerSelectionSheets {
  static void openSelectBatterSheet({
    required BuildContext context,
    required bool isStriker,
    bool isNewBatterAfterWicket = false,
    required bool isFirstInnings,
    required String homeTeamId,
    required String homeTeamName,
    required String awayTeamId,
    required String awayTeamName,
    String? explicitBattingTeamId,
    String? explicitBattingTeamName,
    required List<Map<String, dynamic>> registeredPlayers,
    required String? currentStrikerId,
    required String? currentNonStrikerId,
    required void Function(Map<String, dynamic> player, bool isStriker)
        onBatterSelected,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final activeBattingTeamId = (explicitBattingTeamId != null && explicitBattingTeamId.isNotEmpty)
            ? explicitBattingTeamId
            : (isFirstInnings ? homeTeamId : awayTeamId);
        final activeBattingTeamName = (explicitBattingTeamName != null && explicitBattingTeamName.isNotEmpty)
            ? explicitBattingTeamName
            : (activeBattingTeamId == homeTeamId ? homeTeamName : awayTeamName);
        final battingTeamPlayers = registeredPlayers
            .where((p) =>
                p['teamId'] == activeBattingTeamId ||
                activeBattingTeamId.isEmpty)
            .toList();
        final displayList = battingTeamPlayers.isNotEmpty
            ? battingTeamPlayers
            : registeredPlayers;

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
                          color: isNewBatterAfterWicket
                              ? Colors.red.withAlpha(25)
                              : AppColors.primary.withAlpha(25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          isNewBatterAfterWicket
                              ? Icons.person_add_alt_1_rounded
                              : Icons.sports_cricket_rounded,
                          color: isNewBatterAfterWicket
                              ? Colors.red
                              : AppColors.primary,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isNewBatterAfterWicket
                            ? ctx.tr('SELECT NEXT INCOMING BATTER')
                            : (isStriker
                                ? 'SELECT STRIKER BATTER'
                                : 'SELECT NON-STRIKER BATTER'),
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
                ctx.tr('Showing registered squad for {activeBattingTeamName} • Tap to send in batter', {'activeBattingTeamName': '$activeBattingTeamName'}),
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const Divider(),
              Expanded(
                child: displayList.isEmpty
                    ? Center(
                        child:
                            Text(ctx.tr('No registered batters found for this team')))
                    : ListView.builder(
                        itemCount: displayList.length,
                        itemBuilder: (context, index) {
                          final p = displayList[index];
                          final pId = p['id'].toString();
                          final pName =
                              p['name']?.toString() ?? 'Player ${index + 1}';
                          final pRole = p['role']?.toString() ?? 'Batter';
                          final pCode = p['code']?.toString() ??
                              'PX-IND-${pId.substring(0, pId.length > 4 ? 4 : pId.length).toUpperCase()}';
                          final isCurrentStriker = currentStrikerId == pId;
                          final isCurrentNonStriker =
                              currentNonStrikerId == pId;
                          final isOut = p['isOut'] == true;
                          final isCurrentlyAtCrease =
                              isCurrentStriker || isCurrentNonStriker;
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
                                  isOut
                                      ? '✕'
                                      : pName.substring(0, 1).toUpperCase(),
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
                                        decoration: isOut
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                  ),
                                  if (isOut)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade100,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                            color: Colors.red.shade300),
                                      ),
                                      child: Text(
                                        (p['dismissalText'] ?? 'OUT')
                                            .toString()
                                            .toUpperCase(),
                                        style: TextStyle(
                                            fontSize: 8.5,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red.shade900),
                                      ),
                                    )
                                  else
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade50,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                            color: Colors.blue.shade200),
                                      ),
                                      child: Text(
                                        pRole.toUpperCase(),
                                        style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.blue.shade900),
                                      ),
                                    ),
                                ],
                              ),
                              subtitle: Text(
                                isOut
                                    ? 'Dismissed • ${p['runs'] ?? 0} runs (${p['balls'] ?? 0} balls)'
                                    : 'ID: $pCode • ${p['teamName'] ?? "Squad"}',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: isOut
                                        ? Colors.red.shade700
                                        : Colors.grey),
                              ),
                              trailing: isOut
                                  ? Chip(
                                      label: Text(context.tr('DISMISSED'),
                                          style: TextStyle(
                                              fontSize: 9,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold)),
                                      backgroundColor: Colors.red,
                                    )
                                  : isCurrentStriker
                                      ? Chip(
                                          label: Text(context.tr('⭐ Striker'),
                                              style: TextStyle(
                                                  fontSize: 9,
                                                  color: Colors.white)),
                                          backgroundColor: AppColors.primary)
                                      : isCurrentNonStriker
                                          ? Chip(
                                              label: Text(context.tr('Non-Striker'),
                                                  style:
                                                      TextStyle(fontSize: 9)))
                                          : ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.primaryGreen,
                                                foregroundColor: Colors.white,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 6),
                                                minimumSize: Size.zero,
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                              ),
                                              onPressed: () {
                                                Navigator.pop(ctx);
                                                onBatterSelected(p, isStriker);
                                              },
                                              icon: const Icon(
                                                  Icons.sports_cricket_rounded,
                                                  size: 12),
                                              label: Text(context.tr('Send In'),
                                                  style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.bold)),
                                            ),
                              onTap: isAvailable
                                  ? () {
                                      Navigator.pop(ctx);
                                      onBatterSelected(p, isStriker);
                                    }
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

  static void openSelectBowlerSheet({
    required BuildContext context,
    required bool isFirstInnings,
    required String homeTeamId,
    required String homeTeamName,
    required String awayTeamId,
    required String awayTeamName,
    String? explicitBowlingTeamId,
    String? explicitBowlingTeamName,
    required List<Map<String, dynamic>> registeredPlayers,
    required String? currentBowlerId,
    required void Function(Map<String, dynamic> bowler) onBowlerSelected,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final activeBowlingTeamId = (explicitBowlingTeamId != null && explicitBowlingTeamId.isNotEmpty)
            ? explicitBowlingTeamId
            : (isFirstInnings ? awayTeamId : homeTeamId);
        final activeBowlingTeamName = (explicitBowlingTeamName != null && explicitBowlingTeamName.isNotEmpty)
            ? explicitBowlingTeamName
            : (activeBowlingTeamId == awayTeamId ? awayTeamName : homeTeamName);
        final bowlingTeamPlayers = registeredPlayers
            .where((p) =>
                p['teamId'] == activeBowlingTeamId ||
                activeBowlingTeamId.isEmpty)
            .toList();
        final displayList = bowlingTeamPlayers.isNotEmpty
            ? bowlingTeamPlayers
            : registeredPlayers;

        return Container(
          padding: const EdgeInsets.all(16),
          height: MediaQuery.of(context).size.height * 0.65,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(ctx.tr('SELECT BOWLER'),
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Text(
                ctx.tr('Showing registered squad for {activeBowlingTeamName}', {'activeBowlingTeamName': '$activeBowlingTeamName'}),
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const Divider(),
              Expanded(
                child: displayList.isEmpty
                    ? Center(
                        child: Text(
                            ctx.tr('No registered bowlers found for bowling team')))
                    : ListView.builder(
                        itemCount: displayList.length,
                        itemBuilder: (context, index) {
                          final p = displayList[index];
                          final pId = p['id'].toString();
                          final pName =
                              p['name']?.toString() ?? 'Bowler ${index + 1}';
                          final pRole = p['role']?.toString() ?? 'Bowler';
                          final pCode = p['code']?.toString() ??
                              'PX-IND-${pId.substring(0, 4).toUpperCase()}';
                          final isCurrentBowler = currentBowlerId == pId;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            color: isCurrentBowler
                                ? Colors.orange.withAlpha(15)
                                : null,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.orange.withAlpha(30),
                                child: Text(pName.substring(0, 1).toUpperCase(),
                                    style:
                                        const TextStyle(color: Colors.orange)),
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                      child: Text(pName,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13))),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade50,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                          color: Colors.orange.shade200),
                                    ),
                                    child: Text(
                                      pRole.toUpperCase(),
                                      style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.orange.shade900),
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Text(
                                  'ID: $pCode • ${p['teamName'] ?? "Squad"}'),
                              trailing: isCurrentBowler
                                  ? Chip(
                                      label: Text(context.tr('⚾ Bowler'),
                                          style: TextStyle(
                                              fontSize: 9,
                                              color: Colors.white)),
                                      backgroundColor: Colors.orange)
                                  : const Icon(Icons.add_circle_outline_rounded,
                                      color: Colors.orange),
                              onTap: () {
                                Navigator.pop(ctx);
                                onBowlerSelected({
                                  'id': pId,
                                  'name': pName,
                                  'code': pCode,
                                  'overs': p['overs'] ?? '0.0',
                                  'runs': p['runsConceded'] ?? p['runs'] ?? 0,
                                  'wickets':
                                      p['wicketsTaken'] ?? p['wickets'] ?? 0,
                                  'economy':
                                      (p['economy'] as num?)?.toDouble() ?? 0.0,
                                });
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

  static void openBallByBallSheet({
    required BuildContext context,
    required List<Map<String, dynamic>> recentEvents,
  }) {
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
                  Text(ctx.tr('BALL-BY-BALL MATCH STREAM'),
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: recentEvents.isEmpty
                    ? Center(child: Text(ctx.tr('No match events recorded yet')))
                    : ListView.builder(
                        itemCount: recentEvents.length,
                        itemBuilder: (ctx, index) {
                          final evt = recentEvents[index];
                          final type = (evt['eventType'] ?? '').toString();
                          final val = evt['eventValue'] ?? 0;
                          final period = (evt['period'] ?? '').toString();
                          final meta = evt['metadata'] is Map
                              ? evt['metadata'] as Map
                              : {};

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
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              title: Text(ctx.tr('{type} (+{val} runs) • {period}', {'type': '$type', 'val': '$val', 'period': '$period'}),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12)),
                              subtitle: Text(
                                  'Details: ${meta['extraType'] ?? meta['wicketType'] ?? "Standard delivery"}'),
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

  static void openDeclareWinnerSheet({
    required BuildContext context,
    required String homeTeamId,
    required String homeTeamName,
    required String awayTeamId,
    required String awayTeamName,
    required int homeScore,
    required int homeWickets,
    required String homeOvers,
    required int awayScore,
    required int awayWickets,
    required String awayOvers,
    required bool isCricket,
    String sportName = '',
    required Future<void> Function(String winnerId, String resultText)
        onDeclareWinner,
  }) {
    final lowerSport = sportName.toLowerCase();
    final isGoalSport = lowerSport.contains('foot') ||
        lowerSport.contains('soccer') ||
        lowerSport.contains('hockey');
    final isSetSport = lowerSport.contains('volley') ||
        lowerSport.contains('badminton') ||
        lowerSport.contains('tennis') ||
        lowerSport.contains('table') ||
        lowerSport.contains('ping');

    String buildAutoMargin(String wId, String wName) {
      if (wId == 'TIED') return 'Match Tied!';
      final diff = (homeScore - awayScore).abs();
      if (isCricket) {
        final isChasingWinner = wId == awayTeamId && awayScore >= homeScore && homeScore > 0;
        if (isChasingWinner) {
          final wktsLeft = (10 - awayWickets).clamp(1, 10);
          return '$wName won by $wktsLeft wicket${wktsLeft == 1 ? '' : 's'}';
        }
        return diff > 0
            ? '$wName won by $diff run${diff == 1 ? '' : 's'}'
            : '$wName won the match!';
      }
      if (isGoalSport) {
        return diff > 0
            ? '$wName won by $diff goal${diff == 1 ? '' : 's'}'
            : '$wName won the match!';
      }
      return diff > 0
          ? '$wName won by $diff point${diff == 1 ? '' : 's'}'
          : '$wName won the match!';
    }

    String selectedWinnerId =
        awayScore > homeScore ? awayTeamId : homeTeamId;
    final initialWinnerName =
        selectedWinnerId == awayTeamId ? awayTeamName : homeTeamName;
    final resultController = TextEditingController(
      text: buildAutoMargin(selectedWinnerId, initialWinnerName),
    );
    String winnerResultText = resultController.text;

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
                      Row(
                        children: [
                          Icon(Icons.emoji_events_rounded,
                              color: Colors.amber, size: 22),
                          SizedBox(width: 8),
                          Text(
                            context.tr('DECLARE MATCH WINNER'),
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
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
                  Text(context.tr('Select Winner Team:'),
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 8),
                  Column(
                    children: [
                      RadioListTile<String>(
                        title: Text(homeTeamName,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(isCricket
                            ? context.tr('Score: {homeScore}/{homeWickets} ({homeOvers})', {'homeScore': '$homeScore', 'homeWickets': '$homeWickets', 'homeOvers': '$homeOvers'})
                            : context.tr('Score: {homeScore}', {'homeScore': '$homeScore'})),
                        value: homeTeamId,
                        groupValue: selectedWinnerId,
                        onChanged: (val) {
                          if (val != null) {
                            setSheetState(() {
                              selectedWinnerId = val;
                              winnerResultText = buildAutoMargin(val, homeTeamName);
                              resultController.text = winnerResultText;
                            });
                          }
                        },
                      ),
                      RadioListTile<String>(
                        title: Text(awayTeamName,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(isCricket
                            ? context.tr('Score: {awayScore}/{awayWickets} ({awayOvers})', {'awayScore': '$awayScore', 'awayWickets': '$awayWickets', 'awayOvers': '$awayOvers'})
                            : context.tr('Score: {awayScore}', {'awayScore': '$awayScore'})),
                        value: awayTeamId,
                        groupValue: selectedWinnerId,
                        onChanged: (val) {
                          if (val != null) {
                            setSheetState(() {
                              selectedWinnerId = val;
                              winnerResultText = buildAutoMargin(val, awayTeamName);
                              resultController.text = winnerResultText;
                            });
                          }
                        },
                      ),
                      RadioListTile<String>(
                        title: Text(context.tr('Match Tied / No Result'),
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(context.tr('Mark as Draw / Tied')),
                        value: 'TIED',
                        groupValue: selectedWinnerId,
                        onChanged: (val) {
                          if (val != null) {
                            setSheetState(() {
                              selectedWinnerId = val;
                              winnerResultText = 'Match Tied!';
                              resultController.text = winnerResultText;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  if (selectedWinnerId != 'TIED') ...[
                    const SizedBox(height: 12),
                    Text(
                      context.tr('Result / Win Margin:'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Builder(
                      builder: (_) {
                        final wName = selectedWinnerId == homeTeamId
                            ? homeTeamName
                            : awayTeamName;
                        final diff = (homeScore - awayScore).abs();
                        final wktsLeft = (10 - (selectedWinnerId == awayTeamId ? awayWickets : homeWickets)).clamp(1, 10);
                        final presets = <String>[
                          if (isCricket) ...[
                            '$wName won by ${diff > 0 ? diff : 1} run${diff == 1 ? '' : 's'}',
                            '$wName won by $wktsLeft wicket${wktsLeft == 1 ? '' : 's'}',
                          ] else if (isGoalSport) ...[
                            '$wName won by ${diff > 0 ? diff : 1} goal${diff == 1 ? '' : 's'}',
                          ] else ...[
                            '$wName won by ${diff > 0 ? diff : 1} point${diff == 1 ? '' : 's'}',
                            if (isSetSport) '$wName won by 2 sets',
                          ],
                          '$wName won (Walkover)',
                        ];
                        return Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: presets
                              .map(
                                (p) => ActionChip(
                                  label: Text(
                                    p,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  onPressed: () {
                                    setSheetState(() {
                                      winnerResultText = p;
                                      resultController.text = p;
                                    });
                                  },
                                ),
                              )
                              .toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: resultController,
                      decoration: InputDecoration(
                        labelText: context.tr('Edit Final Result Text'),
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (v) {
                        winnerResultText = v.trim().isEmpty
                            ? buildAutoMargin(
                                selectedWinnerId,
                                selectedWinnerId == homeTeamId
                                    ? homeTeamName
                                    : awayTeamName,
                              )
                            : v.trim();
                      },
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () async {
                        final finalText = resultController.text.trim().isNotEmpty
                            ? resultController.text.trim()
                            : winnerResultText;
                        Navigator.pop(ctx);
                        await onDeclareWinner(selectedWinnerId, finalText);
                      },
                      icon: const Icon(Icons.check_circle_rounded),
                      label: Text(context.tr('CONFIRM & END MATCH'),
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14)),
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

  static void openFullScorecardSheet({
    required BuildContext context,
    required String homeTeamId,
    required String homeTeamName,
    required String awayTeamId,
    required String awayTeamName,
    required int homeScore,
    required int homeWickets,
    required String homeOvers,
    required int awayScore,
    required int awayWickets,
    required String awayOvers,
    required List<Map<String, dynamic>> registeredPlayers,
    required Map<String, dynamic>? striker,
    required Map<String, dynamic>? nonStriker,
    required Map<String, dynamic>? bowler,
  }) {
    String selectedTeamId = homeTeamId;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final isHome = selectedTeamId == homeTeamId;
            final teamName = isHome ? homeTeamName : awayTeamName;
            final teamScore =
                isHome ? '$homeScore/$homeWickets' : '$awayScore/$awayWickets';
            final teamOvers = isHome ? homeOvers : awayOvers;

            final bowlingTeamId = isHome ? awayTeamId : homeTeamId;
            final bowlingTeamName = isHome ? awayTeamName : homeTeamName;

            return Container(
              padding: const EdgeInsets.all(16),
              height: MediaQuery.of(context).size.height * 0.85,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.bar_chart_rounded,
                              color: AppColors.primary, size: 20),
                          SizedBox(width: 8),
                          Text(
                            context.tr('FULL MATCH SCORECARD'),
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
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
                            homeTeamName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight:
                                  isHome ? FontWeight.bold : FontWeight.normal,
                              color: isHome ? Colors.white : null,
                            ),
                          ),
                          selected: isHome,
                          selectedColor: AppColors.primary,
                          onSelected: (val) {
                            if (val) {
                              setSheetState(() => selectedTeamId = homeTeamId);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          avatar: const Icon(Icons.shield_outlined, size: 16),
                          label: Text(
                            awayTeamName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight:
                                  !isHome ? FontWeight.bold : FontWeight.normal,
                              color: !isHome ? Colors.white : null,
                            ),
                          ),
                          selected: !isHome,
                          selectedColor: AppColors.primary,
                          onSelected: (val) {
                            if (val) {
                              setSheetState(() => selectedTeamId = awayTeamId);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Team Score Header Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: AppColors.primary.withAlpha(50)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              teamName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppColors.primary),
                            ),
                            Text(
                              context.tr('Innings • {teamOvers} overs', {'teamOvers': '$teamOvers'}),
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                        Text(
                          teamScore,
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary),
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
                          Row(
                            children: [
                              Text(context.tr('🏏 Batting Performance'),
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold)),
                              const Spacer(),
                              Text(teamName,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          CricketBattingTable(
                            teamId: selectedTeamId,
                            registeredPlayers: registeredPlayers,
                            striker: striker,
                            nonStriker: nonStriker,
                          ),
                          const SizedBox(height: 16),
                          const Divider(),
                          Row(
                            children: [
                              Text(context.tr('⚾ Bowling Performance'),
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold)),
                              const Spacer(),
                              Text(bowlingTeamName,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.deepOrange,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          CricketBowlingTable(
                            teamId: bowlingTeamId,
                            registeredPlayers: registeredPlayers,
                            bowler: bowler,
                          ),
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

  static void openMatchPerformanceSheet({
    required BuildContext context,
    required String matchId,
    required dynamic apiClient,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return FutureBuilder<dynamic>(
              future: apiClient.get('/matches/$matchId/player-performances'),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 48),
                          const SizedBox(height: 12),
                          Text(context.tr('Failed to load performance: {error}', {'error': '${snapshot.error}'})),
                        ],
                      ),
                    ),
                  );
                }

                final raw = snapshot.data;
                final data = raw is Map && raw['data'] is List ? raw['data'] as List : (raw is List ? raw : []);
                final title = (raw is Map && raw['title'] != null) ? raw['title'].toString() : 'Match Performance';
                final sportName = (raw is Map && raw['sport'] is Map) ? (raw['sport']['name'] ?? 'Sport').toString() : 'Official Stats';

                if (data.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.sports_score_rounded, size: 54, color: Colors.grey),
                          const SizedBox(height: 12),
                          Text(context.tr('No official player performances recorded yet.'),
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text(context.tr('Performance stats are automatically calculated when a match becomes FINAL.'),
                              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  );
                }

                return ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                              Text(context.tr('{sportName} • Official Verified Performances', {'sportName': '$sportName'}),
                                  style: const TextStyle(fontSize: 12, color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                      ],
                    ),
                    const Divider(height: 24),
                    ...data.map((p) {
                      final item = Map<String, dynamic>.from(p as Map);
                      final pName = item['playerName'] ?? 'Player';
                      final tName = item['teamName'] ?? 'Team';
                      final isWinner = item['isWinner'] == true;
                      final pom = item['isPlayerOfMatch'] == true;

                      final r = item['runs'] ?? 0;
                      final b = item['ballsFaced'] ?? 0;
                      final f = item['fours'] ?? 0;
                      final s = item['sixes'] ?? 0;
                      final w = item['wickets'] ?? 0;
                      final ov = item['oversBowled'] ?? '0.0';
                      final g = item['goals'] ?? 0;
                      final a = item['assists'] ?? 0;
                      final pts = item['points'] ?? 0;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: pom ? Colors.amber : (isWinner ? AppColors.primaryGreen.withAlpha(80) : Colors.grey.shade200),
                            width: pom ? 1.8 : 1.0,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: AppColors.primaryGreen.withAlpha(30),
                                    child: Text(
                                      pName.toString().isNotEmpty ? pName.toString().substring(0, 1).toUpperCase() : 'P',
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(pName.toString(),
                                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                                  overflow: TextOverflow.ellipsis),
                                            ),
                                            if (pom) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(4)),
                                                child: Text(context.tr('POTM'), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.orange)),
                                              ),
                                            ],
                                          ],
                                        ),
                                        Text(tName.toString(), style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                                      ],
                                    ),
                                  ),
                                  if (isWinner)
                                    Chip(
                                      visualDensity: VisualDensity.compact,
                                      backgroundColor: Color(0xFFE8F5E9),
                                      label: Text(context.tr('WINNER'), style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 12,
                                runSpacing: 4,
                                children: [
                                  if (r > 0 || b > 0)
                                    Text(context.tr('{r} runs ({b} b) [4s: {f}, 6s: {s}]', {'r': '$r', 'b': '$b', 'f': '$f', 's': '$s'}), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                  if (w > 0 || (ov != '0.0' && ov != '0'))
                                    Text(context.tr('{w} wkts ({ov} ov)', {'w': '$w', 'ov': '$ov'}), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.blue)),
                                  if (g > 0 || a > 0)
                                    Text(context.tr('{g} goals, {a} assists', {'g': '$g', 'a': '$a'}), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.indigo)),
                                  if (pts > 0)
                                    Text(context.tr('{pts} points', {'pts': '$pts'}), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.deepOrange)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}
