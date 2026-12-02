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
import '../widgets/top_up_and_pay_sheet.dart';
import '../widgets/wallet_pin_dialog.dart';

import '../../../../core/localization/app_localizations.dart';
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
  final String _selectedMethod = 'wallet';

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
      final effectiveUserId = userId.isNotEmpty ? userId : (currentUser?.id ?? '');
      final dataSource = ref.read(paymentDataSourceProvider);

      if (_selectedMethod == 'wallet') {
        final pinOk = await WalletPinDialog.promptPinIfRequired(
          context,
          ref,
          amount: feeBreakdown.grossAmount,
          title: 'Authorize Wallet Payment',
        );
        if (!pinOk) return;

        final wallet = await ref.read(userWalletProvider.future);
        if (wallet.balance < feeBreakdown.grossAmount) {
          if (mounted) {
            await TopUpAndPaySheet.show(
              context,
              requiredAmount: feeBreakdown.grossAmount,
              currentBalance: wallet.balance,
              referenceId: widget.referenceId,
              referenceType: widget.purpose,
              description: 'Payment for ${widget.purpose} (${widget.referenceId})',
              onSuccess: (txnId) async {
                _lastTxnId = txnId;
                await _showPaymentSuccessDialog(feeBreakdown);
              },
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

      await _showPaymentSuccessDialog(feeBreakdown);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Payment processing failed: {e}', {'e': '$e'})),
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

  Future<void> _showPaymentSuccessDialog(FeeBreakdown feeBreakdown) async {
    ref.invalidate(paymentHistoryProvider);
    ref.invalidate(userInvoicesProvider);
    ref.invalidate(userWalletProvider);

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
              Text(
                ctx.tr('Payment Successful!'),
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
                        Text(ctx.tr('Transaction ID:'),
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(_lastTxnId,
                              textAlign: TextAlign.end,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(ctx.tr('Service Purpose:'),
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(widget.purpose.toUpperCase(),
                              textAlign: TextAlign.end,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(ctx.tr('Reference ID:'),
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(widget.referenceId,
                              textAlign: TextAlign.end,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(ctx.tr('Payment Method:'),
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _selectedMethod == 'wallet'
                                ? ctx.tr('Playxera Wallet')
                                : ctx.tr('Online (Razorpay / UPI)'),
                            textAlign: TextAlign.end,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                ctx.tr('Your payment has been verified and recorded. A GST tax invoice has been generated for your records.'),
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
                      child: Text(ctx.tr('View Receipt')),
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
                      child: Text(ctx.tr('Done')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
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
        title: Text(context.tr('Secure Checkout')),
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
                    Text(context.tr('Order & Payment Summary'),
                        style: AppTypography.heading3),
                    AppSpacing.gapSm,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('Service Purpose:'), style: AppTypography.body1),
                        Text(widget.purpose.toUpperCase(),
                            style: AppTypography.subtitle2),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('Reference ID:'), style: AppTypography.body1),
                        Text(widget.referenceId,
                            style: AppTypography.subtitle2),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('Base Amount:'), style: AppTypography.body1),
                        Text('₹${widget.baseAmount.toStringAsFixed(2)}',
                            style: AppTypography.body1),
                      ],
                    ),
                    if (coupon != null) ...[
                      AppSpacing.gapXs,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(context.tr('Coupon Discount ({code}):', {'code': '${coupon.code}'}),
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
                        Text(context.tr('Platform Convenience Fee (2%):'),
                            style: AppTypography.caption),
                        Text('₹${feeBreakdown.platformFee.toStringAsFixed(2)}',
                            style: AppTypography.caption),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('GST Tax (18%):'), style: AppTypography.caption),
                        Text('₹${feeBreakdown.tax.toStringAsFixed(2)}',
                            style: AppTypography.caption),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('Total Payable:'), style: AppTypography.heading2),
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
                    decoration: InputDecoration(
                      hintText: context.tr('Enter Coupon Code (e.g. SPORTS10)'),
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
                                  context.tr('Coupon "{code}" applied successfully!', {'code': '${validCoupon.code}'}))),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content:
                                  Text(context.tr('Invalid or ineligible coupon code.'))),
                        );
                      }
                    }
                  },
                  child: Text(context.tr('Apply')),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('Payment Method'), style: AppTypography.heading3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.bolt_rounded,
                                  size: 14, color: AppColors.primary),
                              SizedBox(width: 4),
                              Text(
                                context.tr('1-Tap Fast Pay'),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapSm,
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.primary, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(25),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_rounded,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('Playxera Wallet'),
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                walletAsync.when(
                                  data: (w) {
                                    final hasEnough =
                                        w.balance >= feeBreakdown.grossAmount;
                                    return Text(
                                      hasEnough
                                          ? context.tr('Available: ₹{toStringAsFixed} (Sufficient)', {'toStringAsFixed': '${w.balance.toStringAsFixed(2)}'})
                                          : context.tr('Available: ₹{toStringAsFixed} (Need ₹{toStringAsFixed2} more)', {'toStringAsFixed': '${w.balance.toStringAsFixed(2)}', 'toStringAsFixed2': '${(feeBreakdown.grossAmount - w.balance).toStringAsFixed(2)}'}),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: hasEnough
                                            ? AppColors.primaryGreen
                                            : AppColors.error,
                                      ),
                                    );
                                  },
                                  loading: () => Text(
                                    context.tr('Loading balance...'),
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  error: (_, __) => Text(
                                    context.tr('Wallet available'),
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (walletAsync.asData != null &&
                              walletAsync.asData!.value.balance <
                                  feeBreakdown.grossAmount)
                            ElevatedButton.icon(
                              onPressed: () => context.push(AppRoutes.wallet),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                visualDensity: VisualDensity.compact,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: const Icon(Icons.add_rounded, size: 14),
                              label: Text(context.tr('Add Money'),
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11)),
                            ),
                        ],
                      ),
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
                  context.tr('256-Bit SSL Encrypted & RBI Compliant Payments'),
                  style: AppTypography.caption.copyWith(color: Colors.grey),
                ),
              ],
            ),

            AppSpacing.gapLg,

            // Pay Button
            Builder(
              builder: (context) {
                final currentWallet = walletAsync.asData?.value;
                final hasEnough = currentWallet != null &&
                    currentWallet.balance >= feeBreakdown.grossAmount;
                final shortfall = (currentWallet != null && !hasEnough)
                    ? feeBreakdown.grossAmount - currentWallet.balance
                    : 0.0;

                return SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (currentWallet != null && !hasEnough)
                          ? AppColors.primary.withAlpha(220)
                          : AppColors.primary,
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
                        : Icon(hasEnough
                            ? Icons.account_balance_wallet_rounded
                            : Icons.add_circle_outline_rounded),
                    label: Text(
                      _isProcessing
                          ? context.tr('Processing Secure Payment...')
                          : hasEnough
                              ? context.tr('PAY ₹{toStringAsFixed} VIA WALLET', {'toStringAsFixed': '${feeBreakdown.grossAmount.toStringAsFixed(2)}'})
                              : context.tr('ADD ₹{toStringAsFixed} TO WALLET TO PAY', {'toStringAsFixed': '${shortfall.toStringAsFixed(2)}'}),
                      style: AppTypography.subtitle1.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: _isProcessing
                        ? null
                        : () {
                            if (!hasEnough && currentWallet != null) {
                              context.push(AppRoutes.wallet);
                            } else {
                              _processPayment(feeBreakdown);
                            }
                          },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
