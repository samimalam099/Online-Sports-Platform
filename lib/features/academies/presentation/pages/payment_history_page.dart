import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/admission_price_calculator.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../domain/entities/booking_enums.dart';
import '../providers/booking_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class PaymentHistoryPage extends ConsumerWidget {
  const PaymentHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final paymentsAsync = ref.watch(paymentHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Payment History')),
      ),
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.insetAllMd,
          child: paymentsAsync.when(
            data: (payments) {
              if (payments.isEmpty) {
                return AppEmptyView(
                  title: context.tr('No Payments Yet'),
                  subtitle: context.tr('You have not made any payment transactions.'),
                  icon: Icons.receipt_long_outlined,
                );
              }

              return ListView.separated(
                itemCount: payments.length,
                separatorBuilder: (_, __) => AppSpacing.gapSm,
                itemBuilder: (ctx, i) {
                  final p = payments[i];
                  final isSuccess = p.status == PaymentStatus.success;

                  return AppCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: AppSpacing.insetAllSm,
                              decoration: BoxDecoration(
                                color: (isSuccess
                                        ? AppColors.success
                                        : AppColors.warning)
                                    .withAlpha(25),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isSuccess
                                    ? Icons.check_circle_rounded
                                    : Icons.pending_rounded,
                                color: isSuccess
                                    ? AppColors.success
                                    : AppColors.warning,
                                size: 24,
                              ),
                            ),
                            AppSpacing.gapMd,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ctx.tr('Academy Admission Payment'),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  ctx.tr('Txn: {transactionId}', {'transactionId': '${p.transactionId}'}),
                                  style: theme.textTheme.bodySmall,
                                ),
                                Text(
                                  '${p.createdAt.day}/${p.createdAt.month}/${p.createdAt.year}',
                                  style: theme.textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              AdmissionPriceCalculator.formatPaiseToRupees(
                                  p.amountInPaise),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isSuccess
                                    ? AppColors.primary
                                    : AppColors.warning,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: (isSuccess
                                        ? AppColors.success
                                        : AppColors.warning)
                                    .withAlpha(20),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                p.status.name.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: isSuccess
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
            loading: () =>
                AppLoading(message: context.tr('Loading transaction logs...')),
            error: (err, _) => AppErrorView(message: err.toString()),
          ),
        ),
      ),
    );
  }
}
