import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/preferred_days.dart';
import '../../domain/entities/preferred_playing_time.dart';
import '../../domain/entities/price_preference.dart';

import '../../../../core/localization/app_localizations.dart';
class PlayingPreferencesWidget extends StatelessWidget {
  final List<PreferredPlayingTime> times;
  final List<PreferredDay> days;
  final PricePreference pricePreference;

  const PlayingPreferencesWidget({
    super.key,
    required this.times,
    required this.days,
    required this.pricePreference,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune_rounded, color: AppColors.primary),
              AppSpacing.gapSm,
              Text(
                context.tr('Playing Preferences'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          AppSpacing.gapMd,
          Text(context.tr('Preferred Timing'),
              style: theme.textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          AppSpacing.gapXs,
          Wrap(
            spacing: 8,
            children: times.map((t) {
              return Chip(
                avatar: const Icon(Icons.access_time_rounded,
                    size: 16, color: AppColors.secondary),
                label: Text(context.tr(t.displayName)),
                backgroundColor: AppColors.secondary.withAlpha(20),
                side: BorderSide.none,
              );
            }).toList(),
          ),
          AppSpacing.gapSm,
          Text(context.tr('Preferred Days'),
              style: theme.textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          AppSpacing.gapXs,
          Wrap(
            spacing: 8,
            children: days.map((d) {
              return Chip(
                avatar: const Icon(Icons.calendar_month_rounded,
                    size: 16, color: AppColors.accent),
                label: Text(context.tr(d.displayName)),
                backgroundColor: AppColors.accent.withAlpha(20),
                side: BorderSide.none,
              );
            }).toList(),
          ),
          AppSpacing.gapSm,
          Text(context.tr('Budgeting Mode'),
              style: theme.textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          AppSpacing.gapXs,
          Chip(
            avatar: const Icon(Icons.account_balance_wallet_rounded,
                size: 16, color: AppColors.primary),
            label: Text(context.tr(pricePreference.displayName)),
            backgroundColor: AppColors.primary.withAlpha(20),
            side: BorderSide.none,
          ),
        ],
      ),
    );
  }
}
