import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/product.dart';
import '../providers/marketplace_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class ProductCard extends ConsumerWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistAsync = ref.watch(wishlistNotifierProvider);
    final isWishlisted = wishlistAsync.when(
      data: (items) => items.any((i) => i.productId == product.id),
      loading: () => false,
      error: (_, __) => false,
    );

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.insetAllSm,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image container with wishlist heart, discount badge & PLAYXERA logo overlay
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: product.images.isNotEmpty
                            ? Image.network(
                                product.images.first.url,
                                fit: BoxFit.cover,
                                cacheWidth: 400,
                                errorBuilder: (ctx, err, stack) => _buildPlaceholderIcon(),
                              )
                            : _buildPlaceholderIcon(),
                      ),
                    ),
                    if (product.discountPercentage != null)
                      Positioned(
                        top: 4,
                        left: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            context.tr('{discountPercentage}% OFF', {'discountPercentage': '${product.discountPercentage}'}),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () {
                          ref
                              .read(wishlistNotifierProvider.notifier)
                              .toggleWishlist(product.id);
                        },
                        child: CircleAvatar(
                          radius: 14,
                          backgroundColor: Colors.white.withAlpha(220),
                          child: Icon(
                            isWishlisted
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 16,
                            color: isWishlisted ? AppColors.error : Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ),
                    // PLAYXERA Logo Badge attached to Product Image
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(230),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.primary.withAlpha(40)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(15),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/images/playxera_logo.png',
                              height: 12,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Text(
                                'PLAYXERA',
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.gapXs,
              Text(
                product.brand.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              Text(
                product.name,
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              // Rating row
              Row(
                children: [
                  const Icon(Icons.star_rounded, size: 14, color: Colors.amber),
                  const SizedBox(width: 2),
                  Text(
                    '${product.rating} (${product.reviewCount})',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                  ),
                ],
              ),
              AppSpacing.gapXs,
              // Price row
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Text(
                      '₹${product.priceInRupees.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.primary,
                      ),
                    ),
                    if (product.compareAtPriceInRupees != null) ...[
                      const SizedBox(width: 4),
                      Text(
                        '₹${product.compareAtPriceInRupees!.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 11,
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    product.stockStatus == StockStatus.inStock
                        ? context.tr('In Stock')
                        : context.tr('Out of Stock'),
                    style: TextStyle(
                      fontSize: 10,
                      color: product.stockStatus == StockStatus.inStock
                          ? Colors.green.shade800
                          : AppColors.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      ref.read(cartNotifierProvider.notifier).addToCart(
                            productId: product.id,
                            variantId: product.variants.isNotEmpty
                                ? product.variants.first.id
                                : null,
                            quantity: 1,
                          );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(context.tr('Added {name} to Cart', {'name': '${product.name}'})),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.add_shopping_cart_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderIcon() {
    final iconData = _getSportIcon(product.name);
    return Center(
      child: Icon(
        iconData,
        size: 44,
        color: AppColors.primary.withAlpha(120),
      ),
    );
  }

  IconData _getSportIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('cricket') || lower.contains('bat') || lower.contains('ball')) {
      return Icons.sports_cricket_rounded;
    }
    if (lower.contains('football') || lower.contains('soccer')) {
      return Icons.sports_soccer_rounded;
    }
    if (lower.contains('tennis') || lower.contains('racket')) {
      return Icons.sports_tennis_rounded;
    }
    if (lower.contains('basketball') || lower.contains('hoop')) {
      return Icons.sports_basketball_rounded;
    }
    if (lower.contains('volleyball')) {
      return Icons.sports_volleyball_rounded;
    }
    if (lower.contains('badminton') || lower.contains('shuttle')) {
      return Icons.sports_kabaddi_rounded;
    }
    if (lower.contains('hockey')) {
      return Icons.sports_hockey_rounded;
    }
    return Icons.sports_rounded;
  }
}
