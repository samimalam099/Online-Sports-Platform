import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/marketplace_order.dart';
import '../providers/marketplace_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class OrderDetailPage extends ConsumerWidget {
  final String orderId;

  const OrderDetailPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Order Details')),
      ),
      body: orderAsync.when(
        data: (order) {
          if (order == null) {
            return Center(child: Text(context.tr('Order record not found.')));
          }

          final isCancellable =
              order.orderStatus == MarketplaceOrderStatus.pending ||
                  order.orderStatus == MarketplaceOrderStatus.confirmed ||
                  order.orderStatus == MarketplaceOrderStatus.processing;

          return SingleChildScrollView(
            padding: AppSpacing.insetAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Card
                Container(
                  width: double.infinity,
                  padding: AppSpacing.insetAllMd,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withAlpha(50)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(order.orderNumber,
                              style: AppTypography.h2
                                  .copyWith(color: AppColors.primary)),
                          Text(
                            context.tr('Placed on {substring}', {'substring': '${order.createdAt.toString().substring(0, 10)}'}),
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: order.orderStatus ==
                                  MarketplaceOrderStatus.cancelled
                              ? AppColors.error.withAlpha(20)
                              : Colors.green.withAlpha(20),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          order.orderStatus.name.toUpperCase(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: order.orderStatus ==
                                    MarketplaceOrderStatus.cancelled
                                ? AppColors.error
                                : Colors.green.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapLg,

                // Status Timeline
                Text(context.tr('Order Status Timeline'), style: AppTypography.h3),
                AppSpacing.gapSm,
                _buildTimeline(order.orderStatus),
                AppSpacing.gapLg,

                // Order Items (Historical Snapshot)
                Text(context.tr('Items Ordered ({length})', {'length': '${order.items.length}'}),
                    style: AppTypography.h3),
                AppSpacing.gapSm,
                ...order.items.map((item) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.sports_baseball_rounded,
                          color: AppColors.primary),
                      title: Text(item.productNameSnapshot,
                          style: AppTypography.h3),
                      subtitle: Text(
                        '${item.variantSnapshot != null ? "Variant: ${item.variantSnapshot} • " : ""}Qty: ${item.quantity}',
                        style: AppTypography.caption,
                      ),
                      trailing: Text(
                        '₹${item.subtotalInRupees.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                }),
                AppSpacing.gapLg,

                // Shipping & Payment Summary
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: AppSpacing.insetAllMd,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('Shipping Address'), style: AppTypography.h3),
                        AppSpacing.gapXs,
                        Text(order.shippingAddress.name,
                            style: AppTypography.bodyMedium),
                        Text(order.shippingAddress.formattedAddress,
                            style: AppTypography.caption),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(context.tr('Payment Status'),
                                style: AppTypography.caption),
                            Text(
                              order.paymentStatus.name.toUpperCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: order.paymentStatus ==
                                        MarketplacePaymentStatus.paid
                                    ? Colors.green
                                    : order.paymentStatus ==
                                            MarketplacePaymentStatus.failed
                                        ? AppColors.error
                                        : order.paymentStatus ==
                                                MarketplacePaymentStatus.refunded
                                            ? Colors.blue
                                            : Colors.orange.shade700,
                              ),
                            ),
                          ],
                        ),
                        if (order.refundStatus != null &&
                            order.refundStatus != 'NONE') ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(context.tr('Refund Status'),
                                  style: AppTypography.caption),
                              Text(
                                order.refundStatus == 'GATEWAY_REFUND_PENDING'
                                    ? context.tr('Gateway Refund Pending')
                                    : order.refundStatus ==
                                            'GATEWAY_REFUND_FAILED'
                                        ? context.tr('Gateway Refund Failed')
                                        : order.refundStatus == 'REFUNDED'
                                            ? context.tr(
                                                'Refunded (₹${(order.refundAmountInPaise / 100).toStringAsFixed(0)})')
                                            : order.refundStatus!,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: order.refundStatus == 'REFUNDED'
                                      ? Colors.green
                                      : order.refundStatus ==
                                              'GATEWAY_REFUND_FAILED'
                                          ? AppColors.error
                                          : Colors.orange.shade700,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(context.tr('Total Amount Paid'), style: AppTypography.h3),
                            Text(
                              '₹${order.totalInRupees.toStringAsFixed(0)}',
                              style: AppTypography.h3
                                  .copyWith(color: AppColors.primary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,

                // Order Cancellation Button
                if (isCancellable) ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                      ),
                      icon: const Icon(Icons.cancel_outlined),
                      label: Text(context.tr('Cancel Order')),
                      onPressed: () {
                        _showCancellationDialog(context, ref, order.id);
                      },
                    ),
                  ),
                  AppSpacing.gapLg,
                ],

                // Return or Replacement Button for delivered orders
                if (order.orderStatus == MarketplaceOrderStatus.delivered) ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                      ),
                      icon: const Icon(Icons.assignment_return_outlined),
                      label: Text(context.tr('Request Return or Replacement')),
                      onPressed: () {
                        _showReturnDialog(context, ref, order);
                      },
                    ),
                  ),
                  AppSpacing.gapLg,
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error loading order: {err}', {'err': '$err'}))),
      ),
    );
  }

  Widget _buildTimeline(MarketplaceOrderStatus status) {
    final isConfirmed = status == MarketplaceOrderStatus.confirmed ||
        status == MarketplaceOrderStatus.processing ||
        status == MarketplaceOrderStatus.shipped ||
        status == MarketplaceOrderStatus.delivered;

    final isProcessing = status == MarketplaceOrderStatus.processing ||
        status == MarketplaceOrderStatus.shipped ||
        status == MarketplaceOrderStatus.delivered;

    final isShipped = status == MarketplaceOrderStatus.shipped ||
        status == MarketplaceOrderStatus.delivered;

    final isDelivered = status == MarketplaceOrderStatus.delivered;

    return Row(
      children: [
        _buildTimelineNode('Confirmed', isConfirmed),
        _buildTimelineConnector(isProcessing),
        _buildTimelineNode('Processing', isProcessing),
        _buildTimelineConnector(isShipped),
        _buildTimelineNode('Shipped', isShipped),
        _buildTimelineConnector(isDelivered),
        _buildTimelineNode('Delivered', isDelivered),
      ],
    );
  }

  Widget _buildTimelineNode(String title, bool isDone) {
    return Column(
      children: [
        Icon(
          isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          color: isDone ? Colors.green : Colors.grey,
          size: 20,
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isDone ? FontWeight.bold : FontWeight.normal,
            color: isDone ? Colors.black : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineConnector(bool isDone) {
    return Expanded(
      child: Container(
        height: 2,
        color: isDone ? Colors.green : Colors.grey.shade300,
      ),
    );
  }

  void _showCancellationDialog(
      BuildContext context, WidgetRef ref, String orderId) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.tr('Cancel Marketplace Order')),
          content: TextField(
            controller: reasonController,
            decoration: InputDecoration(
              hintText: context.tr('Enter reason for cancellation...'),
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.tr('Back')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
              ),
              onPressed: () async {
                Navigator.pop(context);
                await ref.read(marketplaceOrderRepositoryProvider).cancelOrder(
                      orderId: orderId,
                      reason: reasonController.text.isNotEmpty
                          ? reasonController.text
                          : 'User requested cancellation',
                    );
                ref.invalidate(orderDetailProvider(orderId));
                ref.invalidate(marketplaceOrdersProvider(null));
              },
              child: Text(context.tr('Confirm Cancel')),
            ),
          ],
        );
      },
    );
  }

  void _showReturnDialog(
      BuildContext context, WidgetRef ref, MarketplaceOrder order) {
    String returnType = 'RETURN';
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(context.tr('Return / Replacement Request')),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RadioListTile<String>(
                      title: Text(context.tr('Return & Refund to Wallet')),
                      value: 'RETURN',
                      groupValue: returnType,
                      onChanged: (val) => setState(() => returnType = val!),
                    ),
                    RadioListTile<String>(
                      title: Text(context.tr('Replacement with Same Item')),
                      value: 'REPLACEMENT',
                      groupValue: returnType,
                      onChanged: (val) => setState(() => returnType = val!),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: reasonController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: context.tr('Reason for return'),
                        hintText: context.tr('e.g. Size mismatch, defective seam...'),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(context.tr('Cancel')),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    final firstItem = order.items.isNotEmpty ? order.items.first : null;
                    await ref.read(returnRepositoryProvider).requestReturn(
                          orderId: order.id,
                          orderItemId: firstItem?.id ?? 'item_1',
                          userId: order.userId,
                          reason: '$returnType: ${reasonController.text.trim()}',
                          refundAmountInPaise: order.totalInPaise,
                        );
                    ref.invalidate(orderDetailProvider(order.id));
                    ref.invalidate(marketplaceOrdersProvider(null));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(context.tr('Return request submitted for admin review.')),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                  child: Text(context.tr('Submit Request')),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
