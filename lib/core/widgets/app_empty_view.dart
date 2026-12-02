import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../localization/app_localizations.dart';
import 'app_button.dart';

class AppEmptyView extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? actionText;
  final VoidCallback? onAction;

  const AppEmptyView({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.inbox_rounded,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: AppSpacing.insetAllLg,
      child: Center(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 64,
                color: AppColors.primary.withAlpha(180),
              ),
              AppSpacing.gapMd,
              Text(
                context.tr(title),
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              AppSpacing.gapXs,
              Text(
                context.tr(subtitle),
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              if (actionText != null && onAction != null) ...[
                AppSpacing.gapLg,
                AppButton(
                  text: context.tr(actionText!),
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
