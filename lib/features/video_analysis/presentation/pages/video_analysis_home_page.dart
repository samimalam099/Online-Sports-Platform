import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../sports/presentation/providers/sports_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class VideoAnalysisHomePage extends ConsumerWidget {
  const VideoAnalysisHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sportsAsync = ref.watch(allSportsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('AI Video Analysis')),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: context.tr('My Analyses'),
            onPressed: () => context.push(AppRoutes.videoAnalysisHistory),
          ),
          IconButton(
            icon: const Icon(Icons.trending_up_rounded),
            tooltip: context.tr('Progress Trends'),
            onPressed: () => context.push(AppRoutes.videoAnalysisProgress),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Card
            Container(
              width: double.infinity,
              padding: AppSpacing.insetAllLg,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withAlpha(200),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Colors.white,
                        child: Icon(Icons.auto_awesome_rounded,
                            color: AppColors.primary),
                      ),
                      AppSpacing.gapSm,
                      Expanded(
                        child: Text(
                          context.tr('AI Performance Analysis'),
                          style: AppTypography.h2.copyWith(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gapSm,
                  Text(
                    context.tr('Upload your sports video and get AI-powered computer-vision insights, technical indicators, and personalized practice drills.'),
                    style: AppTypography.bodyMedium
                        .copyWith(color: Colors.white.withAlpha(220)),
                  ),
                  AppSpacing.gapLg,
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                          ),
                          icon: const Icon(Icons.upload_file_rounded),
                          label: Text(context.tr('Upload Video')),
                          onPressed: () =>
                              context.push(AppRoutes.videoAnalysisUpload),
                        ),
                      ),
                      AppSpacing.gapSm,
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white),
                        ),
                        icon: const Icon(Icons.history_rounded),
                        label: Text(context.tr('My Analyses')),
                        onPressed: () =>
                            context.push(AppRoutes.videoAnalysisHistory),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            AppSpacing.gapLg,
            Text(context.tr('Supported Sports'), style: AppTypography.h2),
            AppSpacing.gapXs,
            Text(
              context.tr('Select a sport to explore available computer-vision analysis types.'),
              style: AppTypography.caption,
            ),
            AppSpacing.gapMd,
            sportsAsync.when(
              data: (sports) {
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.4,
                  ),
                  itemCount: sports.length,
                  itemBuilder: (context, index) {
                    final s = sports[index];
                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          context.push(AppRoutes.videoAnalysisSelectSport,
                              extra: s.id);
                        },
                        child: Padding(
                          padding: AppSpacing.insetAllMd,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor:
                                    AppColors.primary.withAlpha(20),
                                child: const Icon(Icons.sports_rounded,
                                    color: AppColors.primary),
                              ),
                              AppSpacing.gapSm,
                              Text(
                                s.name,
                                style: AppTypography.h3,
                                textAlign: TextAlign.center,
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
              error: (err, _) => Text(context.tr('Error loading sports: {err}', {'err': '$err'})),
            ),
            AppSpacing.gapLg,
            // Disclaimer Banner
            Container(
              padding: AppSpacing.insetAllMd,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_rounded, color: Colors.blue.shade800),
                  AppSpacing.gapSm,
                  Expanded(
                    child: Text(
                      context.tr('Informational Training Aid: AI analysis provides technical performance observations. It is not medical advice or injury diagnosis.'),
                      style:
                          TextStyle(fontSize: 12, color: Colors.blue.shade900),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
