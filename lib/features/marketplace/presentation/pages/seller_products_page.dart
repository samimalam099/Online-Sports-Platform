import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/marketplace_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class SellerProductsPage extends ConsumerWidget {
  final String sellerId;

  const SellerProductsPage({
    super.key,
    required this.sellerId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('My Products')),
      ),
      body: productsAsync.when(
        data: (products) {
          final sellerProds =
              products.where((p) => p.sellerId == sellerId).toList();
          if (sellerProds.isEmpty) {
            return Center(
                child: Text(context.tr('No products found for this seller account.')));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: sellerProds.length,
            itemBuilder: (context, index) {
              final product = sellerProds[index];
              return Card(
                child: ListTile(
                  title: Text(product.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      context.tr('Brand: {brand} | ₹{toStringAsFixed}', {'brand': '${product.brand}', 'toStringAsFixed': '${product.priceInRupees.toStringAsFixed(0)}'})),
                  trailing: Chip(
                    label: Text(
                      product.status.name.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                    backgroundColor:
                        product.isActive ? Colors.green : Colors.grey,
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) =>
            Center(child: Text(context.tr('Error loading products: {err}', {'err': '$err'}))),
      ),
    );
  }
}
