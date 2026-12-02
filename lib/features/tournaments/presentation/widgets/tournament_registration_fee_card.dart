import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../../domain/entities/tournament.dart';

import '../../../../core/localization/app_localizations.dart';
class TournamentRegistrationFeeCard extends ConsumerWidget {
  final Tournament tournament;

  const TournamentRegistrationFeeCard({
    super.key,
    required this.tournament,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.primary.withAlpha(50)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('Tournament Team Entry Fee'),
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  tournament.entryFee > 0 ? '₹${tournament.entryFee}' : context.tr('FREE'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('Organizer Platform & Processing'),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  context.tr('Included'),
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF16A34A),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('Total Payable Amount'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  tournament.entryFee > 0
                      ? '₹${tournament.entryFee}'
                      : context.tr('₹0 (Free)'),
                  style: AppTypography.h3.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            if (tournament.entryFee > 0) ...[
              const SizedBox(height: 12),
              Builder(
                builder: (context) {
                  final walletAsync = ref.watch(userWalletProvider);
                  final currentWallet = walletAsync.asData?.value;
                  final balance = currentWallet?.balance ?? 0.0;
                  final hasEnough = balance >= tournament.entryFee;
                  final shortfall = tournament.entryFee - balance;

                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: hasEnough
                          ? Colors.green.shade50
                          : Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: hasEnough
                            ? Colors.green.shade200
                            : Colors.amber.shade300,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          hasEnough
                              ? Icons.account_balance_wallet_rounded
                              : Icons.warning_amber_rounded,
                          color: hasEnough
                              ? Colors.green.shade700
                              : Colors.amber.shade900,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr('Playxera Wallet Balance: ₹{toStringAsFixed}', {'toStringAsFixed': '${balance.toStringAsFixed(2)}'}),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: hasEnough
                                      ? Colors.green.shade900
                                      : Colors.amber.shade900,
                                ),
                              ),
                              Text(
                                hasEnough
                                    ? context.tr('Sufficient balance. Fast 1-tap checkout enabled.')
                                    : context.tr('Shortfall of ₹{toStringAsFixed}. Tap button to Top-Up & Pay.', {'toStringAsFixed': '${shortfall.toStringAsFixed(2)}'}),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: hasEnough
                                      ? Colors.green.shade700
                                      : Colors.amber.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
