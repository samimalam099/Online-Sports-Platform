import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/product_variant.dart';
import '../providers/marketplace_providers.dart';
import '../widgets/variant_selector_widget.dart';

class ProductDetailPage extends ConsumerStatefulWidget {
  final String productId;

  const ProductDetailPage({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  ProductVariant? _selectedVariant;
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailsProvider(widget.productId));
    final wishlistAsync = ref.watch(wishlistNotifierProvider);

    final isWishlisted = wishlistAsync.when(
      data: (items) => items.any((i) => i.productId == widget.productId),
      loading: () => false,
      error: (_, __) => false,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: [
          IconButton(
            icon: Icon(
              isWishlisted
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isWishlisted ? AppColors.error : null,
            ),
            onPressed: () {
              ref
                  .read(wishlistNotifierProvider.notifier)
                  .toggleWishlist(widget.productId);
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => context.push(AppRoutes.cart),
          ),
        ],
      ),
      body: productAsync.when(
        data: (product) {
          if (product == null) {
            return const Center(child: Text('Product not found.'));
          }

          final sellerAsync = ref.watch(sellerProvider(product.sellerId));
          final reviewsAsync = ref.watch(productReviewsProvider(product.id));

          // Pre-select first variant if available and not selected yet
          if (product.variants.isNotEmpty && _selectedVariant == null) {
            _selectedVariant = product.variants.first;
          }

          final activePrice = _selectedVariant != null
              ? _selectedVariant!.priceInRupees
              : product.priceInRupees;

          final comparePrice = _selectedVariant != null
              ? _selectedVariant!.compareAtPriceInRupees
              : product.compareAtPriceInRupees;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: AppSpacing.insetAllLg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Image Container
                      Container(
                        height: 240,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.sports_baseball_rounded,
                            size: 96,
                            color: AppColors.primary.withAlpha(120),
                          ),
                        ),
                      ),
                      AppSpacing.gapMd,

                      // Brand & Title
                      Text(
                        product.brand.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(product.name, style: AppTypography.h2),
                      AppSpacing.gapSm,

                      // Rating & Reviews
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: Colors.amber, size: 20),
                          const SizedBox(width: 4),
                          Text(
                            '${product.rating} (${product.reviewCount} Reviews)',
                            style: AppTypography.bodyMedium,
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: product.stockStatus == StockStatus.inStock
                                  ? Colors.green.withAlpha(20)
                                  : AppColors.error.withAlpha(20),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              product.stockStatus == StockStatus.inStock
                                  ? 'In Stock'
                                  : 'Out of Stock',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color:
                                    product.stockStatus == StockStatus.inStock
                                        ? Colors.green.shade800
                                        : AppColors.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.gapMd,

                      // Price Section
                      Row(
                        children: [
                          Text(
                            '₹${activePrice.toStringAsFixed(0)}',
                            style: AppTypography.h1
                                .copyWith(color: AppColors.primary),
                          ),
                          if (comparePrice != null) ...[
                            AppSpacing.gapSm,
                            Text(
                              '₹${comparePrice.toStringAsFixed(0)}',
                              style: AppTypography.bodyMedium.copyWith(
                                decoration: TextDecoration.lineThrough,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                          if (product.discountPercentage != null) ...[
                            AppSpacing.gapSm,
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${product.discountPercentage}% OFF',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      AppSpacing.gapLg,

                      // Variant Selector
                      if (product.hasVariants) ...[
                        VariantSelectorWidget(
                          variants: product.variants,
                          selectedVariant: _selectedVariant,
                          onVariantSelected: (v) {
                            setState(() {
                              _selectedVariant = v;
                            });
                          },
                        ),
                        AppSpacing.gapLg,
                      ],

                      // Description
                      Text('Product Description', style: AppTypography.h3),
                      AppSpacing.gapSm,
                      Text(product.description,
                          style: AppTypography.bodyMedium),
                      AppSpacing.gapLg,

                      // Seller Card
                      sellerAsync.when(
                        data: (seller) {
                          if (seller == null) return const SizedBox();
                          return Card(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: AppColors.primary,
                                child: Icon(Icons.store_rounded,
                                    color: Colors.white),
                              ),
                              title: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      seller.name,
                                      style: AppTypography.h3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (seller.isVerified) ...[
                                    const SizedBox(width: 4),
                                    const Icon(Icons.verified_rounded,
                                        size: 16, color: Colors.blue),
                                    const SizedBox(width: 2),
                                    const Text('Verified',
                                        style: TextStyle(
                                            fontSize: 10, color: Colors.blue)),
                                  ],
                                ],
                              ),
                              subtitle: Text(
                                'Rating: ${seller.rating} (${seller.reviewCount} reviews)',
                                style: AppTypography.caption,
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () {
                                context.push(
                                  AppRoutes.sellerDetail
                                      .replaceAll(':id', seller.id),
                                );
                              },
                            ),
                          );
                        },
                        loading: () => const SizedBox(),
                        error: (_, __) => const SizedBox(),
                      ),
                      AppSpacing.gapLg,

                      // Reviews Summary Section
                      Text('Customer Reviews', style: AppTypography.h3),
                      AppSpacing.gapSm,
                      reviewsAsync.when(
                        data: (reviews) {
                          if (reviews.isEmpty) {
                            return const Text(
                                'No reviews yet for this product.');
                          }
                          return Column(
                            children: reviews.map((r) {
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: Padding(
                                  padding: AppSpacing.insetAllMd,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(r.userName,
                                              style: AppTypography.h3),
                                          Row(
                                            children: [
                                              const Icon(Icons.star_rounded,
                                                  size: 16,
                                                  color: Colors.amber),
                                              Text('${r.rating}'),
                                            ],
                                          ),
                                        ],
                                      ),
                                      if (r.isVerifiedPurchase)
                                        const Text('Verified Purchase',
                                            style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.green)),
                                      AppSpacing.gapXs,
                                      Text(r.comment,
                                          style: AppTypography.bodyMedium),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                        loading: () => const CircularProgressIndicator(),
                        error: (_, __) => const SizedBox(),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Sticky Add to Cart / Buy Now Bar
              Container(
                padding: AppSpacing.insetAllMd,
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(20),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.add_shopping_cart_rounded),
                        label: const Text('Add to Cart'),
                        onPressed: () {
                          ref.read(cartNotifierProvider.notifier).addToCart(
                                productId: product.id,
                                variantId: _selectedVariant?.id,
                                quantity: _quantity,
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Added ${product.name} to Cart'),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                    ),
                    AppSpacing.gapMd,
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.flash_on_rounded),
                        label: const Text('Buy Now'),
                        onPressed: () async {
                          await ref
                              .read(cartNotifierProvider.notifier)
                              .addToCart(
                                productId: product.id,
                                variantId: _selectedVariant?.id,
                                quantity: _quantity,
                              );
                          if (mounted) {
                            context.push(AppRoutes.cart);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
