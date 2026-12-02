import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../providers/sports_feed_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class SportsFeedPage extends ConsumerStatefulWidget {
  const SportsFeedPage({super.key});

  @override
  ConsumerState<SportsFeedPage> createState() => _SportsFeedPageState();
}

class _SportsFeedPageState extends ConsumerState<SportsFeedPage> {
  String? _selectedSportId;

  @override
  Widget build(BuildContext context) {
    final feedAsync = ref.watch(sportsFeedProvider(_selectedSportId));
    final deepLinkService = ref.watch(deepLinkServiceProvider);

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
        title: Text(context.tr('Personalized Sports Feed')),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline_rounded),
            tooltip: context.tr('Followed Entities'),
            onPressed: () => context.push(AppRoutes.followedEntities),
          ),
          IconButton(
            icon: const Icon(Icons.newspaper_rounded),
            tooltip: context.tr('Sports News'),
            onPressed: () => context.push(AppRoutes.sportsNews),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Bar
          Container(
            padding: AppSpacing.insetAllMd,
            color: AppColors.primary.withAlpha(15),
            child: Row(
              children: [
                const Icon(Icons.near_me_rounded,
                    color: AppColors.primary, size: 20),
                AppSpacing.gapSm,
                Text(
                  context.tr('Local Discovery: Bengaluru, India'),
                  style: AppTypography.bodyMedium
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Sport Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.insetAllMd,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(context.tr('All Sports')),
                  selected: _selectedSportId == null,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedSportId = null);
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(context.tr('Cricket')),
                  selected: _selectedSportId == 'cricket',
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedSportId = 'cricket');
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(context.tr('Badminton')),
                  selected: _selectedSportId == 'badminton',
                  onSelected: (selected) {
                    if (selected)
                      setState(() => _selectedSportId = 'badminton');
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(context.tr('Tennis')),
                  selected: _selectedSportId == 'tennis',
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedSportId = 'tennis');
                  },
                ),
              ],
            ),
          ),

          // Feed List
          Expanded(
            child: feedAsync.when(
              data: (feedItems) {
                if (feedItems.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.dynamic_feed_rounded,
                            size: 64, color: Colors.grey),
                        AppSpacing.gapMd,
                        Text(context.tr('No Feed Updates'), style: AppTypography.h2),
                        AppSpacing.gapXs,
                        Text(
                          context.tr('Follow sports, matches, or coaches to personalize your feed.'),
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: AppSpacing.insetAllMd,
                  itemCount: feedItems.length,
                  itemBuilder: (context, index) {
                    final item = feedItems[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          if (item.deepLink != null) {
                            deepLinkService.navigate(context, item.deepLink!);
                          }
                        },
                        child: Padding(
                          padding: AppSpacing.insetAllMd,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withAlpha(20),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      item.type.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  if (item.location != null)
                                    Text(
                                      item.location!,
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade600),
                                    ),
                                ],
                              ),
                              AppSpacing.gapSm,
                              Text(item.title, style: AppTypography.h2),
                              AppSpacing.gapXs,
                              Text(item.description,
                                  style: AppTypography.bodyMedium),
                              AppSpacing.gapSm,
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    item.publishedAt
                                        .toString()
                                        .substring(0, 16),
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey.shade600),
                                  ),
                                  Row(
                                    children: [
                                      Text(context.tr('View Details'),
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.primary)),
                                      Icon(Icons.chevron_right_rounded,
                                          size: 16, color: AppColors.primary),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text(context.tr('Error loading feed: {err}', {'err': '$err'}))),
            ),
          ),
        ],
      ),
    );
  }
}
