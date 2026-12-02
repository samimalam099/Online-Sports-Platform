import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/marketplace_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class OrderConfirmationPage extends ConsumerWidget {
  final String orderId;

  const OrderConfirmationPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Order Confirmed')),
        automaticallyImplyLeading: false,
      ),
      body: orderAsync.when(
        data: (order) {
          if (order == null) {
            return Center(child: Text(context.tr('Order record not found.')));
          }

          return Padding(
            padding: AppSpacing.insetAllLg,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.green,
                  child:
                      Icon(Icons.check_rounded, size: 50, color: Colors.white),
                ),
                AppSpacing.gapLg,
                Text(context.tr('Order Placed Successfully!'), style: AppTypography.h1),
                AppSpacing.gapXs,
                Text(context.tr('Order Number: {orderNumber}', {'orderNumber': '${order.orderNumber}'}),
                    style: AppTypography.h3),
                AppSpacing.gapSm,
                Text(
                  context.tr('Payment Status: {toUpperCase}', {'toUpperCase': '${order.paymentStatus.name.toUpperCase()}'}),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                AppSpacing.gapLg,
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
                            Text(context.tr('Items Count:'), style: AppTypography.caption),
                            Text(context.tr('{length} items', {'length': '${order.items.length}'})),
                          ],
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(context.tr('Total Amount Paid:'),
                                style: AppTypography.caption),
                            Text(
                              '₹${order.totalInRupees.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(context.tr('Delivery Address:'),
                                style: AppTypography.caption),
                            Expanded(
                              child: Text(
                                order.shippingAddress.formattedAddress,
                                textAlign: TextAlign.right,
                                style: const TextStyle(fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.go(AppRoutes.marketplace),
                        child: Text(context.tr('Back to Home')),
                      ),
                    ),
                    AppSpacing.gapMd,
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          context.go(
                            AppRoutes.orderDetail.replaceAll(':id', order.id),
                          );
                        },
                        child: Text(context.tr('View Order Details')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error loading order: {err}', {'err': '$err'}))),
      ),
    );
  }
}
