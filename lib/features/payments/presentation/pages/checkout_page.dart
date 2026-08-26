import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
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

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coupon = ref.watch(appliedCouponProvider);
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

            AppSpacing.gapXl,

            // Pay Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.lock_rounded),
                label: Text(
                  _isProcessing
                      ? 'Processing Secure Payment...'
                      : 'PAY ₹${feeBreakdown.grossAmount.toStringAsFixed(2)}',
                  style: AppTypography.subtitle1.copyWith(color: Colors.white),
                ),
                onPressed: _isProcessing
                    ? null
                    : () async {
                        setState(() => _isProcessing = true);
                        try {
                          final dataSource =
                              ref.read(paymentDataSourceProvider);
                          final userId = ref.read(activeUserIdProvider);
                          final intent = await dataSource.createPaymentIntent(
                            userId: userId,
                            purpose: PaymentPurpose.groundBooking,
                            referenceType: widget.purpose,
                            referenceId: widget.referenceId,
                            amountRupees: feeBreakdown.grossAmount,
                          );

                          final txn = await dataSource.verifyAndCompletePayment(
                            paymentIntentId: intent.id,
                            providerTransactionId:
                                'pay_mock_${DateTime.now().millisecondsSinceEpoch}',
                          );

                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      'Payment Verified! Transaction ID: ${txn.id}')),
                            );
                            context.push('/payments');
                          }
                        } finally {
                          if (mounted) setState(() => _isProcessing = false);
                        }
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
