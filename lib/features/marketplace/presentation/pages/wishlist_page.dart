import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/marketplace_providers.dart';
import '../widgets/product_card.dart';

import '../../../../core/localization/app_localizations.dart';
class WishlistPage extends ConsumerWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistAsync = ref.watch(wishlistNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('My Wishlist')),
      ),
      body: wishlistAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite_border_rounded,
                      size: 64, color: Colors.grey),
                  AppSpacing.gapMd,
                  Text(context.tr('Your Wishlist is Empty'), style: AppTypography.h2),
                  AppSpacing.gapXs,
                  Text(
                    context.tr('Tap the heart icon on any product to save it for later.'),
                    style: AppTypography.caption,
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: AppSpacing.insetAllMd,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.65,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ProductCard(
                product: item.productSnapshot,
                onTap: () {
                  context.push(
                    AppRoutes.productDetail.replaceAll(':id', item.productId),
                  );
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
      ),
    );
  }
}
