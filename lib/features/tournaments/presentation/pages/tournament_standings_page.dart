import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/tournament_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class TournamentStandingsPage extends ConsumerWidget {
  final String tournamentId;

  const TournamentStandingsPage({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pointsTableAsync = ref.watch(pointsTableProvider(tournamentId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Points Table & Standings')),
      ),
      body: pointsTableAsync.when(
        data: (table) {
          if (table.entries.isEmpty) {
            return Center(child: Text(context.tr('Standings not updated yet.')));
          }

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  table.groupName,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Table(
                  columnWidths: const {
                    0: FlexColumnWidth(2.5),
                    1: FlexColumnWidth(1),
                    2: FlexColumnWidth(1),
                    3: FlexColumnWidth(1),
                    4: FlexColumnWidth(1),
                    5: FlexColumnWidth(1.2),
                    6: FlexColumnWidth(1.2),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(30),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(context.tr('Team'),
                              style: AppTypography.bodyMedium
                                  .copyWith(fontWeight: FontWeight.bold)),
                        ),
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text('P', textAlign: TextAlign.center),
                        ),
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text('W', textAlign: TextAlign.center),
                        ),
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text('L', textAlign: TextAlign.center),
                        ),
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text('D', textAlign: TextAlign.center),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(context.tr('NRR/GD'),
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 11)),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(context.tr('PTS'),
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    ...table.entries.map((st) {
                      return TableRow(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 8),
                            child: Row(
                              children: [
                                Text('${st.rank}. ${st.participantLogo}'),
                                AppSpacing.gapXs,
                                Expanded(
                                  child: Text(
                                    st.participantName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('${st.played}',
                                textAlign: TextAlign.center),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child:
                                Text('${st.won}', textAlign: TextAlign.center),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child:
                                Text('${st.lost}', textAlign: TextAlign.center),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('${st.drawn}',
                                textAlign: TextAlign.center),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              st.netRunRate >= 0
                                  ? '+${st.netRunRate.toStringAsFixed(2)}'
                                  : st.netRunRate.toStringAsFixed(2),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              '${st.points}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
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
}
