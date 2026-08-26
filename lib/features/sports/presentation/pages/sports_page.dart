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

class SportsPage extends ConsumerWidget {
  const SportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final filteredSportsAsync = ref.watch(filteredSportsProvider);
    final selectedCategory = ref.watch(selectedCategoryFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Sports'),
      ),
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.insetAllMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              const SearchBarWidget(
                hintText: 'Search by sport name or category...',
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
                            Text('No sports found',
                                style: theme.textTheme.titleMedium),
                            AppSpacing.gapXs,
                            Text(
                                'Try searching with a different term or clear filters.',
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
                      const AppLoading(message: 'Searching sports...'),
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
