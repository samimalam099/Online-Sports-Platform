import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../sports/presentation/providers/sports_providers.dart';
import '../../domain/entities/sport_video_analysis_configuration.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../providers/video_analysis_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class SelectSportAnalysisPage extends ConsumerStatefulWidget {
  final String? initialSportId;

  const SelectSportAnalysisPage({super.key, this.initialSportId});

  @override
  ConsumerState<SelectSportAnalysisPage> createState() =>
      _SelectSportAnalysisPageState();
}

class _SelectSportAnalysisPageState
    extends ConsumerState<SelectSportAnalysisPage> {
  @override
  void initState() {
    super.initState();
    if (widget.initialSportId != null) {
      Future.microtask(() {
        ref.read(selectedVideoSportIdProvider.notifier).state =
            widget.initialSportId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sportsAsync = ref.watch(allSportsProvider);
    final selectedSportId = ref.watch(selectedVideoSportIdProvider) ?? 'tennis';
    final selectedAnalysisType =
        ref.watch(selectedAnalysisTypeIdProvider) ?? 'serve';
    final videoState = ref.watch(selectedVideoStateProvider);
    final uploadState = ref.watch(videoUploadNotifierProvider);

    final analysisTypesAsync =
        ref.watch(availableAnalysisTypesProvider(selectedSportId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Sport & Analysis Type')),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Step 2: Select Sport'), style: AppTypography.h2),
            AppSpacing.gapSm,
            sportsAsync.when(
              data: (sports) {
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: sports.map((s) {
                    final isSelected = s.id == selectedSportId;
                    return ChoiceChip(
                      label: Text(context.tr(s.name)),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          ref
                              .read(selectedVideoSportIdProvider.notifier)
                              .state = s.id;
                        }
                      },
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (_, __) => Text(context.tr('Failed to load sports.')),
            ),
            AppSpacing.gapLg,
            Text(context.tr('Step 3: Select Analysis Type'), style: AppTypography.h2),
            AppSpacing.gapXs,
            Text(
              context.tr('Computer vision metrics are customized for each analysis type.'),
              style: AppTypography.caption,
            ),
            AppSpacing.gapMd,
            analysisTypesAsync.when(
              data: (analysisTypes) {
                if (analysisTypes.isEmpty) {
                  return Text(
                    context.tr('General movement analysis will be applied for this sport.'),
                  );
                }
                final configList = analysisTypes;
                final types = configList.isNotEmpty
                    ? configList.first.analysisTypes
                    : <AnalysisTypeInfo>[];
                return Column(
                  children: types.map((type) {
                    final isSelected = type.id == selectedAnalysisType;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isSelected
                              ? AppColors.primary
                              : Colors.grey.shade200,
                          child: Icon(
                            Icons.tune_rounded,
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                        ),
                        title: Text(context.tr(type.name), style: AppTypography.h3),
                        subtitle: Text(context.tr(type.description),
                            style: AppTypography.caption),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle_rounded,
                                color: AppColors.primary)
                            : null,
                        onTap: () {
                          ref
                              .read(selectedAnalysisTypeIdProvider.notifier)
                              .state = type.id;
                        },
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (_, __) => Text(context.tr('Error loading analysis types.')),
            ),
            AppSpacing.gapLg,

            // Upload Progress Bar if uploading
            if (uploadState.value?.status == UploadStatus.uploading) ...[
              LinearProgressIndicator(
                  value: uploadState.value?.progress ?? 0.0),
              AppSpacing.gapSm,
              Text(
                context.tr('Uploading Video... {toStringAsFixed}%', {'toStringAsFixed': '${((uploadState.value?.progress ?? 0.0) * 100).toStringAsFixed(0)}'}),
                style: AppTypography.caption,
              ),
              AppSpacing.gapMd,
            ],

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (uploadState.value?.status == UploadStatus.uploading)
                    ? null
                    : () async {
                        final videoAsset = await ref
                            .read(videoUploadNotifierProvider.notifier)
                            .startUpload(
                              userId: 'current_user',
                              filePath: videoState?.filePath ??
                                  'storage/samples/sports_sample.mp4',
                              fileName:
                                  videoState?.fileName ?? 'tennis_serve.mp4',
                              mimeType: videoState?.mimeType ?? 'video/mp4',
                              sizeBytes: videoState?.sizeBytes ?? 15000000,
                            );

                        if (videoAsset != null) {
                          final job = await ref
                              .read(analysisProcessingNotifierProvider.notifier)
                              .startSessionAndAnalysis(
                                userId: 'current_user',
                                sportId: selectedSportId,
                                analysisType: selectedAnalysisType,
                                videoId: videoAsset.id,
                              );

                          if (!context.mounted) return;
                          context.push(
                            AppRoutes.videoAnalysisProcessing
                                .replaceAll(':id', job.sessionId),
                          );
                        }
                      },
                child: Text(context.tr('Start AI Analysis')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
