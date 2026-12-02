import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';

import '../../../../core/localization/app_localizations.dart';
class LocationPermissionBanner extends StatelessWidget {
  final VoidCallback onAllow;
  final VoidCallback? onDismiss;

  const LocationPermissionBanner({
    super.key,
    required this.onAllow,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: AppSpacing.insetAllMd,
      margin: AppSpacing.insetAllMd,
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withAlpha(80)),
      ),
      child: Row(
        children: [
          Container(
            padding: AppSpacing.insetAllSm,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_on_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          AppSpacing.gapMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.tr('Enable Nearby Discovery'),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                AppSpacing.gapXs,
                Text(
                  context.tr('Location access helps us find academies, courts & coaches near you.'),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          AppSpacing.gapSm,
          AppButton(
            text: context.tr('Allow'),
            onPressed: onAllow,
          ),
        ],
      ),
    );
  }
}
