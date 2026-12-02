import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/user_wallet.dart';

import '../../../../core/localization/app_localizations.dart';
class WalletFinancialSummaryCard extends StatelessWidget {
  final UserWallet wallet;
  final bool isDark;

  const WalletFinancialSummaryCard({
    super.key,
    required this.wallet,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.insetAllMd,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('LIFETIME WALLET ACTIVITY'),
            style: AppTypography.caption.copyWith(
              fontWeight: FontWeight.bold,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMetricTile(
                'Total Added',
                '₹${wallet.totalAdded.toStringAsFixed(0)}',
                Icons.south_west_rounded,
                AppColors.primaryGreen,
              ),
              _buildMetricTile(
                'Total Spent',
                '₹${wallet.totalSpent.toStringAsFixed(0)}',
                Icons.shopping_bag_outlined,
                Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMetricTile(
                'Refunds Received',
                '₹${wallet.totalRefunded.toStringAsFixed(0)}',
                Icons.replay_rounded,
                Colors.blue,
              ),
              _buildMetricTile(
                'Total Withdrawn',
                '₹${wallet.totalWithdrawn.toStringAsFixed(0)}',
                Icons.account_balance_rounded,
                Colors.purple,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
