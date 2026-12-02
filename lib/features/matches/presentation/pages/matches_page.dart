import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../../sports/presentation/widgets/location_header_widget.dart';
import '../../domain/entities/match_enums.dart';
import '../providers/match_providers.dart';
import '../widgets/match_card.dart';
import '../../../../core/localization/app_localizations.dart';

class MatchesPage extends ConsumerStatefulWidget {
  const MatchesPage({super.key});

  @override
  ConsumerState<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends ConsumerState<MatchesPage> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: ref.read(matchSearchQueryProvider));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scope = ref.watch(matchFilterScopeProvider);
    final currentFilter = ref.watch(matchFilterProvider);
    final matchesAsync = ref.watch(matchesListProvider);
    final locationAsync = ref.watch(locationProvider);

    final locationName = locationAsync.asData?.value.displayName ?? 'Nearby';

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
                // Top App/Location Header
                const LocationHeaderWidget(),
                AppSpacing.gapSm,

                // Section Header: Title & Compact Scope Switcher
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('matches'),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : AppColors.darkText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            scope == MatchFilterScope.nearby
                                ? '${context.tr('nearby_games')} $locationName'
                                : context.tr('all_india_tournaments'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Compact Pill Scope Switcher (Nearby / All India)
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceVariant
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withAlpha(20)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildScopePill(
                            label: context.tr('nearby'),
                            icon: Icons.near_me_rounded,
                            isSelected: scope == MatchFilterScope.nearby,
                            onTap: () {
                              ref.read(matchFilterScopeProvider.notifier).state =
                                  MatchFilterScope.nearby;
                            },
                            isDark: isDark,
                          ),
                          _buildScopePill(
                            label: context.tr('all_india'),
                            icon: Icons.public_rounded,
                            isSelected: scope == MatchFilterScope.allIndia,
                            onTap: () {
                              ref.read(matchFilterScopeProvider.notifier).state =
                                  MatchFilterScope.allIndia;
                            },
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapMd,

                // Dedicated Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withAlpha(20)
                          : const Color(0xFFE2E8F0),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextMuted,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) {
                            ref.read(matchSearchQueryProvider.notifier).state =
                                val;
                            setState(() {});
                          },
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white : AppColors.darkText,
                          ),
                          decoration: InputDecoration(
                            hintText: context.tr('search_matches_hint'),
                            hintStyle: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.darkTextMuted
                                  : AppColors.lightTextMuted,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            ref.read(matchSearchQueryProvider.notifier).state =
                                '';
                            setState(() {});
                          },
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                AppSpacing.gapSm,

                // Horizontal Status Filter Chips Bar
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildStatusFilterChip(
                        label: context.tr('all_matches'),
                        isSelected: currentFilter.status == null,
                        onTap: () {
                          ref.read(matchFilterProvider.notifier).state =
                              currentFilter.copyWith(clearStatus: true);
                        },
                        isDark: isDark,
                      ),
                      const SizedBox(width: 8),
                      _buildStatusFilterChip(
                        label: context.tr('live'),
                        hasLiveDot: true,
                        isSelected: currentFilter.status == MatchStatus.live,
                        onTap: () {
                          ref.read(matchFilterProvider.notifier).state =
                              currentFilter.copyWith(status: MatchStatus.live);
                        },
                        isDark: isDark,
                      ),
                      const SizedBox(width: 8),
                      _buildStatusFilterChip(
                        label: context.tr('upcoming'),
                        isSelected: currentFilter.status == MatchStatus.scheduled,
                        onTap: () {
                          ref.read(matchFilterProvider.notifier).state =
                              currentFilter.copyWith(
                                  status: MatchStatus.scheduled);
                        },
                        isDark: isDark,
                      ),
                      const SizedBox(width: 8),
                      _buildStatusFilterChip(
                        label: context.tr('completed'),
                        isSelected: currentFilter.status == MatchStatus.completed,
                        onTap: () {
                          ref.read(matchFilterProvider.notifier).state =
                              currentFilter.copyWith(
                                  status: MatchStatus.completed);
                        },
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapMd,

                // Matches List / States
                matchesAsync.when(
                  data: (matches) {
                    if (matches.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24.0, vertical: 48.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.darkSurfaceVariant
                                      : const Color(0xFFF1F5F9),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.sports_cricket_rounded,
                                  size: 36,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextMuted,
                                ),
                              ),
                              AppSpacing.gapMd,
                              Text(
                                context.tr('no_matches_found'),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : AppColors.darkText,
                                ),
                              ),
                              AppSpacing.gapXs,
                              Text(
                                context.tr('There are currently no matches matching your active filters.'),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              AppSpacing.gapMd,
                              if (currentFilter.status != null ||
                                  _searchController.text.isNotEmpty ||
                                  scope != MatchFilterScope.nearby)
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    side: BorderSide(
                                      color: isDark
                                          ? Colors.white24
                                          : const Color(0xFFCBD5E1),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    ref.read(matchSearchQueryProvider.notifier).state =
                                        '';
                                    ref.read(matchFilterScopeProvider.notifier).state =
                                        MatchFilterScope.nearby;
                                    ref.read(matchFilterProvider.notifier).state =
                                        currentFilter.copyWith(
                                            clearStatus: true,
                                            scope: MatchFilterScope.nearby);
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.refresh_rounded, size: 16),
                                  label: Text(
                                    context.tr('reset_filters'),
                                    style: const TextStyle(fontSize: 12),
                                  ),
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
                      padding: EdgeInsets.all(48.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (err, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline_rounded,
                              size: 40, color: Color(0xFFDC2626)),
                          AppSpacing.gapSm,
                          Text(context.tr('Failed to load matches: {error}', {'error': '$err'}),
                              textAlign: TextAlign.center),
                          AppSpacing.gapSm,
                          ElevatedButton(
                            onPressed: () => ref.invalidate(matchesListProvider),
                            child: Text(context.tr('retry')),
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

  Widget _buildScopePill({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? Colors.white : AppColors.primary)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: isSelected
                  ? (isDark ? AppColors.darkBackground : Colors.white)
                  : (isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? (isDark ? AppColors.darkBackground : Colors.white)
                    : (isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
    bool hasLiveDot = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? (hasLiveDot
                  ? const Color(0xFFDC2626)
                  : (isDark ? Colors.white : AppColors.primary))
              : (isDark ? AppColors.darkSurfaceVariant : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : (isDark ? Colors.white.withAlpha(20) : const Color(0xFFE2E8F0)),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: (hasLiveDot ? const Color(0xFFDC2626) : AppColors.primary)
                        .withOpacity(0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasLiveDot) ...[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? Colors.white : const Color(0xFFDC2626),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : (isDark ? Colors.white : AppColors.darkText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
