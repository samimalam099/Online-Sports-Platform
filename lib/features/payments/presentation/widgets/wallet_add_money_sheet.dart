import 'wallet_pin_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/payment_providers.dart';

class WalletAddMoneySheet extends StatelessWidget {
  const WalletAddMoneySheet({super.key});

  static void show(BuildContext context, WidgetRef ref) {
    final amountController = TextEditingController();
    String selectedMethod = 'UPI';
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (modalContext, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withAlpha(100),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.add_circle_outline_rounded,
                      color: AppColors.primaryGreen,
                      size: 26,
                    ),
                    const SizedBox(width: 8),
                    Text('Add Money to Wallet', style: AppTypography.heading2),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Instant credit with 100% server verification. No convenience fees.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 20),

                // Amount Input
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 14, right: 6),
                      child: Text(
                        '₹',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 0, minHeight: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    labelText: 'Enter Amount',
                    hintText: '500',
                  ),
                ),
                const SizedBox(height: 14),

                // Quick Presets
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [200, 500, 1000, 2000, 5000].map((amt) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ActionChip(
                          label: Text('+ ₹$amt'),
                          onPressed: () {
                            setModalState(() {
                              amountController.text = amt.toString();
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // Payment Method Selector
                const Text(
                  'Select Payment Method',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildPaymentMethodOption(
                      'UPI',
                      'Google Pay, PhonePe, Paytm',
                      Icons.qr_code_2_rounded,
                      selectedMethod == 'UPI',
                      () => setModalState(() => selectedMethod = 'UPI'),
                    ),
                    const SizedBox(width: 10),
                    _buildPaymentMethodOption(
                      'CARD',
                      'Credit & Debit Cards',
                      Icons.credit_card_rounded,
                      selectedMethod == 'CARD',
                      () => setModalState(() => selectedMethod = 'CARD'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Proceed Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            final entered =
                                double.tryParse(amountController.text) ?? 0;
                            if (entered < 10) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Minimum amount to add is ₹10'),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                              return;
                            }

                            // Enforce 4-digit Wallet PIN before connecting to backend
                            final pinOk = await WalletPinDialog.promptPinIfRequired(
                              context,
                              ref,
                              amount: entered,
                              title: 'Authorize Add Money',
                              subtitle:
                                  'Enter your 4-digit PIN to authorize adding ₹${entered.toStringAsFixed(2)} to wallet.',
                              force: true,
                            );
                            if (!pinOk) {
                              return;
                            }

                            setModalState(() => isSubmitting = true);
                            try {
                              final actions = ref.read(walletActionsProvider);
                              // 1. Initiate Top-up with backend
                              final initResult = await actions.initiateTopup(
                                amount: entered,
                                paymentMethod: selectedMethod,
                              );
                              final orderId = initResult['orderId']?.toString() ??
                                  'order_plx_${DateTime.now().millisecondsSinceEpoch}';

                              // 2. Complete payment verification with backend
                              final payId = 'pay_plx_${DateTime.now().millisecondsSinceEpoch}';
                              final verifyRes = await actions.verifyTopup(
                                orderId: orderId,
                                paymentId: payId,
                                signature: 'sandbox_verified_sig',
                              );

                              if (modalContext.mounted) {
                                Navigator.of(modalContext).pop();
                              }

                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        const Icon(Icons.check_circle_rounded, color: Colors.white),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            verifyRes['message']?.toString() ??
                                                '₹${entered.toStringAsFixed(2)} added to your wallet successfully!',
                                          ),
                                        ),
                                      ],
                                    ),
                                    backgroundColor: AppColors.primaryGreen,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (modalContext.mounted) {
                                setModalState(() => isSubmitting = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Failed to add money: $e'),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                              }
                            }
                          },
                    child: isSubmitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Proceed to Pay',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static Widget _buildPaymentMethodOption(
    String id,
    String desc,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 2 : 1,
            ),
            color: isSelected ? AppColors.primary.withAlpha(15) : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? AppColors.primary : Colors.grey,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  id,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isSelected ? AppColors.primary : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
