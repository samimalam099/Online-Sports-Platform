import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/payment_providers.dart';

class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletAsync = ref.watch(userWalletProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sports Platform Wallet'),
      ),
      body: walletAsync.when(
        data: (wallet) {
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
                        Text('CURRENT WALLET BALANCE',
                            style: AppTypography.caption.copyWith(
                                color: Colors.white70,
                                fontWeight: FontWeight.bold)),
                        AppSpacing.gapXs,
                        Text('₹${wallet.balance.toStringAsFixed(2)}',
                            style: AppTypography.heading1
                                .copyWith(color: Colors.white)),
                        AppSpacing.gapSm,
                        Text(
                            'Server-authoritative balance backed by immutable ledger',
                            style: AppTypography.caption
                                .copyWith(color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,
                Text('Wallet Ledger Transactions',
                    style: AppTypography.heading3),
                AppSpacing.gapSm,
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.arrow_downward_rounded,
                        color: Colors.green),
                    title: const Text('Initial Welcome Credit'),
                    subtitle: const Text('Status: Success'),
                    trailing: Text('₹1500',
                        style: AppTypography.subtitle1.copyWith(
                            color: Colors.green, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading wallet: $err')),
      ),
    );
  }
}
