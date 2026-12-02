import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../providers/video_analysis_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class ShareModalWidget extends ConsumerStatefulWidget {
  final String sessionId;

  const ShareModalWidget({super.key, required this.sessionId});

  @override
  ConsumerState<ShareModalWidget> createState() => _ShareModalWidgetState();
}

class _ShareModalWidgetState extends ConsumerState<ShareModalWidget> {
  PrivacyLevel _selectedLevel = PrivacyLevel.private;
  String? _shareUrl;
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.insetAllLg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Analysis Privacy & Share Controls'),
                  style: AppTypography.h2),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          AppSpacing.gapMd,
          Text(
            context.tr('Videos and AI performance observations are private by default.'),
            style: AppTypography.caption,
          ),
          AppSpacing.gapMd,
          RadioListTile<PrivacyLevel>(
            title: Text(context.tr('Private (Only You)')),
            subtitle:
                Text(context.tr('No one else can view this video or analysis.')),
            value: PrivacyLevel.private,
            groupValue: _selectedLevel,
            onChanged: (val) => setState(() => _selectedLevel = val!),
          ),
          RadioListTile<PrivacyLevel>(
            title: Text(context.tr('Shared with Coach')),
            subtitle:
                Text(context.tr('Only coaches you invite can review your analysis.')),
            value: PrivacyLevel.sharedWithCoach,
            groupValue: _selectedLevel,
            onChanged: (val) => setState(() => _selectedLevel = val!),
          ),
          RadioListTile<PrivacyLevel>(
            title: Text(context.tr('Shareable Link')),
            subtitle: Text(
                context.tr('Anyone with the secure authenticated link can view.')),
            value: PrivacyLevel.shareableLink,
            groupValue: _selectedLevel,
            onChanged: (val) => setState(() => _selectedLevel = val!),
          ),
          AppSpacing.gapMd,
          if (_shareUrl != null) ...[
            Container(
              padding: AppSpacing.insetAllMd,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.link_rounded, color: AppColors.primary),
                  AppSpacing.gapSm,
                  Expanded(
                    child: Text(
                      _shareUrl!,
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content:
                                Text(context.tr('Shareable link copied to clipboard!'))),
                      );
                    },
                    child: Text(context.tr('Copy')),
                  ),
                ],
              ),
            ),
            AppSpacing.gapMd,
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSaving
                  ? null
                  : () async {
                      setState(() => _isSaving = true);
                      final result = await ref
                          .read(videoAnalysisRepositoryProvider)
                          .shareAnalysis(
                            sessionId: widget.sessionId,
                            privacyLevel: _selectedLevel,
                          );
                      setState(() {
                        _isSaving = false;
                        _shareUrl = result.shareUrl;
                      });
                    },
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.tr('Update Settings')),
            ),
          ),
        ],
      ),
    );
  }
}
