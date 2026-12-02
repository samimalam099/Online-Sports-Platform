import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../sports/presentation/widgets/location_header_widget.dart';
import '../../../sports/presentation/widgets/search_bar_widget.dart';
import '../../domain/entities/tournament_enums.dart';
import '../providers/tournament_providers.dart';
import '../widgets/tournament_card.dart';
import '../widgets/tournament_filter_sheet.dart';

import '../../../../core/localization/app_localizations.dart';
class TournamentsPage extends ConsumerWidget {
  const TournamentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tournamentsAsync = ref.watch(tournamentsListProvider);
    final sortOption = ref.watch(tournamentSortOptionProvider);
    final selectedLevel = ref.watch(selectedTournamentLevelProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: context.tr('Back'),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
        title: Text(context.tr('All Matches & Tournaments')),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(tournamentsListProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.insetAllMd,
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LocationHeaderWidget(),
              AppSpacing.gapSm,

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      context.tr('All Matches & Tournaments'),
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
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
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primary.withAlpha(40)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.workspace_premium_rounded, color: AppColors.primary, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr('Matches & Leagues View: View live scores, fixtures, standings & leaderboards.'),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.gapMd,

              SearchBarWidget(
                hintText: context.tr('Search tournament, sport or organizer...'),
                onChanged: (val) {
                  ref.read(tournamentSearchQueryProvider.notifier).state = val;
                },
              ),
              AppSpacing.gapSm,

              // Level Filter Horizontal List
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(context.tr('All Levels')),
                        selected: selectedLevel == null,
                        onSelected: (selected) {
                          if (selected) {
                            ref
                                .read(selectedTournamentLevelProvider.notifier)
                                .state = null;
                          }
                        },
                      ),
                    ),
                    ...TournamentLevel.values.map((lvl) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(lvl.label),
                          selected: selectedLevel == lvl,
                          onSelected: (selected) {
                            ref
                                .read(selectedTournamentLevelProvider.notifier)
                                .state = selected ? lvl : null;
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
              AppSpacing.gapMd,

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
                              context.tr('No tournaments found'),
                              style: theme.textTheme.titleMedium,
                            ),
                            AppSpacing.gapXs,
                            Text(
                              context.tr('Try adjusting your search query or filter options.'),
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
                    child: Column(
                      children: [
                        const Icon(Icons.wifi_off_rounded,
                            size: 48, color: AppColors.lightTextMuted),
                        AppSpacing.gapSm,
                        Text(
                          context.tr('Unable to connect to server'),
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        AppSpacing.gapXs,
                        TextButton.icon(
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(context.tr('Tap to retry')),
                          onPressed: () => ref.refresh(tournamentsListProvider),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  }
}
