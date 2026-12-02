import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/marketplace_providers.dart';

import '../../../../core/localization/app_localizations.dart';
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
        title: Text(context.tr('Inventory & Stock')),
      ),
      body: inventoryAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Text(context.tr('No inventory items found.')));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                child: ListTile(
                  title: Text(context.tr('Variant SKU: {variantId}', {'variantId': '${item.variantId}'}),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      context.tr('Total Stock: {quantity} | Available: {availableQuantity} | Reserved: {reservedQuantity}', {'quantity': '${item.quantity}', 'availableQuantity': '${item.availableQuantity}', 'reservedQuantity': '${item.reservedQuantity}'})),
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
            Center(child: Text(context.tr('Error loading inventory: {err}', {'err': '$err'}))),
      ),
    );
  }
}
