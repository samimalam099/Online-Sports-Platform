import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/sports_match.dart';
import '../providers/match_providers.dart';
import '../widgets/live_scoreboard_widget.dart';
import '../../../tournaments/presentation/widgets/scoring/live_squad_scorecard_tables.dart';

import '../../../../core/localization/app_localizations.dart';
class MatchDetailPage extends ConsumerStatefulWidget {
  final String matchId;

  const MatchDetailPage({super.key, required this.matchId});

  @override
  ConsumerState<MatchDetailPage> createState() => _MatchDetailPageState();
}

class _MatchDetailPageState extends ConsumerState<MatchDetailPage> {
  String _selectedTeamId = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final matchAsync = ref.watch(matchDetailsProvider(widget.matchId));
    final liveUpdateAsync = ref.watch(liveMatchStreamProvider(widget.matchId));
    final scorecardAsync = ref.watch(matchScorecardProvider(widget.matchId));
    final followedMatches = ref.watch(followedMatchesProvider);
    final isFollowed = followedMatches.contains(widget.matchId);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Match Details')),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.invalidate(matchDetailsProvider(widget.matchId));
              ref.invalidate(matchScorecardProvider(widget.matchId));
            },
            tooltip: context.tr('Refresh Scorecard'),
          ),
          IconButton(
            icon: Icon(
              isFollowed
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_none_rounded,
              color: isFollowed ? AppColors.primary : null,
            ),
            onPressed: () {
              ref.read(followedMatchesProvider.notifier).toggleFollow(widget.matchId);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isFollowed
                      ? context.tr('Unfollowed match notifications.')
                      : context.tr('Following match! You will receive live score notifications.')),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: matchAsync.when(
        data: (match) {
          if (match == null) {
            return Center(child: Text(context.tr('Match not found.')));
          }

          final currentMatch = match.isLive
              ? liveUpdateAsync.maybeWhen(
                  data: (update) => match.copyWith(score: update.score),
                  orElse: () => match,
                )
              : match;

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tournament & Round Tag
                if (currentMatch.tournamentName != null) ...[
                  Row(
                    children: [
                      const Icon(Icons.emoji_events_rounded,
                          size: 16, color: AppColors.primary),
                      AppSpacing.gapXs,
                      Text(
                        '${currentMatch.tournamentName} • ${currentMatch.round.label}',
                        style: AppTypography.h3.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gapSm,
                ],

                // Live Scoreboard Widget
                LiveScoreboardWidget(match: currentMatch),
                AppSpacing.gapLg,

                // 🏏 Full Match Scorecard (Batting & Bowling Tables for Spectators & Users)
                scorecardAsync.when(
                  data: (scorecardData) => _buildFullScorecardCard(currentMatch, scorecardData),
                  loading: () => const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                  error: (err, _) => const SizedBox.shrink(),
                ),
                AppSpacing.gapLg,

                // Match Meta Info Card
                Card(
                  child: Padding(
                    padding: AppSpacing.insetAllMd,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.calendar_month_rounded,
                              color: AppColors.primary),
                          title: Text(context.tr('Date & Time')),
                          subtitle: Text(
                              context.tr('{scheduledDate} at {startTime}', {'scheduledDate': '${currentMatch.scheduledDate}', 'startTime': '${currentMatch.startTime}'})),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.stadium_rounded,
                              color: AppColors.primary),
                          title: Text(currentMatch.venueName),
                          subtitle: Text(currentMatch.venueAddress),
                          trailing: IconButton(
                            icon: const Icon(Icons.directions_rounded),
                            onPressed: () {
                              context.push(
                                '/map?lat=${currentMatch.latitude}&lng=${currentMatch.longitude}&title=${Uri.encodeComponent(currentMatch.venueName)}',
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,

                // Match Commentary & Events Stream
                scorecardAsync.when(
                  data: (scorecardData) {
                    final recentEvents = scorecardData['recentEvents'] is List
                        ? scorecardData['recentEvents'] as List
                        : [];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('Match Commentary & Events'), style: AppTypography.h2),
                        AppSpacing.gapSm,
                        if (recentEvents.isEmpty)
                          Padding(
                            padding: AppSpacing.insetAllMd,
                            child: Text(
                              context.tr('No match events recorded yet.'),
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.lightTextMuted),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: recentEvents.length,
                            separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final evt = recentEvents[index] is Map ? recentEvents[index] as Map : {};
                              final type = (evt['eventType'] ?? '').toString();
                              final val = evt['eventValue'] ?? 0;
                              final period = (evt['period'] ?? 'INNINGS_1').toString();
                              final meta = evt['metadata'] is Map ? evt['metadata'] as Map : {};

                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: type == 'WICKET'
                                      ? Colors.red.withAlpha(30)
                                      : type == 'FOUR' || type == 'SIX'
                                          ? AppColors.primaryGreen.withAlpha(30)
                                          : AppColors.primary.withAlpha(30),
                                  child: Icon(
                                    type == 'WICKET'
                                        ? Icons.cancel_rounded
                                        : type == 'FOUR' || type == 'SIX'
                                            ? Icons.sports_baseball_rounded
                                            : Icons.flash_on_rounded,
                                    size: 18,
                                    color: type == 'WICKET'
                                        ? Colors.red
                                        : type == 'FOUR' || type == 'SIX'
                                            ? AppColors.primaryGreen
                                            : AppColors.primary,
                                  ),
                                ),
                                title: Text(
                                  match.sportName.toLowerCase().contains('cricket')
                                      ? context.tr('{type} (+ {val} runs) • {period}', {'type': '$type', 'val': '$val', 'period': '$period'})
                                      : '$type${val != 0 ? ' ($val)' : ''} • $period',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                subtitle: Text(
                                  meta['dismissalText'] ?? meta['commentary'] ?? meta['extraType'] ?? context.tr('Event recorded'),
                                  style: const TextStyle(fontSize: 11.5),
                                ),
                              );
                            },
                          ),
                      ],
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
      ),
    );
  }

  Widget _buildFullScorecardCard(SportsMatch match, Map<String, dynamic> scorecardData) {
    final players = scorecardData['players'] is List
        ? scorecardData['players'] as List
        : scorecardData['playerStats'] is List
            ? scorecardData['playerStats'] as List
            : [];

    final teamAId = match.teamAId;
    final teamBId = match.teamBId;
    final teamAName = match.teamAName;
    final teamBName = match.teamBName;

    final selectedBattingTeamId = _selectedTeamId.isNotEmpty ? _selectedTeamId : teamAId;
    final selectedBowlingTeamId = selectedBattingTeamId == teamAId ? teamBId : teamAId;
    final battingTeamName = selectedBattingTeamId == teamAId ? teamAName : teamBName;
    final bowlingTeamName = selectedBowlingTeamId == teamAId ? teamAName : teamBName;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.bar_chart_rounded, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('FULL MATCH SCORECARD'),
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Team Selector Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    avatar: const Icon(Icons.shield_rounded, size: 14),
                    label: Text(teamAName, style: const TextStyle(fontSize: 11.5)),
                    selected: selectedBattingTeamId == teamAId,
                    selectedColor: AppColors.primary.withAlpha(35),
                    onSelected: (val) {
                      if (val) setState(() => _selectedTeamId = teamAId);
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    avatar: const Icon(Icons.shield_outlined, size: 14),
                    label: Text(teamBName, style: const TextStyle(fontSize: 11.5)),
                    selected: selectedBattingTeamId == teamBId,
                    selectedColor: AppColors.primary.withAlpha(35),
                    onSelected: (val) {
                      if (val) setState(() => _selectedTeamId = teamBId);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            if (match.sportName.toLowerCase().contains('cricket')) ...[
              // 1. Batting Performance Table
              Row(
                children: [
                  Text(context.tr('🏏 Batting Performance'), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text(battingTeamName, style: const TextStyle(fontSize: 11.5, color: AppColors.primary, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 6),
              _buildBattingTable(players.cast<Map<String, dynamic>>(), selectedBattingTeamId),
              const SizedBox(height: 16),
              const Divider(),

              // 2. Bowling Performance Table
              Row(
                children: [
                  Text(context.tr('⚾ Bowling Performance'), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text(bowlingTeamName, style: const TextStyle(fontSize: 11.5, color: Colors.deepOrange, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 6),
              _buildBowlingTable(players.cast<Map<String, dynamic>>(), selectedBowlingTeamId),
            ] else ...[
              Builder(
                builder: (_) {
                  final s = match.sportName.toLowerCase();
                  final sportType = (s.contains('foot') || s.contains('soccer'))
                      ? 'football'
                      : s.contains('basket')
                          ? 'basketball'
                          : s.contains('kabaddi')
                              ? 'kabaddi'
                              : 'general';
                  return SportSquadTable(
                    title: battingTeamName,
                    teamId: selectedBattingTeamId,
                    sportType: sportType,
                    registeredPlayers: players.cast<Map<String, dynamic>>(),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBattingTable(List<Map<String, dynamic>> allPlayers, String teamId) {
    final teamBatters = allPlayers
        .where((p) => p['teamId']?.toString() == teamId || teamId.isEmpty)
        .toList();

    if (teamBatters.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text(context.tr('No squad player data recorded for this team.'), style: TextStyle(fontSize: 11, color: Colors.grey)),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 14,
        horizontalMargin: 8,
        headingRowHeight: 32,
        dataRowMinHeight: 36,
        dataRowMaxHeight: 40,
        headingTextStyle: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.grey),
        columns: [
          DataColumn(label: Text(context.tr('BATTER'))),
          DataColumn(label: Text(context.tr('STATUS'))),
          DataColumn(label: Text('R', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('B')),
          DataColumn(label: Text('4s')),
          DataColumn(label: Text('6s')),
          DataColumn(label: Text(context.tr('SR'))),
        ],
        rows: teamBatters.map((p) {
          final pName = p['name']?.toString() ?? 'Player';
          final runs = (p['runs'] as num?)?.toInt() ?? 0;
          final balls = (p['balls'] as num?)?.toInt() ?? 0;
          final fours = (p['fours'] as num?)?.toInt() ?? 0;
          final sixes = (p['sixes'] as num?)?.toInt() ?? 0;
          final sr = (p['strikeRate'] as num?)?.toDouble() ?? (balls > 0 ? (runs / balls) * 100 : 0.0);
          final isOut = p['isOut'] == true;
          final dismissalText = isOut
              ? (p['dismissalText'] ?? 'out')
              : (balls > 0 ? 'not out' : 'yet to bat');

          return DataRow(
            color: WidgetStateProperty.resolveWith<Color?>((states) {
              if (isOut) return Colors.red.withAlpha(15);
              if (balls > 0 && !isOut) return AppColors.primaryGreen.withAlpha(15);
              return null;
            }),
            cells: [
              DataCell(
                Text(
                  pName,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: isOut ? Colors.red.shade900 : null,
                  ),
                ),
              ),
              DataCell(
                isOut
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.withAlpha(25),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          dismissalText.toUpperCase(),
                          style: const TextStyle(fontSize: 9, color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                      )
                    : Text(
                        dismissalText,
                        style: TextStyle(
                          fontSize: 10,
                          color: balls > 0 ? AppColors.primaryGreen : Colors.grey,
                          fontWeight: balls > 0 ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
              ),
              DataCell(Text('$runs', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5))),
              DataCell(Text('$balls', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$fours', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$sixes', style: const TextStyle(fontSize: 11))),
              DataCell(Text(sr.toStringAsFixed(1), style: const TextStyle(fontSize: 10, color: Colors.grey))),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBowlingTable(List<Map<String, dynamic>> allPlayers, String teamId) {
    final teamBowlers = allPlayers
        .where((p) => p['teamId']?.toString() == teamId || teamId.isEmpty)
        .toList();

    if (teamBowlers.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text(context.tr('No squad bowler data recorded for this team.'), style: TextStyle(fontSize: 11, color: Colors.grey)),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 18,
        horizontalMargin: 8,
        headingRowHeight: 32,
        dataRowMinHeight: 36,
        dataRowMaxHeight: 40,
        headingTextStyle: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.grey),
        columns: [
          DataColumn(label: Text(context.tr('BOWLER'))),
          DataColumn(label: Text('O')),
          DataColumn(label: Text('R')),
          DataColumn(label: Text('W', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text(context.tr('ECON'))),
        ],
        rows: teamBowlers.map((p) {
          final pName = p['name']?.toString() ?? 'Player';
          final overs = (p['overs'] ?? '0.0').toString();
          final runs = (p['runsConceded'] ?? p['runs'] as num?)?.toInt() ?? 0;
          final wickets = (p['wicketsTaken'] ?? p['wickets'] as num?)?.toInt() ?? 0;
          final econ = (p['economy'] as num?)?.toDouble() ?? 0.0;

          return DataRow(
            color: WidgetStateProperty.resolveWith<Color?>((states) {
              if (wickets > 0) return Colors.deepOrange.withAlpha(15);
              return null;
            }),
            cells: [
              DataCell(
                Text(
                  pName,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
              ),
              DataCell(Text(overs, style: const TextStyle(fontSize: 11))),
              DataCell(Text('$runs', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$wickets', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: Colors.deepOrange))),
              DataCell(Text(econ.toStringAsFixed(2), style: const TextStyle(fontSize: 10, color: Colors.grey))),
            ],
          );
        }).toList(),
      ),
    );
  }
}
