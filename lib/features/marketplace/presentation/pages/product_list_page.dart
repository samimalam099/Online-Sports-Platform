import '../../../../core/widgets/app_empty_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/product_filter.dart';
import '../providers/marketplace_providers.dart';
import '../widgets/product_card.dart';
import '../widgets/product_filter_sheet.dart';

import '../../../../core/localization/app_localizations.dart';
class ProductListPage extends ConsumerWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productListProvider);
    final filter = ref.watch(productFilterProvider);
    final sortOption = ref.watch(productSortOptionProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('All Products')),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: context.tr('Filter'),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => const ProductFilterSheet(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => context.push(AppRoutes.cart),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter & Sort Status Bar
          Padding(
            padding: AppSpacing.insetAllMd,
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (filter.sportId != null)
                          Chip(
                            label:
                                Text(context.tr('Sport: {toUpperCase}', {'toUpperCase': '${filter.sportId!.toUpperCase()}'})),
                            onDeleted: () {
                              ref.read(productFilterProvider.notifier).state =
                                  filter.copyWith(sportId: null);
                            },
                          ),
                        if (filter.categoryId != null)
                          Chip(
                            label: Text(context.tr('Category Active')),
                            onDeleted: () {
                              ref.read(productFilterProvider.notifier).state =
                                  filter.copyWith(categoryId: null);
                            },
                          ),
                        if (filter.stockOnly)
                          Chip(
                            label: Text(context.tr('In-Stock')),
                            onDeleted: () {
                              ref.read(productFilterProvider.notifier).state =
                                  filter.copyWith(stockOnly: false);
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                DropdownButton<ProductSortOption>(
                  value: sortOption,
                  icon:
                      const Icon(Icons.sort_rounded, color: AppColors.primary),
                  underline: const SizedBox(),
                  items: [
                    DropdownMenuItem(
                      value: ProductSortOption.recommended,
                      child:
                          Text(context.tr('Recommended'), style: TextStyle(fontSize: 12)),
                    ),
                    DropdownMenuItem(
                      value: ProductSortOption.priceLowToHigh,
                      child: Text(context.tr('Price: Low to High'),
                          style: TextStyle(fontSize: 12)),
                    ),
                    DropdownMenuItem(
                      value: ProductSortOption.priceHighToLow,
                      child: Text(context.tr('Price: High to Low'),
                          style: TextStyle(fontSize: 12)),
                    ),
                    DropdownMenuItem(
                      value: ProductSortOption.highestRated,
                      child:
                          Text(context.tr('Highest Rated'), style: TextStyle(fontSize: 12)),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(productSortOptionProvider.notifier).state = val;
                    }
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Grid View of Products
          Expanded(
            child: productsAsync.when(
              data: (products) {
                if (products.isEmpty) {
                  return AppEmptyView(
                    title: context.tr('No Products Found'),
                    subtitle:
                        context.tr('No sports products match your active search or filters.'),
                    icon: Icons.inventory_2_outlined,
                    actionText: 'Clear All Filters',
                    onAction: () {
                      ref.read(productFilterProvider.notifier).state =
                          const ProductFilter();
                      ref.read(productSearchQueryProvider.notifier).state = '';
                      ref.invalidate(productListProvider);
                    },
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
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final p = products[index];
                    return ProductCard(
                      product: p,
                      onTap: () {
                        context.push(
                          AppRoutes.productDetail.replaceAll(':id', p.id),
                        );
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
            ),
          ),
        ],
      ),
    );
  }
}
