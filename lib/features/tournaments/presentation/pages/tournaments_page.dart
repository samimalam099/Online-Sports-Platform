import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../sports/presentation/widgets/location_header_widget.dart';
import '../../../sports/presentation/widgets/search_bar_widget.dart';
import '../../domain/entities/tournament_enums.dart';
import '../providers/tournament_providers.dart';
import '../widgets/tournament_card.dart';
import '../widgets/tournament_filter_sheet.dart';

class TournamentsPage extends ConsumerWidget {
  const TournamentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tournamentsAsync = ref.watch(tournamentsListProvider);
    final sortOption = ref.watch(tournamentSortOptionProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.insetAllMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Location Header
              const LocationHeaderWidget(),
              AppSpacing.gapSm,

              // Header Title & Filter / Sort Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Tournaments',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.filter_list_rounded),
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => const TournamentFilterSheet(),
                          );
                        },
                      ),
                      PopupMenuButton<TournamentSortOption>(
                        icon: const Icon(Icons.sort_rounded),
                        initialValue: sortOption,
                        onSelected: (option) {
                          ref
                              .read(tournamentSortOptionProvider.notifier)
                              .state = option;
                        },
                        itemBuilder: (context) => TournamentSortOption.values
                            .map(
                              (opt) => PopupMenuItem(
                                value: opt,
                                child: Text(opt.label),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ],
              ),
              AppSpacing.gapMd,

              // Search Bar
              SearchBarWidget(
                hintText: 'Search tournament, sport or organizer...',
                onChanged: (val) {
                  ref.read(tournamentSearchQueryProvider.notifier).state = val;
                },
              ),
              AppSpacing.gapMd,

              // Tournaments List
              tournamentsAsync.when(
                data: (tournaments) {
                  if (tournaments.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            const Icon(Icons.emoji_events_rounded,
                                size: 64, color: AppColors.lightTextMuted),
                            AppSpacing.gapMd,
                            Text(
                              'No tournaments found',
                              style: theme.textTheme.titleMedium,
                            ),
                            AppSpacing.gapXs,
                            Text(
                              'Try adjusting your search query or filter options.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.lightTextMuted,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tournaments.length,
                    separatorBuilder: (_, __) => AppSpacing.gapMd,
                    itemBuilder: (context, index) {
                      return TournamentCard(tournament: tournaments[index]);
                    },
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Text('Error loading tournaments: $err'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
