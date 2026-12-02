import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/sports_interest_profile.dart';

import '../../../../core/localization/app_localizations.dart';
class SportsIdentityCardWidget extends StatelessWidget {
  final SportsInterestProfile profile;

  const SportsIdentityCardWidget({
    super.key,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Preferences & Goals'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildBadge(
                  context,
                  icon: Icons.flag_rounded,
                  title: context.tr('Primary Goal'),
                  subtitle: profile.goals.isNotEmpty
                      ? profile.goals.first.displayName
                      : context.tr('Skill Improvement'),
                ),
              ),
              Expanded(
                child: _buildBadge(
                  context,
                  icon: Icons.schedule_rounded,
                  title: context.tr('Preferred Schedule'),
                  subtitle: profile.preferredPlayingTimes.isNotEmpty
                      ? profile.preferredPlayingTimes.first.name.toUpperCase()
                      : context.tr('Flexible'),
                ),
              ),
            ],
          ),
          AppSpacing.gapSm,
          Row(
            children: [
              Expanded(
                child: _buildBadge(
                  context,
                  icon: Icons.near_me_rounded,
                  title: context.tr('Travel Radius'),
                  subtitle: profile.locationPreference.displayLabel,
                ),
              ),
              Expanded(
                child: _buildBadge(
                  context,
                  icon: Icons.payments_rounded,
                  title: context.tr('Budget Preference'),
                  subtitle: profile.pricePreference.name.toUpperCase(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Container(
        padding: AppSpacing.insetAllSm,
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest
              .withAlpha(50),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            AppSpacing.gapXs,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.darkTextMuted,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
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
