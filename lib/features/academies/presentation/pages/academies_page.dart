import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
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

import '../../../../core/localization/app_localizations.dart';
class AcademiesPage extends ConsumerWidget {
  const AcademiesPage({super.key});

  static const List<String> _sportsFilters = [
    'all',
    'Cricket',
    'Football',
    'Badminton',
    'Tennis',
    'Basketball',
    'Volleyball',
    'Table Tennis',
    'Athletics',
    'Chess',
    'Combat Sports',
    'Swimming',
    'Squash',
    'Golf',
    'Hockey',
    'Skating',
    'Kabaddi',
    'Kho-Kho',
    'Archery',
    'Shooting',
    'Martial Arts',
    'Esports',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final academiesAsync = ref.watch(filteredAcademiesProvider);
    final selectedSports = ref.watch(academySelectedSportsProvider);
    final currentSorts = ref.watch(academySortOptionsProvider);
    final verifiedOnly = ref.watch(academyVerifiedOnlyFilterProvider);
    final minRating = ref.watch(academyMinRatingFilterProvider);
    final priceRange = ref.watch(academyPriceRangeFilterProvider);

    final sortLabel = currentSorts.isEmpty
        ? context.tr('Sort')
        : currentSorts.length == 1
            ? context.tr(currentSorts.first.displayName)
            : '${context.tr(currentSorts.first.displayName)} (+${currentSorts.length - 1})';

    final hasActiveFilters =
        verifiedOnly || minRating != null || priceRange != null;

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
        title: Text(context.tr('Find Academies')),
      ),
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.insetAllMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              SearchBarWidget(
                hintText: context.tr('Search academy name or sport...'),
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
                        label: Text(context.tr('Filters')),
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

                  // Multi-Select Sort Button
                  InkWell(
                    onTap: () => _showMultiSortBottomSheet(context, ref),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: currentSorts.length > 1
                            ? AppColors.primary.withAlpha(20)
                            : theme.cardTheme.color,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: currentSorts.length > 1
                              ? AppColors.primary
                              : AppColors.darkBorder,
                          width: currentSorts.length > 1 ? 1.5 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.sort_rounded,
                              size: 16, color: AppColors.primary),
                          AppSpacing.gapXs,
                          Text(
                            sortLabel,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: currentSorts.length > 1
                                  ? AppColors.primary
                                  : null,
                            ),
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

              // Multi-Choice Sport Category Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _sportsFilters.map((sport) {
                    final normSport = sport.toLowerCase();
                    final isSelected = selectedSports.contains(normSport) ||
                        (normSport == 'all' && selectedSports.isEmpty);

                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        showCheckmark: isSelected && normSport != 'all',
                        label: Text(sport == 'all' ? context.tr('All Sports') : sport),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        checkmarkColor: Colors.white,
                        backgroundColor: theme.cardTheme.color,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: (_) {
                          if (normSport == 'all') {
                            ref.read(academySelectedSportsProvider.notifier).state = {'all'};
                            ref.read(academySportFilterProvider.notifier).state = 'all';
                          } else {
                            final current = ref.read(academySelectedSportsProvider);
                            if (current.contains(normSport) && current.length == 1) {
                              ref.read(academySelectedSportsProvider.notifier).state = {'all'};
                              ref.read(academySportFilterProvider.notifier).state = 'all';
                            } else {
                              ref.read(academySelectedSportsProvider.notifier).state = {normSport};
                              ref.read(academySportFilterProvider.notifier).state = normSport;
                            }
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              AppSpacing.gapMd,

              // Academies Catalog List
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(filteredAcademiesProvider);
                  },
                  child: academiesAsync.when(
                    data: (academies) {
                      if (academies.isEmpty) {
                        return SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: AppEmptyView(
                            title: context.tr('No Academies Found'),
                            subtitle:
                                context.tr('No sports academies match your active search or filters.'),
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
                          ),
                        );
                      }
                      return ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: academies.length,
                        separatorBuilder: (_, __) => AppSpacing.gapSm,
                        itemBuilder: (ctx, i) =>
                            AcademyCard(academy: academies[i]),
                      );
                    },
                    loading: () =>
                        AppLoading(message: context.tr('Searching academies...')),
                    error: (err, _) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: AppErrorView(message: err.toString()),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMultiSortBottomSheet(BuildContext context, WidgetRef ref) {
    final tempSelected = Set<AcademySortOption>.from(
        ref.read(academySortOptionsProvider));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.sort_rounded,
                                color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              context.tr('Sort Academies'),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              tempSelected.clear();
                              tempSelected.add(AcademySortOption.recommended);
                            });
                          },
                          child: Text(context.tr('Reset')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('Select one or multiple options (e.g. Recommended + Nearest + High Rating)'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 12),
                    ...AcademySortOption.values.map((option) {
                      final isChecked = tempSelected.contains(option);
                      return CheckboxListTile(
                        value: isChecked,
                        activeColor: AppColors.primary,
                        title: Text(
                          context.tr(option.displayName),
                          style: TextStyle(
                            fontWeight: isChecked
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        onChanged: (val) {
                          setModalState(() {
                            if (val == true) {
                              tempSelected.add(option);
                            } else {
                              if (tempSelected.length > 1) {
                                tempSelected.remove(option);
                              }
                            }
                          });
                        },
                      );
                    }),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          ref.read(academySortOptionsProvider.notifier).state =
                              Set<AcademySortOption>.from(tempSelected);
                          Navigator.of(ctx).pop();
                        },
                        child: Text(
                          context.tr('APPLY SORTING ({length})', {'length': '${tempSelected.length}'}),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
