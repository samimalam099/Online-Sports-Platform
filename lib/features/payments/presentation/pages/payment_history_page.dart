import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/payment_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class PaymentHistoryPage extends ConsumerWidget {
  const PaymentHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(paymentHistoryProvider);
    final walletAsync = ref.watch(userWalletProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Payment & Transaction History')),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet_rounded),
            tooltip: context.tr('My Wallet'),
            onPressed: () => context.push('/wallet'),
          ),
          IconButton(
            icon: const Icon(Icons.card_membership_rounded),
            tooltip: context.tr('Subscriptions'),
            onPressed: () => context.push('/subscriptions'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(paymentHistoryProvider);
          ref.invalidate(userWalletProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppSpacing.insetAllLg,
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Wallet Header Card
            walletAsync.when(
              data: (wallet) => Card(
                elevation: 2,
                color: AppColors.primary,
                child: Padding(
                  padding: AppSpacing.insetAllLg,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('SPORTS PLATFORM WALLET'),
                              style: AppTypography.caption.copyWith(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.bold)),
                          AppSpacing.gapXs,
                          Text('₹${wallet.balance.toStringAsFixed(2)}',
                              style: AppTypography.heading1
                                  .copyWith(color: Colors.white)),
                        ],
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary),
                        onPressed: () => context.push('/wallet'),
                        child: Text(context.tr('Manage Wallet')),
                      ),
                    ],
                  ),
                ),
              ),
              loading: () => const LinearProgressIndicator(),
              error: (err, _) => Text(context.tr('Error loading wallet: {err}', {'err': '$err'})),
            ),

            AppSpacing.gapLg,

            Text(context.tr('Recent Transactions'), style: AppTypography.heading3),
            AppSpacing.gapSm,

            historyAsync.when(
              data: (txns) {
                if (txns.isEmpty) {
                  return Center(
                      child: Text(context.tr('No payment transactions found.')));
                }

                return Column(
                  children: txns.map((t) {
                    final amountRupees = t.amountPaise / 100.0;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppColors.primary,
                          child: Icon(Icons.receipt_long_rounded,
                              color: Colors.white, size: 20),
                        ),
                        title: Text(
                            '${t.referenceType.toUpperCase()} (${t.referenceId})'),
                        subtitle: Text(
                            'Status: ${t.status.name} • ${t.createdAt.toString().split(' ')[0]}'),
                        trailing: Text(
                          '₹${amountRupees.toStringAsFixed(0)}',
                          style: AppTypography.subtitle1.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary),
                        ),
                        onTap: () =>
                            context.push('/invoice-detail?invoiceId=inv_101'),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text(context.tr('Error loading transactions: {err}', {'err': '$err'})),
            ),
          ],
        ),
      ),
    ),
  );
  }
}
