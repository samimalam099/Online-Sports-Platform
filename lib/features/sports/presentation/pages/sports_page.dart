import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../domain/entities/sport_category.dart';
import '../providers/sports_providers.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/sport_card_widget.dart';
import '../widgets/sport_chip_widget.dart';

import '../../../../core/localization/app_localizations.dart';
class SportsPage extends ConsumerWidget {
  const SportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final filteredSportsAsync = ref.watch(filteredSportsProvider);
    final selectedCategory = ref.watch(selectedCategoryFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Discover Sports')),
      ),
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.insetAllMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              SearchBarWidget(
                hintText: context.tr('Search by sport name or category...'),
              ),
              AppSpacing.gapMd,

              // Horizontal Category Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: SportCategory.values.map((cat) {
                    final isSelected = selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: SportChipWidget(
                        category: cat,
                        isSelected: isSelected,
                        onTap: () {
                          ref
                              .read(selectedCategoryFilterProvider.notifier)
                              .state = cat;
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              AppSpacing.gapMd,

              // Sports List
              Expanded(
                child: filteredSportsAsync.when(
                  data: (sports) {
                    if (sports.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.search_off_rounded,
                                size: 64, color: Colors.grey),
                            AppSpacing.gapMd,
                            Text(context.tr('No sports found'),
                                style: theme.textTheme.titleMedium),
                            AppSpacing.gapXs,
                            Text(
                                context.tr('Try searching with a different term or clear filters.'),
                                style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      );
                    }
                    return ListView.separated(
                      itemCount: sports.length,
                      separatorBuilder: (_, __) => AppSpacing.gapSm,
                      itemBuilder: (ctx, i) =>
                          SportCardWidget(sport: sports[i]),
                    );
                  },
                  loading: () =>
                      AppLoading(message: context.tr('Searching sports...')),
                  error: (err, _) => AppErrorView(message: err.toString()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
