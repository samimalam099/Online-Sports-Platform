import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../providers/academy_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class AcademyFilterSheet extends ConsumerWidget {
  const AcademyFilterSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final verifiedOnly = ref.watch(academyVerifiedOnlyFilterProvider);

    return Container(
      padding: AppSpacing.insetAllLg,
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('Filter Academies'),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          AppSpacing.gapMd,

          // Verified Switch
          SwitchListTile(
            title: Text(context.tr('Verified Academies Only')),
            subtitle: Text(context.tr('Show only verified sports academies')),
            value: verifiedOnly,
            activeColor: AppColors.primary,
            onChanged: (val) {
              ref.read(academyVerifiedOnlyFilterProvider.notifier).state = val;
            },
          ),
          AppSpacing.gapMd,

          // Minimum Rating Filter
          Text(context.tr('Minimum Rating'),
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          AppSpacing.gapSm,
          Row(
            children: [
              _buildRatingChip(ref, null, 'Any'),
              AppSpacing.gapSm,
              _buildRatingChip(ref, 4.0, '⭐ 4.0+'),
              AppSpacing.gapSm,
              _buildRatingChip(ref, 4.5, '⭐ 4.5+'),
            ],
          ),
          AppSpacing.gapLg,

          // Price Range Filter
          Text(context.tr('Monthly Fee Range'),
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          AppSpacing.gapSm,
          Wrap(
            spacing: 8,
            children: [
              _buildPriceChip(ref, null, 'Any Price'),
              _buildPriceChip(ref, 'under1000', 'Under ₹1,000'),
              _buildPriceChip(ref, '1000_2500', '₹1,000 - ₹2,500'),
              _buildPriceChip(ref, '2500_5000', '₹2,500 - ₹5,000'),
              _buildPriceChip(ref, 'above5000', 'Above ₹5,000'),
            ],
          ),
          AppSpacing.gapLg,

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: context.tr('Reset Filters'),
                  variant: AppButtonVariant.outlined,
                  onPressed: () {
                    ref.read(academyVerifiedOnlyFilterProvider.notifier).state =
                        false;
                    ref.read(academyMinRatingFilterProvider.notifier).state =
                        null;
                    ref.read(academyPriceRangeFilterProvider.notifier).state =
                        null;
                    ref.read(academySportFilterProvider.notifier).state = 'all';
                    Navigator.of(context).pop();
                  },
                ),
              ),
              AppSpacing.gapMd,
              Expanded(
                child: AppButton(
                  text: context.tr('Apply Filters'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRatingChip(WidgetRef ref, double? rating, String label) {
    final current = ref.watch(academyMinRatingFilterProvider);
    final isSelected = current == rating;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.primary,
      onSelected: (_) {
        ref.read(academyMinRatingFilterProvider.notifier).state = rating;
      },
    );
  }

  Widget _buildPriceChip(WidgetRef ref, String? key, String label) {
    final current = ref.watch(academyPriceRangeFilterProvider);
    final isSelected = current == key;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.primary,
      onSelected: (_) {
        ref.read(academyPriceRangeFilterProvider.notifier).state = key;
      },
    );
  }
}
