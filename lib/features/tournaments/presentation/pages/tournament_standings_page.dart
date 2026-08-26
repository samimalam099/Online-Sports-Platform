import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/tournament_providers.dart';

class TournamentStandingsPage extends ConsumerWidget {
  final String tournamentId;

  const TournamentStandingsPage({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final standingsAsync = ref.watch(tournamentStandingsProvider(tournamentId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournament Standings'),
      ),
      body: standingsAsync.when(
        data: (standings) {
          if (standings.isEmpty) {
            return const Center(child: Text('Standings not updated yet.'));
          }

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(3),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
                4: FlexColumnWidth(1),
                5: FlexColumnWidth(1.2),
              },
              children: [
                // Header
                TableRow(
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(30),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text('Team',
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
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text('PTS',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),

                // Rows
                ...standings.map((st) {
                  return TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 8),
                        child: Row(
                          children: [
                            Text(st.teamLogo),
                            AppSpacing.gapXs,
                            Expanded(
                              child: Text(
                                st.teamName,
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
                        child:
                            Text('${st.played}', textAlign: TextAlign.center),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text('${st.won}', textAlign: TextAlign.center),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text('${st.lost}', textAlign: TextAlign.center),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text('${st.drawn}', textAlign: TextAlign.center),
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
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
