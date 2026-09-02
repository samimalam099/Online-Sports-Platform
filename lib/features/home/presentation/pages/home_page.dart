import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/widgets/location_header.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/smart_search_bar.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../recommendations/domain/entities/recommendation_score.dart';
import '../../../recommendations/presentation/providers/recommendation_providers.dart';
import '../../../recommendations/presentation/widgets/recommendation_card_widget.dart';
import '../../../sports/presentation/providers/sports_providers.dart';
import '../../../sports/presentation/widgets/add_edit_sports_sheet.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider);
    final query = ref.watch(sportSearchQueryProvider);
    final filteredSportsAsync = ref.watch(filteredSportsProvider);
    final personalizedFeedAsync = ref.watch(personalizedHomeFeedProvider);

    final preferredSports = ref.watch(userPreferredSportsProvider);
    final primarySport =
        preferredSports.isNotEmpty ? preferredSports.first : 'Cricket';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Home Header: Avatar, Greeting, Location Selector, Notifications
              LocationHeader(
                userName: user?.name ?? 'Samim',
                locationName: 'Jaipur, Rajasthan',
                unreadNotificationCount: 2,
              ),
              const SizedBox(height: 16),

              // 2. Smart Search Bar (Search + Voice + ✨ AI Assistant)
              SmartSearchBar(
                hintText: 'Search sports, academies, coaches, grounds...',
                onSubmitted: (val) {
                  ref.read(sportSearchQueryProvider.notifier).state = val;
                  context.push(AppRoutes.sports);
                },
              ),
              const SizedBox(height: 20),

              // Active Search Results Overlay Mode
              if (query.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Search Results for "$query"',
                        style: AppTypography.h3),
                    TextButton(
                      onPressed: () => ref
                          .read(sportSearchQueryProvider.notifier)
                          .state = '',
                      child: const Text('Clear'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                filteredSportsAsync.when(
                  data: (sports) {
                    if (sports.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: AppSpacing.insetAllLg,
                          child: Text('No sports found matching "$query"',
                              style: theme.textTheme.bodyMedium),
                        ),
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: sports.length,
                      separatorBuilder: (_, __) => AppSpacing.gapSm,
                      itemBuilder: (ctx, i) => ListTile(
                        title: Text(sports[i].name),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push('/sports/${sports[i].slug}'),
                      ),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Text('Error: $err'),
                ),
              ] else ...[
                // 3. YOUR GAME (Personalized Primary Sport Bar)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.sports_cricket_rounded,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 6),
                        Text('YOUR GAME',
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.1,
                              color: isDark
                                  ? AppColors.darkTextMuted
                                  : AppColors.lightTextMuted,
                            )),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () => AddEditSportsSheet.show(context),
                      icon: const Icon(Icons.edit_outlined, size: 14),
                      label: const Text('Edit Sports',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: preferredSports.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      if (index == preferredSports.length) {
                        return ActionChip(
                          avatar: const Icon(Icons.add_rounded, size: 16),
                          label: const Text('Add Sport'),
                          backgroundColor: isDark
                              ? AppColors.darkSurfaceVariant
                              : AppColors.lightSurfaceVariant,
                          onPressed: () => AddEditSportsSheet.show(context),
                        );
                      }
                      final sport = preferredSports[index];
                      final isSelected = index == 0;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.darkSurface
                                  : AppColors.lightSurface),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : (isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder),
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              _getSportEmoji(sport),
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              sport,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: isSelected
                                    ? Colors.white
                                    : (isDark
                                        ? Colors.white
                                        : AppColors.darkBackground),
                              ),
                            ),
                            if (isSelected) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.black26,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  '92%',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // 4. Personalized Hero Banner Card
                PremiumCard(
                  backgroundColor: AppColors.secondary,
                  shadows: AppShadows.primaryGlow,
                  padding: const EdgeInsets.all(20),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -10,
                        bottom: -10,
                        child: Icon(
                          Icons.sports_cricket_rounded,
                          size: 110,
                          color: Colors.white.withAlpha(15),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'RECOMMENDED FOR TODAY',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Ready for your next $primarySport game?',
                            style: AppTypography.h1.copyWith(
                              color: Colors.white,
                              fontSize: 20,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Jaipur Cricket Arena • Open Slots 06:00 PM - 08:00 PM',
                            style: TextStyle(
                              color: Colors.grey.shade300,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.md),
                                    ),
                                  ),
                                  onPressed: () =>
                                      context.push(AppRoutes.grounds),
                                  icon: const Icon(Icons.stadium_rounded,
                                      size: 16),
                                  label: const Text('Book Ground',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side:
                                        const BorderSide(color: Colors.white54),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.md),
                                    ),
                                  ),
                                  onPressed: () =>
                                      context.push(AppRoutes.academies),
                                  child: const Text('Explore Academy',
                                      style: TextStyle(fontSize: 13)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 5. Quick Actions Section (Categorized & Organized)
                PremiumCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(20),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.flash_on_rounded,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text('Quick Actions', style: AppTypography.h3),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Category 1: BOOK & TRAIN
                      Row(
                        children: [
                          Container(
                            width: 3,
                            height: 12,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'BOOK & TRAIN',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: isDark
                                  ? AppColors.darkTextMuted
                                  : AppColors.lightTextMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildQuickActionTile(
                              context,
                              title: 'Ground',
                              subtitle: 'Book Slot',
                              icon: Icons.stadium_rounded,
                              color: const Color(0xFF0E395B),
                              gradientColors: const [
                                Color(0xFF0E395B),
                                Color(0xFF1A5F7A),
                              ],
                              route: AppRoutes.grounds,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildQuickActionTile(
                              context,
                              title: 'Academy',
                              subtitle: 'Join Batch',
                              icon: Icons.school_rounded,
                              color: const Color(0xFF8E44AD),
                              gradientColors: const [
                                Color(0xFF8E44AD),
                                Color(0xFF9B59B6),
                              ],
                              route: AppRoutes.academies,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildQuickActionTile(
                              context,
                              title: 'Coach',
                              subtitle: '1-on-1 Sessions',
                              icon: Icons.person_rounded,
                              color: const Color(0xFFE67E22),
                              gradientColors: const [
                                Color(0xFFE67E22),
                                Color(0xFFF39C12),
                              ],
                              route: AppRoutes.coaches,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Category 2: COMPETE & SHOP
                      Row(
                        children: [
                          Container(
                            width: 3,
                            height: 12,
                            decoration: BoxDecoration(
                              color: AppColors.primaryGreen,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'COMPETE & SHOP',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: isDark
                                  ? AppColors.darkTextMuted
                                  : AppColors.lightTextMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildQuickActionTile(
                              context,
                              title: 'Matches',
                              subtitle: 'Local Games',
                              icon: Icons.sports_soccer_rounded,
                              color: const Color(0xFF2980B9),
                              gradientColors: const [
                                Color(0xFF2980B9),
                                Color(0xFF3498DB),
                              ],
                              route: AppRoutes.matches,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildQuickActionTile(
                              context,
                              title: 'Tournament',
                              subtitle: 'Leagues',
                              icon: Icons.emoji_events_rounded,
                              color: const Color(0xFF27AE60),
                              gradientColors: const [
                                Color(0xFF27AE60),
                                Color(0xFF2ECC71),
                              ],
                              route: AppRoutes.tournaments,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildQuickActionTile(
                              context,
                              title: 'Buy Product',
                              subtitle: 'Sports Gear',
                              icon: Icons.shopping_bag_rounded,
                              color: const Color(0xFF6C5CE7),
                              gradientColors: const [
                                Color(0xFF6C5CE7),
                                Color(0xFFA29BFE),
                              ],
                              route: AppRoutes.marketplace,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 6. Nearby Academies & Grounds Feed
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.near_me_rounded,
                                  color: AppColors.primary, size: 20),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text('Nearby Academies & Grounds',
                                    style: AppTypography.h2,
                                    overflow: TextOverflow.ellipsis),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Top academies & grounds mapped to your location',
                            style: AppTypography.caption,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.map_outlined,
                          size: 20, color: AppColors.primary),
                      onPressed: () {
                        context.push(AppRoutes.venueMap);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Ground & Venue Search Bar to identify any ground by name, sport, or location
                Container(
                  decoration: BoxDecoration(
                    color:
                        isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color:
                          isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(isDark ? 30 : 10),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    onSubmitted: (query) {
                      if (query.trim().isNotEmpty) {
                        context.push(AppRoutes.grounds);
                      }
                    },
                    decoration: InputDecoration(
                      hintText:
                          'Search & identify ground by name, sport, or city...',
                      hintStyle: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextMuted
                            : AppColors.lightTextMuted,
                      ),
                      prefixIcon: const Icon(Icons.search_rounded,
                          color: AppColors.primary, size: 20),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.tune_rounded, size: 18),
                        onPressed: () => context.push(AppRoutes.grounds),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                personalizedFeedAsync.when(
                  data: (recommendations) {
                    final nearbyPlaces = recommendations
                        .where((r) =>
                            r.itemType == RecommendationItemType.academy ||
                            r.itemType == RecommendationItemType.ground)
                        .toList();
                    final displayItems = nearbyPlaces.isNotEmpty
                        ? nearbyPlaces
                        : recommendations;
                    if (displayItems.isEmpty) {
                      return const Center(
                        child: Text('No nearby academies or grounds found.'),
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: displayItems.take(3).length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (ctx, i) {
                        final rec = displayItems[i];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Location Distance Rationale Chip
                            Container(
                              margin: const EdgeInsets.only(bottom: 6, left: 4),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withAlpha(20),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.location_on_rounded,
                                      size: 12, color: AppColors.primary),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Mapped for $primarySport • 2.4 km near you',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            RecommendationCardWidget(item: rec),
                          ],
                        );
                      },
                    );
                  },
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (err, _) => Text('Error: $err'),
                ),
                const SizedBox(height: 24),

                // 7. Nearby Sports Map Preview Card
                PremiumCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      Container(
                        height: 120,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceVariant
                              : Colors.blue.shade50,
                          image: const DecorationImage(
                            image: NetworkImage(
                              'https://images.unsplash.com/photo-1526778548025-fa2f459cd5c1?w=800',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Container(
                          color: Colors.black.withAlpha(80),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  '12 GROUNDS NEARBY',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Explore Nearby Sports Map',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text(
                                'Jaipur, Rajasthan (5 km radius)',
                                style:
                                    TextStyle(fontSize: 12, color: Colors.grey),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => context.push(AppRoutes.venueMap),
                              icon: const Icon(Icons.map_rounded, size: 16),
                              label: const Text('Explore Map'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionTile(
    BuildContext context, {
    required String title,
    String? subtitle,
    required IconData icon,
    required Color color,
    required String route,
    List<Color>? gradientColors,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveGradients = gradientColors ??
        [
          color,
          color.withAlpha(180),
        ];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withAlpha(15)
              : Colors.black.withAlpha(10),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(14),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(route),
          borderRadius: BorderRadius.circular(16),
          splashColor: color.withAlpha(25),
          highlightColor: color.withAlpha(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon Box with Vibrant Gradient & Soft Glow Shadow
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: effectiveGradients,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: color.withAlpha(90),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(icon, color: Colors.white, size: 24),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withAlpha(isDark ? 35 : 20),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: isDark ? color.withAlpha(240) : color,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getSportEmoji(String sport) {
    switch (sport.toLowerCase()) {
      case 'cricket':
        return '🏏';
      case 'football':
        return '⚽';
      case 'badminton':
        return '🏸';
      case 'tennis':
        return '🎾';
      case 'basketball':
        return '🏀';
      case 'pickleball':
      case 'table tennis':
        return '🏓';
      case 'volleyball':
        return '🏐';
      case 'swimming':
        return '🏊';
      case 'hockey':
        return '🏑';
      case 'golf':
        return '⛳';
      case 'squash':
        return '💥';
      case 'athletics':
        return '🏃';
      case 'boxing':
        return '🥊';
      case 'chess':
        return '♟️';
      case 'cycling':
        return '🚴';
      default:
        return '🏆';
    }
  }
}
