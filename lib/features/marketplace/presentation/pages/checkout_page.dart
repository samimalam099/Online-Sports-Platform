import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/marketplace_providers.dart';

class CheckoutPage extends ConsumerWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checkoutState = ref.watch(checkoutNotifierProvider);
    final cartAsync = ref.watch(cartNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout & Payment'),
      ),
      body: cartAsync.when(
        data: (cartItems) {
          if (cartItems.isEmpty) {
            return const Center(child: Text('No items in cart for checkout.'));
          }

          var subtotalPaise = 0;
          for (final i in cartItems) {
            subtotalPaise += i.subtotalInPaise;
          }
          final deliveryFeePaise = subtotalPaise > 150000 ? 0 : 9900;
          final taxPaise = (subtotalPaise * 0.18).round();
          final totalPaise = subtotalPaise + deliveryFeePaise + taxPaise;

          return SingleChildScrollView(
            padding: AppSpacing.insetAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Error Alert Banner
                if (checkoutState.error != null) ...[
                  Container(
                    padding: AppSpacing.insetAllMd,
                    decoration: BoxDecoration(
                      color: AppColors.error.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.error),
                    ),
                    child: Text(
                      checkoutState.error!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                  AppSpacing.gapMd,
                ],

                // 1. Shipping Address Section
                Text('1. Delivery Address', style: AppTypography.h2),
                AppSpacing.gapSm,
                if (checkoutState.selectedAddress != null)
                  Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: AppSpacing.insetAllMd,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(checkoutState.selectedAddress!.name,
                                  style: AppTypography.h3),
                              const Text('Default',
                                  style: TextStyle(
                                      fontSize: 10, color: AppColors.primary)),
                            ],
                          ),
                          AppSpacing.gapXs,
                          Text(
                            checkoutState.selectedAddress!.formattedAddress,
                            style: AppTypography.bodyMedium,
                          ),
                          Text(
                            'Phone: ${checkoutState.selectedAddress!.phone}',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                  ),
                AppSpacing.gapLg,

                // 2. Order Items Summary
                Text('2. Order Items (${cartItems.length})',
                    style: AppTypography.h2),
                AppSpacing.gapSm,
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: cartItems.map((item) {
                      return ListTile(
                        leading: const Icon(Icons.sports_baseball_rounded,
                            color: AppColors.primary),
                        title: Text(item.productSnapshot.name,
                            style: AppTypography.h3),
                        subtitle: Text('Qty: ${item.quantity}',
                            style: AppTypography.caption),
                        trailing: Text(
                          '₹${item.subtotalInRupees.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                AppSpacing.gapLg,

                // 3. Payment Method Section
                Text('3. Select Payment Method', style: AppTypography.h2),
                AppSpacing.gapSm,
                RadioListTile<String>(
                  title: const Text('UPI / Google Pay / PhonePe'),
                  subtitle:
                      const Text('Instant secure UPI payment verification'),
                  value: 'UPI',
                  groupValue: checkoutState.paymentMethod,
                  onChanged: (val) {
                    ref
                        .read(checkoutNotifierProvider.notifier)
                        .selectPaymentMethod(val!);
                  },
                ),
                RadioListTile<String>(
                  title: const Text('Credit / Debit Card'),
                  subtitle: const Text('Visa, MasterCard, RuPay'),
                  value: 'CARD',
                  groupValue: checkoutState.paymentMethod,
                  onChanged: (val) {
                    ref
                        .read(checkoutNotifierProvider.notifier)
                        .selectPaymentMethod(val!);
                  },
                ),
                RadioListTile<String>(
                  title: const Text('Cash on Delivery (COD)'),
                  subtitle: const Text('Pay cash upon delivery'),
                  value: 'COD',
                  groupValue: checkoutState.paymentMethod,
                  onChanged: (val) {
                    ref
                        .read(checkoutNotifierProvider.notifier)
                        .selectPaymentMethod(val!);
                  },
                ),
                AppSpacing.gapLg,

                // 4. Cost Summary Card
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: AppSpacing.insetAllMd,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Items Subtotal',
                                style: AppTypography.caption),
                            Text(
                                '₹${(subtotalPaise / 100.0).toStringAsFixed(0)}'),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Delivery Fee', style: AppTypography.caption),
                            Text(deliveryFeePaise == 0
                                ? 'FREE'
                                : '₹${(deliveryFeePaise / 100.0).toStringAsFixed(0)}'),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('GST Tax (18%)', style: AppTypography.caption),
                            Text('₹${(taxPaise / 100.0).toStringAsFixed(0)}'),
                          ],
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total Payable', style: AppTypography.h2),
                            Text(
                              '₹${(totalPaise / 100.0).toStringAsFixed(0)}',
                              style: AppTypography.h2
                                  .copyWith(color: AppColors.primary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,

                // Place Order & Pay Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: checkoutState.isProcessing
                        ? null
                        : () async {
                            final order = await ref
                                .read(checkoutNotifierProvider.notifier)
                                .placeOrderAndPay();

                            if (order != null && context.mounted) {
                              context.go(
                                AppRoutes.orderConfirmation
                                    .replaceAll(':id', order.id),
                              );
                            }
                          },
                    child: checkoutState.isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Pay ₹${(totalPaise / 100.0).toStringAsFixed(0)} & Place Order'),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
