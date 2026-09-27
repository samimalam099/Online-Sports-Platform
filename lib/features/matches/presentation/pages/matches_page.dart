import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../sports/presentation/widgets/location_header_widget.dart';
import '../../../sports/presentation/widgets/search_bar_widget.dart';
import '../../domain/entities/match_enums.dart';
import '../providers/match_providers.dart';
import '../widgets/match_card.dart';

class MatchesPage extends ConsumerWidget {
  const MatchesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scope = ref.watch(matchFilterScopeProvider);
    final matchesAsync = ref.watch(matchesListProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(matchesListProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.insetAllMd,
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Location Header
              const LocationHeaderWidget(),
              AppSpacing.gapSm,

              // Section Header: Matches Near You
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Matches Near You',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // Nearby / All India Toggle
                  SegmentedButton<MatchFilterScope>(
                    segments: const [
                      ButtonSegment(
                        value: MatchFilterScope.nearby,
                        label: Text('Nearby'),
                        icon: Icon(Icons.near_me_rounded, size: 14),
                      ),
                      ButtonSegment(
                        value: MatchFilterScope.allIndia,
                        label: Text('All India'),
                        icon: Icon(Icons.flag_rounded, size: 14),
                      ),
                    ],
                    selected: {scope},
                    onSelectionChanged: (set) {
                      ref.read(matchFilterScopeProvider.notifier).state =
                          set.first;
                    },
                  ),
                ],
              ),
              AppSpacing.gapMd,

              // Search Bar
              SearchBarWidget(
                hintText: 'Search match, team or tournament...',
                onChanged: (val) {
                  ref.read(matchSearchQueryProvider.notifier).state = val;
                },
              ),
              AppSpacing.gapMd,

              // Matches List
              matchesAsync.when(
                data: (matches) {
                  if (matches.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            const Icon(Icons.sports_rounded,
                                size: 64, color: AppColors.lightTextMuted),
                            AppSpacing.gapMd,
                            Text(
                              'No matches found',
                              style: theme.textTheme.titleMedium,
                            ),
                            AppSpacing.gapXs,
                            Text(
                              'Try adjusting your search query or scope filter.',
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
                    itemCount: matches.length,
                    separatorBuilder: (_, __) => AppSpacing.gapMd,
                    itemBuilder: (context, index) {
                      return MatchCard(match: matches[index]);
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
                    child: Text('Error loading matches: $err'),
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
