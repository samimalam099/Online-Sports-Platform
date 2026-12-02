import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/seller_order.dart';
import '../providers/marketplace_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class SellerOrdersPage extends ConsumerStatefulWidget {
  final String sellerId;

  const SellerOrdersPage({
    super.key,
    required this.sellerId,
  });

  @override
  ConsumerState<SellerOrdersPage> createState() => _SellerOrdersPageState();
}

class _SellerOrdersPageState extends ConsumerState<SellerOrdersPage> {
  void _showDispatchDialog(BuildContext context, SellerOrder order) {
    final courierController = TextEditingController(text: 'Delhivery Surface');
    final trackingController = TextEditingController(
      text: 'DEL-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.local_shipping_outlined, color: AppColors.primary),
            SizedBox(width: 8),
            Text(ctx.tr('Dispatch & Ship Order'), style: TextStyle(fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: courierController,
              decoration: InputDecoration(
                labelText: ctx.tr('Courier Partner Name'),
                hintText: ctx.tr('e.g. BlueDart, Delhivery, DTDC'),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: trackingController,
              decoration: InputDecoration(
                labelText: ctx.tr('AWB / Tracking Number'),
                hintText: ctx.tr('e.g. TRK98321049'),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.tr('Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () async {
              Navigator.pop(ctx);
              await _updateStatus(
                order,
                MarketplaceOrderStatus.shipped,
                courier: courierController.text.trim(),
                tracking: trackingController.text.trim(),
              );
            },
            child: Text(ctx.tr('Dispatch Order'), style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _updateStatus(
    SellerOrder order,
    MarketplaceOrderStatus status, {
    String? courier,
    String? tracking,
  }) async {
    try {
      final ds = ref.read(marketplaceRemoteDataSourceProvider);
      await ds.updateSellerOrderStatus(
        sellerOrderId: order.orderId,
        status: status,
        courierName: courier,
        trackingNumber: tracking,
      );

      ref.invalidate(sellerOrdersProvider(widget.sellerId));
      ref.invalidate(sellerDashboardAnalyticsProvider(widget.sellerId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Order status updated to {toUpperCase}', {'toUpperCase': '${status.name.toUpperCase()}'})),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Failed to update status: {e}', {'e': '$e'})),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sellerOrdersAsync = ref.watch(sellerOrdersProvider(widget.sellerId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Seller Fulfillment & Orders')),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.tr('Refresh'),
            onPressed: () {
              ref.invalidate(sellerOrdersProvider(widget.sellerId));
              ref.invalidate(sellerDashboardAnalyticsProvider(widget.sellerId));
            },
          ),
        ],
      ),
      body: sellerOrdersAsync.when(
        data: (sellerOrders) {
          if (sellerOrders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(context.tr('No orders received yet for this seller.'),
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(context.tr('Incoming orders will appear here for packing & dispatch.'),
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: sellerOrders.length,
            itemBuilder: (context, index) {
              final sOrder = sellerOrders[index];

              Color statusBg;
              Color statusFg;
              switch (sOrder.status) {
                case MarketplaceOrderStatus.delivered:
                  statusBg = Colors.green.shade50;
                  statusFg = Colors.green.shade800;
                  break;
                case MarketplaceOrderStatus.shipped:
                  statusBg = Colors.purple.shade50;
                  statusFg = Colors.purple.shade800;
                  break;
                case MarketplaceOrderStatus.processing:
                case MarketplaceOrderStatus.confirmed:
                  statusBg = Colors.blue.shade50;
                  statusFg = Colors.blue.shade800;
                  break;
                case MarketplaceOrderStatus.cancelled:
                  statusBg = Colors.red.shade50;
                  statusFg = Colors.red.shade800;
                  break;
                default:
                  statusBg = Colors.orange.shade50;
                  statusFg = Colors.orange.shade800;
              }

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order Number & Status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('Order #{orderId}', {'orderId': '${sOrder.orderId.length > 12 ? sOrder.orderId.substring(0, 12) : sOrder.orderId}'}),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                Text(
                                  context.tr('Placed on {substring}', {'substring': '${sOrder.createdAt.toString().substring(0, 16)}'}),
                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: statusFg.withAlpha(80)),
                            ),
                            child: Text(
                              sOrder.status.name.toUpperCase(),
                              style: TextStyle(color: statusFg, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),

                      // Item list
                      Text(context.tr('Assigned Items ({length}):', {'length': '${sOrder.items.length}'}),
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      ...sOrder.items.map((i) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.0),
                            child: Row(
                              children: [
                                const Icon(Icons.circle, size: 6, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${i.productName} (x${i.quantity})',
                                    style: const TextStyle(fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '₹${i.totalPriceInRupees.toStringAsFixed(0)}',
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                ),
                              ],
                            ),
                          )),
                      const Divider(height: 20),

                      // Earnings summary
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr('Gross Sale: ₹{toStringAsFixed}  •  Fee (2%): ₹{toStringAsFixed2}', {'toStringAsFixed': '${sOrder.subtotalInRupees.toStringAsFixed(0)}', 'toStringAsFixed2': '${sOrder.commissionInRupees.toStringAsFixed(0)}'}),
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                              ),
                              Text(
                                context.tr('Seller Net Payout: ₹{toStringAsFixed}', {'toStringAsFixed': '${sOrder.netAmountInRupees.toStringAsFixed(0)}'}),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.green),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Fulfillment Action Buttons
                      if (sOrder.status != MarketplaceOrderStatus.delivered &&
                          sOrder.status != MarketplaceOrderStatus.cancelled)
                        Row(
                          children: [
                            if (sOrder.status == MarketplaceOrderStatus.pending ||
                                sOrder.status == MarketplaceOrderStatus.confirmed)
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue.shade700,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                  ),
                                  icon: const Icon(Icons.inventory_2_outlined, size: 16),
                                  label: Text(context.tr('Mark Packed'), style: TextStyle(fontSize: 12)),
                                  onPressed: () => _updateStatus(sOrder, MarketplaceOrderStatus.processing),
                                ),
                              ),
                            if (sOrder.status == MarketplaceOrderStatus.processing ||
                                sOrder.status == MarketplaceOrderStatus.confirmed) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                  ),
                                  icon: const Icon(Icons.local_shipping_outlined, size: 16),
                                  label: Text(context.tr('Dispatch / Ship'), style: TextStyle(fontSize: 12)),
                                  onPressed: () => _showDispatchDialog(context, sOrder),
                                ),
                              ),
                            ],
                            if (sOrder.status == MarketplaceOrderStatus.shipped)
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green.shade700,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                  ),
                                  icon: const Icon(Icons.check_circle_outline, size: 16),
                                  label: Text(context.tr('Confirm Delivery'), style: TextStyle(fontSize: 12)),
                                  onPressed: () => _updateStatus(sOrder, MarketplaceOrderStatus.delivered),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text(context.tr('Error loading seller orders: {err}', {'err': '$err'}))),
      ),
    );
  }
}
