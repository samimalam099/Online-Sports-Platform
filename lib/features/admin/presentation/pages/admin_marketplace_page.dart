import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../marketplace/presentation/providers/marketplace_providers.dart';

class AdminMarketplacePage extends ConsumerWidget {
  const AdminMarketplacePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marketplace Administration'),
      ),
      body: productsAsync.when(
        data: (products) {
          if (products.isEmpty) {
            return const Center(child: Text('No marketplace products.'));
          }

          return ListView.builder(
            padding: AppSpacing.insetAllMd,
            itemCount: products.length,
            itemBuilder: (context, index) {
              final p = products[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withAlpha(20),
                    child: const Icon(Icons.inventory_2_rounded,
                        color: AppColors.primary),
                  ),
                  title: Text(p.name, style: AppTypography.h3),
                  subtitle: Text(
                      'Brand: ${p.brand} | Seller ID: ${p.sellerId} | Price: ₹${p.priceInRupees}',
                      style: AppTypography.caption),
                  trailing: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content:
                                Text('Product status updated for ${p.name}.')),
                      );
                    },
                    child: const Text('Moderate'),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading products: $err')),
      ),
    );
  }
}
