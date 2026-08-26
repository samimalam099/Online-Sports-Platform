import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../sports/presentation/widgets/search_bar_widget.dart';
import '../../domain/entities/academy_sort_option.dart';
import '../providers/academy_providers.dart';
import '../widgets/academy_card.dart';
import '../widgets/academy_filter_sheet.dart';

class AcademiesPage extends ConsumerWidget {
  const AcademiesPage({super.key});

  static const List<String> _sportsFilters = [
    'all',
    'Cricket',
    'Football',
    'Badminton',
    'Tennis',
    'Pickleball',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final academiesAsync = ref.watch(filteredAcademiesProvider);
    final selectedSport = ref.watch(academySportFilterProvider);
    final currentSort = ref.watch(academySortOptionProvider);
    final verifiedOnly = ref.watch(academyVerifiedOnlyFilterProvider);
    final minRating = ref.watch(academyMinRatingFilterProvider);
    final priceRange = ref.watch(academyPriceRangeFilterProvider);

    final hasActiveFilters =
        verifiedOnly || minRating != null || priceRange != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Academies'),
      ),
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.insetAllMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              SearchBarWidget(
                hintText: 'Search academy name or sport...',
                onChanged: (val) {
                  ref.read(academySearchQueryProvider.notifier).state = val;
                },
              ),
              AppSpacing.gapMd,

              // Filter Chips & Sort Options Bar
              Row(
                children: [
                  // Filter Sheet Button
                  Stack(
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.filter_list_rounded, size: 18),
                        label: const Text('Filters'),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: hasActiveFilters
                                ? AppColors.primary
                                : AppColors.darkBorder,
                          ),
                        ),
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (ctx) => const AcademyFilterSheet(),
                          );
                        },
                      ),
                      if (hasActiveFilters)
                        Positioned(
                          right: 4,
                          top: 4,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),

                  // Sort Option Dropdown
                  PopupMenuButton<AcademySortOption>(
                    initialValue: currentSort,
                    onSelected: (option) {
                      ref.read(academySortOptionProvider.notifier).state =
                          option;
                    },
                    itemBuilder: (ctx) =>
                        AcademySortOption.values.map((option) {
                      return PopupMenuItem<AcademySortOption>(
                        value: option,
                        child: Text(option.displayName),
                      );
                    }).toList(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: theme.cardTheme.color,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.darkBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.sort_rounded,
                              size: 16, color: AppColors.primary),
                          AppSpacing.gapXs,
                          Text(
                            currentSort.displayName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const Icon(Icons.arrow_drop_down_rounded,
                              color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              AppSpacing.gapSm,

              // Sport Category Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _sportsFilters.map((sport) {
                    final isSelected =
                        selectedSport.toLowerCase() == sport.toLowerCase();
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(sport == 'all' ? 'All Sports' : sport),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSelected ? AppColors.darkBackground : null,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: (_) {
                          ref.read(academySportFilterProvider.notifier).state =
                              sport;
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              AppSpacing.gapMd,

              // Academies Catalog List
              Expanded(
                child: academiesAsync.when(
                  data: (academies) {
                    if (academies.isEmpty) {
                      return AppEmptyView(
                        title: 'No Academies Found',
                        subtitle:
                            'No sports academies match your active search or filters.',
                        icon: Icons.school_outlined,
                        actionText: 'Clear All Filters',
                        onAction: () {
                          ref.read(academySearchQueryProvider.notifier).state =
                              '';
                          ref.read(academySportFilterProvider.notifier).state =
                              'all';
                          ref
                              .read(academyVerifiedOnlyFilterProvider.notifier)
                              .state = false;
                          ref
                              .read(academyMinRatingFilterProvider.notifier)
                              .state = null;
                          ref
                              .read(academyPriceRangeFilterProvider.notifier)
                              .state = null;
                        },
                      );
                    }
                    return ListView.separated(
                      itemCount: academies.length,
                      separatorBuilder: (_, __) => AppSpacing.gapSm,
                      itemBuilder: (ctx, i) =>
                          AcademyCard(academy: academies[i]),
                    );
                  },
                  loading: () =>
                      const AppLoading(message: 'Searching academies...'),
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
