import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../../presentation/providers/partner_providers.dart';
import '../../../../auth/presentation/providers/auth_notifier.dart';

import '../../../../../core/localization/app_localizations.dart';
class CoachEarningsPage extends ConsumerWidget {
  const CoachEarningsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coachId = ref.watch(currentUserProvider)?.id ?? '';
    final earningsAsync = ref.watch(coachEarningsProvider(coachId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Earnings & Financial Settlements')),
      ),
      body: earningsAsync.when(
        data: (earnings) {
          return SingleChildScrollView(
            padding: AppSpacing.insetAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: AppSpacing.insetAllLg,
                  decoration: BoxDecoration(
                    color: Colors.green.withAlpha(15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green.withAlpha(50)),
                  ),
                  child: Column(
                    children: [
                      Text(context.tr('Period: {period}', {'period': '${earnings.period}'}),
                          style: AppTypography.caption),
                      AppSpacing.gapSm,
                      Text(
                        '₹${earnings.netAmount.toStringAsFixed(2)}',
                        style: AppTypography.h1.copyWith(
                            color: Colors.green.shade800, fontSize: 36),
                      ),
                      Text(context.tr('Net Payout Amount'),
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green)),
                    ],
                  ),
                ),
                AppSpacing.gapLg,
                Text(context.tr('Financial Breakdown'), style: AppTypography.h2),
                AppSpacing.gapSm,
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(context.tr('Gross Booking Collections')),
                        trailing: Text(
                            '₹${earnings.grossAmount.toStringAsFixed(2)}',
                            style: AppTypography.h3),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        title: Text(context.tr('Platform Processing Fee (10%)')),
                        trailing: Text(
                            '- ₹${earnings.platformFee.toStringAsFixed(2)}',
                            style:
                                AppTypography.h3.copyWith(color: Colors.red)),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        title: Text(context.tr('Net Disbursable Payout')),
                        trailing: Text(
                            '₹${earnings.netAmount.toStringAsFixed(2)}',
                            style:
                                AppTypography.h2.copyWith(color: Colors.green)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error loading earnings: {err}', {'err': '$err'}))),
      ),
    );
  }
}
