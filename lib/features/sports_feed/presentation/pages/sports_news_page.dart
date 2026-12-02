import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/sports_feed_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class SportsNewsPage extends ConsumerWidget {
  const SportsNewsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newsAsync = ref.watch(sportsNewsProvider(null));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Sports News & Updates')),
      ),
      body: newsAsync.when(
        data: (newsItems) {
          if (newsItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.newspaper_rounded,
                      size: 64, color: Colors.grey),
                  AppSpacing.gapMd,
                  Text(context.tr('No News Articles Found'), style: AppTypography.h2),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: AppSpacing.insetAllMd,
            itemCount: newsItems.length,
            itemBuilder: (context, index) {
              final news = newsItems[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: AppSpacing.insetAllMd,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(20),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              news.sportId.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          Text(
                            context.tr('Source: {source}', {'source': '${news.source}'}),
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      AppSpacing.gapSm,
                      Text(news.title, style: AppTypography.h2),
                      AppSpacing.gapXs,
                      Text(news.summary, style: AppTypography.bodyMedium),
                      AppSpacing.gapSm,
                      Text(
                        context.tr('Published on {substring}', {'substring': '${news.publishedAt.toString().substring(0, 16)}'}),
                        style: TextStyle(
                            fontSize: 10, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error loading news: {err}', {'err': '$err'}))),
      ),
    );
  }
}
