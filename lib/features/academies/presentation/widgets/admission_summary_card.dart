import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/admission_price_calculator.dart';
import '../../../../core/widgets/app_card.dart';

import '../../../../core/localization/app_localizations.dart';
class AdmissionSummaryCard extends StatelessWidget {
  final int basePaise;
  final int platformFeePaise;
  final int taxPaise;
  final int totalPaise;

  const AdmissionSummaryCard({
    super.key,
    required this.basePaise,
    required this.platformFeePaise,
    required this.taxPaise,
    required this.totalPaise,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Fee Summary Breakdown'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          AppSpacing.gapMd,
          _buildRow('Academy Base Fee',
              AdmissionPriceCalculator.formatPaiseToRupees(basePaise), theme),
          AppSpacing.gapSm,
          _buildRow(
              'Platform Fee (2%)',
              AdmissionPriceCalculator.formatPaiseToRupees(platformFeePaise),
              theme),
          AppSpacing.gapSm,
          _buildRow('Taxes & GST (18%)',
              AdmissionPriceCalculator.formatPaiseToRupees(taxPaise), theme),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('Total Amount Payable'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                AdmissionPriceCalculator.formatPaiseToRupees(totalPaise),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String title, String amount, ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: theme.textTheme.bodyMedium),
        Text(amount,
            style: theme.textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
