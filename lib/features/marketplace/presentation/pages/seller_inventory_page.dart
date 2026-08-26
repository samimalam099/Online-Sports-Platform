import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/marketplace_providers.dart';

class SellerInventoryPage extends ConsumerWidget {
  final String sellerId;

  const SellerInventoryPage({
    super.key,
    required this.sellerId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventoryAsync = ref.watch(sellerInventoryProvider(sellerId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory & Stock'),
      ),
      body: inventoryAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('No inventory items found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                child: ListTile(
                  title: Text('Variant SKU: ${item.variantId}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      'Total Stock: ${item.quantity} | Available: ${item.availableQuantity} | Reserved: ${item.reservedQuantity}'),
                  trailing: Icon(
                    item.isOutOfStock
                        ? Icons.error
                        : item.isLowStock
                            ? Icons.warning
                            : Icons.check_circle,
                    color: item.isOutOfStock
                        ? Colors.red
                        : item.isLowStock
                            ? Colors.orange
                            : Colors.green,
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) =>
            Center(child: Text('Error loading inventory: $err')),
      ),
    );
  }
}
