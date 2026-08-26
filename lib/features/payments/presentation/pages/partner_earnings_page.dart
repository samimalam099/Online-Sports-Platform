import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/payment_providers.dart';

class PartnerEarningsPage extends ConsumerWidget {
  const PartnerEarningsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earningsAsync = ref.watch(partnerEarningsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Partner Financial Earnings'),
      ),
      body: earningsAsync.when(
        data: (earnings) {
          if (earnings.isEmpty) {
            return const Center(
                child: Text('No partner earnings records found.'));
          }

          final totalNet = earnings.fold(0.0, (sum, e) => sum + e.netAmount);

          return SingleChildScrollView(
            padding: AppSpacing.insetAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  color: AppColors.primary,
                  child: Padding(
                    padding: AppSpacing.insetAllLg,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('TOTAL AVAILABLE EARNINGS',
                            style: AppTypography.caption.copyWith(
                                color: Colors.white70,
                                fontWeight: FontWeight.bold)),
                        AppSpacing.gapXs,
                        Text('₹${totalNet.toStringAsFixed(2)}',
                            style: AppTypography.heading1
                                .copyWith(color: Colors.white)),
                        AppSpacing.gapSm,
                        Text('Net earnings after platform fee deduction',
                            style: AppTypography.caption
                                .copyWith(color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,
                Text('Settlement Breakdown', style: AppTypography.heading3),
                AppSpacing.gapSm,
                ...earnings.map((e) {
                  return Card(
                    child: ListTile(
                      title: Text(
                          '${e.referenceType.toUpperCase()} (${e.referenceId})'),
                      subtitle: Text(
                          'Gross: ₹${e.grossAmount} • Fee: -₹${e.platformFee} • Status: ${e.status.name}'),
                      trailing: Text(
                        '₹${e.netAmount.toStringAsFixed(2)}',
                        style: AppTypography.subtitle1.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            Center(child: Text('Error loading partner earnings: $err')),
      ),
    );
  }
}
