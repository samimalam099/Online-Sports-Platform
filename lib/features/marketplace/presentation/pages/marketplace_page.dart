import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/product.dart';

import '../providers/marketplace_providers.dart';
import '../widgets/product_card.dart';

class MarketplacePage extends ConsumerWidget {
  const MarketplacePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(marketplaceCategoriesProvider);
    final featuredAsync = ref.watch(featuredProductsProvider);
    final popularAsync = ref.watch(popularProductsProvider);
    final offersAsync = ref.watch(discountOffersProvider);
    final cartAsync = ref.watch(cartNotifierProvider);

    final cartCount = cartAsync.when(
      data: (items) => items.fold<int>(0, (sum, item) => sum + item.quantity),
      loading: () => 0,
      error: (_, __) => 0,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
        title: const Text('Buy Product'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_outline_rounded),
            tooltip: 'Wishlist',
            onPressed: () => context.push(AppRoutes.wishlist),
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                tooltip: 'Cart',
                onPressed: () => context.push(AppRoutes.cart),
              ),
              if (cartCount > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: AppColors.error,
                    child: Text(
                      '$cartCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.local_shipping_outlined),
            tooltip: 'My Orders',
            onPressed: () => context.push(AppRoutes.orders),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Input Box
            TextField(
              decoration: InputDecoration(
                hintText: 'Search sports gear, bats, shoes, rackets...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.tune_rounded),
                  onPressed: () => context.push(AppRoutes.marketplaceProducts),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: (query) {
                ref.read(productSearchQueryProvider.notifier).state = query;
                context.push(AppRoutes.marketplaceProducts);
              },
            ),
            AppSpacing.gapLg,

            // Categories Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Categories', style: AppTypography.h2),
                TextButton(
                  onPressed: () => context.push(AppRoutes.marketplaceProducts),
                  child: const Text('See All'),
                ),
              ],
            ),
            AppSpacing.gapSm,
            categoriesAsync.when(
              data: (categories) {
                return SizedBox(
                  height: 90,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final c = categories[index];
                      return Container(
                        width: 80,
                        margin: const EdgeInsets.only(right: 12),
                        child: InkWell(
                          onTap: () {
                            ref.read(productFilterProvider.notifier).state = ref
                                .read(productFilterProvider)
                                .copyWith(categoryId: c.id);
                            context.push(AppRoutes.marketplaceProducts);
                          },
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor:
                                    AppColors.primary.withAlpha(20),
                                child: const Icon(
                                  Icons.sports_rounded,
                                  color: AppColors.primary,
                                ),
                              ),
                              AppSpacing.gapXs,
                              Text(
                                c.name,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const SizedBox(
                height: 90,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => Text('Error: $err'),
            ),
            AppSpacing.gapLg,

            // Featured Products Horizontal Scroll
            Text('Featured Sports Gear', style: AppTypography.h2),
            AppSpacing.gapSm,
            featuredAsync.when(
              data: (products) =>
                  _buildHorizontalProductList(context, products),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text('Error: $err'),
            ),
            AppSpacing.gapLg,

            // Special Offers Section
            Text('Hot Discount Offers', style: AppTypography.h2),
            AppSpacing.gapSm,
            offersAsync.when(
              data: (products) =>
                  _buildHorizontalProductList(context, products),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text('Error: $err'),
            ),
            AppSpacing.gapLg,

            // Popular Products Section
            Text('Popular Products', style: AppTypography.h2),
            AppSpacing.gapSm,
            popularAsync.when(
              data: (products) =>
                  _buildHorizontalProductList(context, products),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text('Error: $err'),
            ),
            AppSpacing.gapLg,
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalProductList(
      BuildContext context, List<Product> products) {
    if (products.isEmpty) {
      return const Text('No products available.');
    }
    return SizedBox(
      height: 240,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: products.length,
        itemBuilder: (context, index) {
          final p = products[index];
          return Container(
            width: 170,
            margin: const EdgeInsets.only(right: 12),
            child: ProductCard(
              product: p,
              onTap: () {
                context.push(
                  AppRoutes.productDetail.replaceAll(':id', p.id),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
