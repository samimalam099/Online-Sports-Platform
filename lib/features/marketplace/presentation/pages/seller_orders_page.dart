import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/marketplace_providers.dart';

class SellerOrdersPage extends ConsumerWidget {
  final String sellerId;

  const SellerOrdersPage({
    super.key,
    required this.sellerId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sellerOrdersAsync = ref.watch(sellerOrdersProvider(sellerId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seller Orders'),
      ),
      body: sellerOrdersAsync.when(
        data: (sellerOrders) {
          if (sellerOrders.isEmpty) {
            return const Center(
                child: Text('No orders received yet for this seller.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: sellerOrders.length,
            itemBuilder: (context, index) {
              final sOrder = sellerOrders[index];
              return Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Order: ${sOrder.id}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          Chip(
                            label: Text(sOrder.status.name.toUpperCase(),
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 10)),
                            backgroundColor: Colors.blue,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                          'Subtotal: ₹${sOrder.subtotalInRupees.toStringAsFixed(2)} | Fee (2%): ₹${sOrder.commissionInRupees.toStringAsFixed(2)}'),
                      Text(
                          'Net Earnings: ₹${sOrder.netAmountInRupees.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green)),
                      const SizedBox(height: 8),
                      Text('Items (${sOrder.items.length}):',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      ...sOrder.items.map((i) => Text(
                          '• ${i.productName} (x${i.quantity}) - ₹${i.totalPriceInRupees.toStringAsFixed(2)}')),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) =>
            Center(child: Text('Error loading seller orders: $err')),
      ),
    );
  }
}
