import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../localization/app_localizations.dart';
import '../utils/navigation_utils.dart';
import 'app_button.dart';
import 'app_card.dart';

class PlaceholderPage extends StatelessWidget {
  final String title;
  final String routeName;
  final String? paramId;

  const PlaceholderPage({
    super.key,
    required this.title,
    required this.routeName,
    this.paramId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(title)),
      ),
      body: Padding(
        padding: AppSpacing.insetAllMd,
        child: Center(
          child: AppCard(
            padding: AppSpacing.insetAllLg,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: AppSpacing.insetAllMd,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(30),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.sports_rounded,
                    size: 48,
                    color: AppColors.primary,
                  ),
                ),
                AppSpacing.gapMd,
                Text(
                  context.tr(title),
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                AppSpacing.gapXs,
                Chip(
                  label: Text(
                    '${context.tr('Route')}: $routeName${paramId != null ? ' (ID: $paramId)' : ''}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: AppColors.primary.withAlpha(20),
                  side: BorderSide.none,
                ),
                AppSpacing.gapMd,
                Text(
                  context.tr('Phase 1 Architecture Foundation Ready.\nBusiness feature implementation scheduled for future phases.'),
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                AppSpacing.gapLg,
                AppButton(
                  text: context.tr('Back'),
                  variant: AppButtonVariant.outlined,
                  onPressed: () => context.safePop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
