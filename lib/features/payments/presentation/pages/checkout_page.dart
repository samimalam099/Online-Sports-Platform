import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../domain/entities/fee_breakdown.dart';
import '../../domain/entities/payment_intent.dart';
import '../providers/payment_providers.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  final String purpose;
  final String referenceId;
  final double baseAmount;

  const CheckoutPage({
    super.key,
    required this.purpose,
    required this.referenceId,
    required this.baseAmount,
  });

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final TextEditingController _couponController = TextEditingController();
  bool _isProcessing = false;
  String _selectedMethod = 'gateway'; // 'gateway' or 'wallet'

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  String _lastTxnId = '';

  Future<void> _processPayment(FeeBreakdown feeBreakdown) async {
    setState(() => _isProcessing = true);
    try {
      final currentUser = ref.read(currentUserProvider);
      final userId = (currentUser?.id != null && currentUser!.id.isNotEmpty)
          ? currentUser.id
          : ref.read(activeUserIdProvider);
      final effectiveUserId = userId.isNotEmpty ? userId : 'usr_101';
      final dataSource = ref.read(paymentDataSourceProvider);

      if (_selectedMethod == 'wallet') {
        final wallet = await ref.read(userWalletProvider.future);
        if (wallet.balance < feeBreakdown.grossAmount) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Insufficient wallet balance (₹${wallet.balance.toStringAsFixed(2)}). Total payable is ₹${feeBreakdown.grossAmount.toStringAsFixed(2)}. Please choose Online Payment or add funds.',
                ),
                backgroundColor: AppColors.error,
                action: SnackBarAction(
                  label: 'Add Money',
                  textColor: Colors.white,
                  onPressed: () => context.push(AppRoutes.wallet),
                ),
              ),
            );
          }
          return;
        }

        // Pay directly from backend wallet ledger
        final res = await ref.read(walletActionsProvider).payFromWallet(
          amount: feeBreakdown.grossAmount,
          referenceId: widget.referenceId,
          referenceType: widget.purpose,
          description: 'Payment for ${widget.purpose} (${widget.referenceId})',
        );
        _lastTxnId = res['transactionId']?.toString() ??
            'WLT_${DateTime.now().millisecondsSinceEpoch}';
      } else {
        PaymentPurpose purposeEnum = PaymentPurpose.groundBooking;
        for (final p in PaymentPurpose.values) {
          if (p.name.toLowerCase() == widget.purpose.toLowerCase()) {
            purposeEnum = p;
            break;
          }
        }

        // 1. Create Payment Intent
        final intent = await dataSource.createPaymentIntent(
          userId: effectiveUserId,
          purpose: purposeEnum,
          referenceType: widget.purpose,
          referenceId: widget.referenceId,
          amountRupees: feeBreakdown.grossAmount,
          provider: 'razorpay',
        );

        // 2. Verify and Complete Payment
        final txnId = 'PAY_${DateTime.now().millisecondsSinceEpoch}';
        final txn = await dataSource.verifyAndCompletePayment(
          paymentIntentId: intent.id,
          providerTransactionId: txnId,
        );
        _lastTxnId = txn.providerTransactionId;
      }

      // 4. Invalidate providers to refresh UI everywhere
      ref.invalidate(paymentHistoryProvider);
      ref.invalidate(userInvoicesProvider);
      ref.invalidate(userWalletProvider);

      // 5. Display Payment Success Confirmation
      if (!mounted) return;
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.green.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded,
                    color: Colors.green, size: 48),
              ),
              const SizedBox(height: 16),
              const Text(
                'Payment Successful!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '₹${feeBreakdown.grossAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Transaction ID:',
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                        Text(_lastTxnId,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Service Purpose:',
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                        Text(widget.purpose.toUpperCase(),
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Reference ID:',
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                        Text(widget.referenceId,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Payment Method:',
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                        Text(
                          _selectedMethod == 'wallet'
                              ? 'Playxera Wallet'
                              : 'Online (Razorpay / UPI)',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Your payment has been verified and recorded. A GST tax invoice has been generated for your records.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        context.push(AppRoutes.invoiceDetail);
                      },
                      child: const Text('View Receipt'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context, true);
                        } else {
                          context.go(AppRoutes.payments);
                        }
                      },
                      child: const Text('Done'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment processing failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final coupon = ref.watch(appliedCouponProvider);
    final walletAsync = ref.watch(userWalletProvider);
    final discount =
        coupon != null ? coupon.calculateDiscount(widget.baseAmount) : 0.0;
    final netBase = widget.baseAmount - discount;
    final feeBreakdown =
        FeeBreakdown.calculate(baseAmount: netBase > 0 ? netBase : 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Secure Checkout'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Summary Card
            Card(
              child: Padding(
                padding: AppSpacing.insetAllLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order & Payment Summary',
                        style: AppTypography.heading3),
                    AppSpacing.gapSm,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Service Purpose:', style: AppTypography.body1),
                        Text(widget.purpose.toUpperCase(),
                            style: AppTypography.subtitle2),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Reference ID:', style: AppTypography.body1),
                        Text(widget.referenceId,
                            style: AppTypography.subtitle2),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Base Amount:', style: AppTypography.body1),
                        Text('₹${widget.baseAmount.toStringAsFixed(2)}',
                            style: AppTypography.body1),
                      ],
                    ),
                    if (coupon != null) ...[
                      AppSpacing.gapXs,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Coupon Discount (${coupon.code}):',
                              style: AppTypography.body1
                                  .copyWith(color: Colors.green)),
                          Text('-₹${discount.toStringAsFixed(2)}',
                              style: AppTypography.body1
                                  .copyWith(color: Colors.green)),
                        ],
                      ),
                    ],
                    AppSpacing.gapXs,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Platform Convenience Fee (2%):',
                            style: AppTypography.caption),
                        Text('₹${feeBreakdown.platformFee.toStringAsFixed(2)}',
                            style: AppTypography.caption),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('GST Tax (18%):', style: AppTypography.caption),
                        Text('₹${feeBreakdown.tax.toStringAsFixed(2)}',
                            style: AppTypography.caption),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Payable:', style: AppTypography.heading2),
                        Text(
                          '₹${feeBreakdown.grossAmount.toStringAsFixed(2)}',
                          style: AppTypography.heading2
                              .copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            AppSpacing.gapLg,

            // Coupon Entry Field
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _couponController,
                    decoration: const InputDecoration(
                      hintText: 'Enter Coupon Code (e.g. SPORTS10)',
                    ),
                  ),
                ),
                AppSpacing.gapSm,
                ElevatedButton(
                  onPressed: () async {
                    final code = _couponController.text.trim();
                    if (code.isNotEmpty) {
                      final dataSource = ref.read(paymentDataSourceProvider);
                      final validCoupon = await dataSource.validateCoupon(
                          code, widget.baseAmount);
                      if (!context.mounted) return;
                      if (validCoupon != null) {
                        ref.read(appliedCouponProvider.notifier).state =
                            validCoupon;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  'Coupon "${validCoupon.code}" applied successfully!')),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Invalid or ineligible coupon code.')),
                        );
                      }
                    }
                  },
                  child: const Text('Apply'),
                ),
              ],
            ),

            AppSpacing.gapLg,

            // Payment Method Selection Card
            Card(
              child: Padding(
                padding: AppSpacing.insetAllMd,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Select Payment Method',
                        style: AppTypography.heading3),
                    AppSpacing.gapSm,
                    RadioListTile<String>(
                      value: 'gateway',
                      groupValue: _selectedMethod,
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedMethod = val);
                      },
                      title: const Text(
                          'Online Payment (UPI, Cards, NetBanking)'),
                      subtitle: const Text(
                          'Instant, secured server-authoritative checkout via Razorpay'),
                      secondary: const Icon(Icons.payment_rounded,
                          color: AppColors.primary),
                      contentPadding: EdgeInsets.zero,
                    ),
                    const Divider(height: 16),
                    RadioListTile<String>(
                      value: 'wallet',
                      groupValue: _selectedMethod,
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedMethod = val);
                      },
                      title: const Text('Playxera Wallet'),
                      subtitle: walletAsync.when(
                        data: (w) => Text(
                            'Available Balance: ₹${w.balance.toStringAsFixed(2)}'),
                        loading: () => const Text('Loading balance...'),
                        error: (_, __) => const Text('Wallet available'),
                      ),
                      secondary: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: AppColors.secondary),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
            ),

            AppSpacing.gapSm,

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.verified_user_rounded,
                    size: 16, color: Colors.green),
                const SizedBox(width: 6),
                Text(
                  '256-Bit SSL Encrypted & RBI Compliant Payments',
                  style: AppTypography.caption.copyWith(color: Colors.grey),
                ),
              ],
            ),

            AppSpacing.gapLg,

            // Pay Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.lock_rounded),
                label: Text(
                  _isProcessing
                      ? 'Processing Secure Payment...'
                      : 'PAY ₹${feeBreakdown.grossAmount.toStringAsFixed(2)}',
                  style: AppTypography.subtitle1.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: _isProcessing
                    ? null
                    : () => _processPayment(feeBreakdown),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
