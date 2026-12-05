import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../providers/payment_providers.dart';
import '../utils/razorpay_wallet_topup.dart';

class WalletAddMoneySheet extends ConsumerStatefulWidget {
  const WalletAddMoneySheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const WalletAddMoneySheet(),
    );
  }

  @override
  ConsumerState<WalletAddMoneySheet> createState() =>
      _WalletAddMoneySheetState();
}

class _WalletAddMoneySheetState extends ConsumerState<WalletAddMoneySheet> {
  final _amountController = TextEditingController(text: '200');
  bool _isProcessing = false;
  String? _errorMessage;
  String? _idempotencyKey;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _topUp() async {
    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount < 10 || amount > 100000) {
      setState(() {
        _errorMessage = 'Enter an amount between ₹10 and ₹1,00,000.';
      });
      return;
    }
    _idempotencyKey ??= RazorpayWalletTopUp.newIdempotencyKey();

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      await RazorpayWalletTopUp.pay(
        amount: amount,
        actions: ref.read(walletActionsProvider),
        idempotencyKey: _idempotencyKey!,
      );
      if (!mounted) return;
      _idempotencyKey = null;
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Wallet top-up successful.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _errorMessage = 'Top-up could not be completed: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final amount = double.tryParse(_amountController.text) ?? 0;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SafeArea(
        top: false,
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
            const SizedBox(height: 18),
            const Text(
              'Add money to your wallet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pay securely with UPI, card, or netbanking in Razorpay Checkout.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _amountController,
              enabled: !_isProcessing,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              onChanged: (_) {
                _idempotencyKey = null;
                setState(() {});
              },
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixText: '₹ ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [200, 500, 1000, 2000].map((value) {
                return ActionChip(
                  label: Text('₹$value'),
                  onPressed: _isProcessing
                      ? null
                      : () {
                          _idempotencyKey = null;
                          _amountController.text = value.toString();
                          setState(() => _errorMessage = null);
                        },
                );
              }).toList(),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: const TextStyle(color: AppColors.error),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _topUp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                ),
                child: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text('Continue to pay ₹${amount.toStringAsFixed(2)}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
