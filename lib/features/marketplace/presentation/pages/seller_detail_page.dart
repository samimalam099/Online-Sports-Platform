import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/marketplace_providers.dart';
import '../widgets/product_card.dart';

import '../../../../core/localization/app_localizations.dart';
class SellerDetailPage extends ConsumerWidget {
  final String sellerId;

  const SellerDetailPage({super.key, required this.sellerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sellerAsync = ref.watch(sellerProvider(sellerId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Seller Store Profile')),
      ),
      body: sellerAsync.when(
        data: (seller) {
          if (seller == null) {
            return Center(child: Text(context.tr('Seller store not found.')));
          }

          final sellerProductsAsync = ref.watch(productListProvider);

          return SingleChildScrollView(
            padding: AppSpacing.insetAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Seller Profile Header Card
                Container(
                  width: double.infinity,
                  padding: AppSpacing.insetAllLg,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withAlpha(50)),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          seller.name.substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                            fontSize: 32,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      AppSpacing.gapSm,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(seller.name, style: AppTypography.h2),
                          if (seller.isVerified) ...[
                            const SizedBox(width: 6),
                            const Icon(Icons.verified_rounded,
                                color: Colors.blue, size: 20),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        seller.isVerified
                            ? context.tr('✓ Verified Partner Store')
                            : context.tr('Seller Store'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      AppSpacing.gapSm,
                      Text(
                        seller.description,
                        style: AppTypography.caption,
                        textAlign: TextAlign.center,
                      ),
                      AppSpacing.gapMd,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.star_rounded,
                              color: Colors.amber, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            context.tr('{rating} ({reviewCount} Reviews)', {'rating': '${seller.rating}', 'reviewCount': '${seller.reviewCount}'}),
                            style: AppTypography.bodyMedium
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapLg,

                Text(context.tr('Products from this Seller'), style: AppTypography.h2),
                AppSpacing.gapSm,

                sellerProductsAsync.when(
                  data: (products) {
                    final sellerProds =
                        products.where((p) => p.sellerId == sellerId).toList();

                    if (sellerProds.isEmpty) {
                      return Text(context.tr('No active products from this seller.'));
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.65,
                      ),
                      itemCount: sellerProds.length,
                      itemBuilder: (context, index) {
                        final p = sellerProds[index];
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
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Text(context.tr('Error loading products: {err}', {'err': '$err'})),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error loading seller: {err}', {'err': '$err'}))),
      ),
    );
  }
}
