import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/product_review.dart';
import '../../domain/entities/product_variant.dart';
import '../providers/marketplace_providers.dart';
import '../widgets/quantity_stepper_widget.dart';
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
  int _selectedImageIndex = 0;

  final TextEditingController _pincodeController =
      TextEditingController(text: '110001');
  String? _pincodeMessage;
  bool _isCheckingPincode = false;

  @override
  void dispose() {
    _pincodeController.dispose();
    super.dispose();
  }

  Future<void> _checkPincode() async {
    final code = _pincodeController.text.trim();
    if (code.length != 6) {
      setState(() {
        _pincodeMessage = 'Please enter a valid 6-digit PIN code.';
      });
      return;
    }

    setState(() => _isCheckingPincode = true);
    try {
      final remoteDs = ref.read(marketplaceRemoteDataSourceProvider);
      final res = await remoteDs.checkPincode(code);
      setState(() {
        _pincodeMessage = res['message']?.toString() ??
            'Delivery available in 3-5 business days.';
      });
    } catch (e) {
      setState(() {
        _pincodeMessage = 'Standard delivery available to $code in 3-4 days.';
      });
    } finally {
      if (mounted) setState(() => _isCheckingPincode = false);
    }
  }

  void _showAddReviewDialog(BuildContext context, String productId) {
    int rating = 5;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Write a Review'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Your Rating:'),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final starNum = index + 1;
                        return IconButton(
                          icon: Icon(
                            starNum <= rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: Colors.amber,
                            size: 32,
                          ),
                          onPressed: () {
                            setDialogState(() => rating = starNum);
                          },
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: commentController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Your Experience',
                        hintText: 'Share feedback about the quality and performance...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    final review = ProductReview(
                      id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
                      productId: productId,
                      userId: 'current_user',
                      userName: 'You',
                      rating: rating.toDouble(),
                      comment: commentController.text.trim(),
                      isVerifiedPurchase: true,
                      status: ReviewStatus.published,
                      createdAt: DateTime.now(),
                    );
                    await ref
                        .read(productReviewRepositoryProvider)
                        .addProductReview(review);
                    ref.invalidate(productReviewsProvider(productId));
                    ref.invalidate(productDetailsProvider(productId));
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Review posted successfully!')),
                      );
                    }
                  },
                  child: const Text('Submit Review'),
                ),
              ],
            );
          },
        );
      },
    );
  }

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

          if (product.variants.isNotEmpty && _selectedVariant == null) {
            _selectedVariant = product.variants.first;
          }

          final activePrice = _selectedVariant != null
              ? _selectedVariant!.priceInRupees
              : product.priceInRupees;

          final comparePrice = _selectedVariant != null
              ? _selectedVariant!.compareAtPriceInRupees
              : product.compareAtPriceInRupees;

          final currentImageUrl = product.images.isNotEmpty
              ? product.images[_selectedImageIndex.clamp(0, product.images.length - 1)].url
              : product.primaryImageUrl;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: AppSpacing.insetAllLg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Image Viewer
                      Container(
                        height: 260,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(15),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            currentImageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Center(
                              child: Icon(
                                Icons.sports_baseball_rounded,
                                size: 96,
                                color: AppColors.primary.withAlpha(120),
                              ),
                            ),
                            loadingBuilder: (_, child, progress) {
                              if (progress == null) return child;
                              return const Center(child: CircularProgressIndicator());
                            },
                          ),
                        ),
                      ),
                      AppSpacing.gapSm,

                      // Thumbnail Carousel
                      if (product.images.length > 1) ...[
                        SizedBox(
                          height: 60,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: product.images.length,
                            itemBuilder: (context, idx) {
                              final img = product.images[idx];
                              final isSelected = idx == _selectedImageIndex;
                              return GestureDetector(
                                onTap: () => setState(() => _selectedImageIndex = idx),
                                child: Container(
                                  width: 60,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSelected ? AppColors.primary : Colors.grey.shade300,
                                      width: isSelected ? 2 : 1,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Image.network(
                                      img.url,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.image, size: 24),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        AppSpacing.gapMd,
                      ],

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

                      // Rating & Reviews & Stock Status
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade700,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star_rounded, color: Colors.white, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  '${product.rating}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '(${product.reviewCount} Ratings)',
                            style: AppTypography.caption,
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: product.stockStatus == StockStatus.inStock
                                  ? Colors.green.withAlpha(25)
                                  : AppColors.error.withAlpha(25),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              product.stockStatus == StockStatus.inStock ? 'In Stock' : 'Out of Stock',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: product.stockStatus == StockStatus.inStock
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
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '₹${activePrice.toStringAsFixed(0)}',
                            style: AppTypography.h1.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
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
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.red.shade600,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${product.discountPercentage}% OFF',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const Text(
                        'Inclusive of all taxes. Free shipping on orders above ₹999.',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      AppSpacing.gapLg,

                      // Variant Selector & Quantity Stepper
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
                        AppSpacing.gapMd,
                      ],

                      // Quantity Selector
                      Row(
                        children: [
                          const Text('Quantity:', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(width: 16),
                          QuantityStepperWidget(
                            quantity: _quantity,
                            maxQuantity: _selectedVariant?.stockQuantity ?? 10,
                            onChanged: (newQty) {
                              setState(() => _quantity = newQty);
                            },
                          ),
                        ],
                      ),
                      AppSpacing.gapLg,

                      // Delivery PIN Code Checker
                      Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: AppSpacing.insetAllMd,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.local_shipping_outlined, color: AppColors.primary),
                                  const SizedBox(width: 8),
                                  Text('Delivery & Serviceability', style: AppTypography.h3),
                                ],
                              ),
                              AppSpacing.gapSm,
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _pincodeController,
                                      keyboardType: TextInputType.number,
                                      maxLength: 6,
                                      decoration: const InputDecoration(
                                        hintText: 'Enter 6-digit PIN code',
                                        counterText: '',
                                        isDense: true,
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: _isCheckingPincode ? null : _checkPincode,
                                    child: _isCheckingPincode
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          )
                                        : const Text('Check'),
                                  ),
                                ],
                              ),
                              if (_pincodeMessage != null) ...[
                                AppSpacing.gapSm,
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withAlpha(20),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.check_circle_outline, color: Colors.green, size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _pincodeMessage!,
                                          style: const TextStyle(fontSize: 12, color: Colors.green),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      AppSpacing.gapLg,

                      // Trust Badges
                      Row(
                        children: [
                          Expanded(
                            child: _buildTrustBadge(
                              icon: Icons.assignment_return_outlined,
                              title: '7 Days Return',
                              subtitle: 'Easy replacements',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTrustBadge(
                              icon: Icons.verified_user_outlined,
                              title: '100% Genuine',
                              subtitle: 'Direct from brand',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTrustBadge(
                              icon: Icons.security_outlined,
                              title: 'Warranty',
                              subtitle: 'Brand supported',
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.gapLg,

                      // Description
                      Text('Product Description', style: AppTypography.h3),
                      AppSpacing.gapSm,
                      Text(product.description, style: AppTypography.bodyMedium),
                      AppSpacing.gapLg,

                      // Specifications Table
                      if (product.specifications.isNotEmpty) ...[
                        Text('Specifications & Details', style: AppTypography.h3),
                        AppSpacing.gapSm,
                        Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            children: product.specifications.map((spec) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(color: Colors.grey.shade200),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        spec.key,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        spec.formattedValue,
                                        style: TextStyle(color: Colors.grey.shade800, fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        AppSpacing.gapLg,
                      ],

                      // Seller Card
                      sellerAsync.when(
                        data: (seller) {
                          if (seller == null) return const SizedBox();
                          return Card(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: AppColors.primary,
                                child: Icon(Icons.store_rounded, color: Colors.white),
                              ),
                              title: Text(seller.name, style: AppTypography.h3),
                              subtitle: Text(
                                'Rating: ${seller.rating} ★ (${seller.reviewCount} orders)',
                                style: AppTypography.caption,
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () {
                                context.push(
                                  AppRoutes.sellerDetail.replaceAll(':id', seller.id),
                                );
                              },
                            ),
                          );
                        },
                        loading: () => const SizedBox(),
                        error: (_, __) => const SizedBox(),
                      ),
                      AppSpacing.gapLg,

                      // Reviews Summary Section with Add Review button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Customer Reviews', style: AppTypography.h3),
                          TextButton.icon(
                            icon: const Icon(Icons.rate_review_outlined, size: 18),
                            label: const Text('Write Review'),
                            onPressed: () => _showAddReviewDialog(context, product.id),
                          ),
                        ],
                      ),
                      AppSpacing.gapSm,
                      reviewsAsync.when(
                        data: (reviews) {
                          if (reviews.isEmpty) {
                            return const Text('No reviews yet. Be the first to review this product!');
                          }
                          return Column(
                            children: reviews.map((r) {
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: Padding(
                                  padding: AppSpacing.insetAllMd,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(r.userName, style: AppTypography.h3),
                                          Row(
                                            children: List.generate(
                                              5,
                                              (idx) => Icon(
                                                idx < r.rating.floor()
                                                    ? Icons.star_rounded
                                                    : Icons.star_outline_rounded,
                                                size: 16,
                                                color: Colors.amber,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (r.isVerifiedPurchase)
                                        const Text(
                                          'Verified Purchase',
                                          style: TextStyle(fontSize: 10, color: Colors.green),
                                        ),
                                      AppSpacing.gapXs,
                                      Text(r.comment, style: AppTypography.bodyMedium),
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
                          await ref.read(cartNotifierProvider.notifier).addToCart(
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

  Widget _buildTrustBadge({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
            textAlign: TextAlign.center,
          ),
          Text(
            subtitle,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 9),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
