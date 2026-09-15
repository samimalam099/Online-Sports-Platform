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

class _SportOption {
  final String? id;
  final String name;
  final IconData icon;
  final String emoji;

  const _SportOption({
    required this.id,
    required this.name,
    required this.icon,
    required this.emoji,
  });
}

const _allSportsOptions = [
  _SportOption(id: null, name: 'All Games', icon: Icons.sports_rounded, emoji: '🌐'),
  _SportOption(id: 'cricket', name: 'Cricket', icon: Icons.sports_cricket_rounded, emoji: '🏏'),
  _SportOption(id: 'football', name: 'Football', icon: Icons.sports_soccer_rounded, emoji: '⚽'),
  _SportOption(id: 'badminton', name: 'Badminton', icon: Icons.sports_tennis_rounded, emoji: '🏸'),
  _SportOption(id: 'tennis', name: 'Tennis', icon: Icons.sports_tennis_rounded, emoji: '🎾'),
  _SportOption(id: 'basketball', name: 'Basketball', icon: Icons.sports_basketball_rounded, emoji: '🏀'),
  _SportOption(id: 'volleyball', name: 'Volleyball', icon: Icons.sports_volleyball_rounded, emoji: '🏐'),
  _SportOption(id: 'pickleball', name: 'Pickleball', icon: Icons.sports_tennis_rounded, emoji: '🏓'),
  _SportOption(id: 'table_tennis', name: 'Table Tennis', icon: Icons.sports_kabaddi_rounded, emoji: '🏓'),
  _SportOption(id: 'swimming', name: 'Swimming', icon: Icons.pool_rounded, emoji: '🏊'),
  _SportOption(id: 'athletics', name: 'Athletics', icon: Icons.directions_run_rounded, emoji: '🏃'),
  _SportOption(id: 'squash', name: 'Squash', icon: Icons.sports_handball_rounded, emoji: '🎾'),
  _SportOption(id: 'hockey', name: 'Hockey', icon: Icons.sports_hockey_rounded, emoji: '🏑'),
  _SportOption(id: 'chess', name: 'Chess', icon: Icons.extension_rounded, emoji: '♟️'),
  _SportOption(id: 'fitness', name: 'Fitness', icon: Icons.fitness_center_rounded, emoji: '🏋️'),
  _SportOption(id: 'combat', name: 'Combat', icon: Icons.sports_mma_rounded, emoji: '🥊'),
];

class MarketplacePage extends ConsumerWidget {
  const MarketplacePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(productFilterProvider);
    final activeSportId = filter.sportId;

    final activeSport = _allSportsOptions.firstWhere(
      (s) => s.id == activeSportId,
      orElse: () => _allSportsOptions.first,
    );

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

    final sportTitlePrefix = activeSport.id != null ? '${activeSport.emoji} ${activeSport.name}' : '';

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

            // Select Game / Sport Ribbon Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.sports_score_rounded, color: AppColors.primary, size: 22),
                    const SizedBox(width: 8),
                    Text('Select Your Game', style: AppTypography.h2),
                  ],
                ),
                if (activeSportId != null)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: Text('${activeSport.name} Tools'),
                    onPressed: () => context.push(AppRoutes.marketplaceProducts),
                  ),
              ],
            ),
            AppSpacing.gapSm,

            // Multi-Game Selector Horizontal Ribbon
            SizedBox(
              height: 52,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _allSportsOptions.length,
                itemBuilder: (context, index) {
                  final sport = _allSportsOptions[index];
                  final isSelected = sport.id == activeSportId;

                  return Container(
                    margin: const EdgeInsets.only(right: 8, bottom: 4),
                    child: ChoiceChip(
                      selected: isSelected,
                      showCheckmark: false,
                      avatar: Text(sport.emoji, style: const TextStyle(fontSize: 14)),
                      label: Text(sport.name),
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.grey.shade100,
                      side: BorderSide(
                        color: isSelected ? AppColors.primary : Colors.grey.shade300,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      onSelected: (selected) {
                        if (selected) {
                          ref.read(productFilterProvider.notifier).state =
                              filter.copyWith(sportId: sport.id);
                        }
                      },
                    ),
                  );
                },
              ),
            ),
            AppSpacing.gapLg,

            // Active Game Banner if specific sport is selected
            if (activeSportId != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withAlpha(50)),
                ),
                child: Row(
                  children: [
                    Text(activeSport.emoji, style: const TextStyle(fontSize: 26)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Showing ${activeSport.name} Equipment & Tools',
                            style: AppTypography.subtitle1.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          const Text(
                            'Tap items to view details or click below to enter dedicated sport store.',
                            style: TextStyle(fontSize: 11, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(productFilterProvider.notifier).state =
                            filter.copyWith(sportId: null);
                      },
                      child: const Text('Show All', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
              AppSpacing.gapLg,
            ],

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
                // Filter categories if sportId is selected
                final displayCats = activeSportId != null
                    ? categories.where((c) => c.sportId == activeSportId).toList()
                    : categories;

                final listToShow = displayCats.isNotEmpty ? displayCats : categories;

                return SizedBox(
                  height: 90,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: listToShow.length,
                    itemBuilder: (context, index) {
                      final c = listToShow[index];
                      return Container(
                        width: 85,
                        margin: const EdgeInsets.only(right: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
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
                                backgroundColor: AppColors.primary.withAlpha(20),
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

            // Featured Products Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  sportTitlePrefix.isNotEmpty ? '$sportTitlePrefix Featured Gear' : 'Featured Sports Gear',
                  style: AppTypography.h2,
                ),
                TextButton(
                  onPressed: () => context.push(AppRoutes.marketplaceProducts),
                  child: const Text('View All'),
                ),
              ],
            ),
            AppSpacing.gapSm,
            featuredAsync.when(
              data: (products) => _buildHorizontalProductList(context, products, activeSport.name),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text('Error: $err'),
            ),
            AppSpacing.gapLg,

            // Special Offers Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  sportTitlePrefix.isNotEmpty ? '$sportTitlePrefix Hot Deals' : 'Hot Discount Offers',
                  style: AppTypography.h2,
                ),
                TextButton(
                  onPressed: () => context.push(AppRoutes.marketplaceProducts),
                  child: const Text('View All'),
                ),
              ],
            ),
            AppSpacing.gapSm,
            offersAsync.when(
              data: (products) => _buildHorizontalProductList(context, products, activeSport.name),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text('Error: $err'),
            ),
            AppSpacing.gapLg,

            // Popular Products Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  sportTitlePrefix.isNotEmpty ? '$sportTitlePrefix Popular Gear' : 'Popular Products',
                  style: AppTypography.h2,
                ),
                TextButton(
                  onPressed: () => context.push(AppRoutes.marketplaceProducts),
                  child: const Text('View All'),
                ),
              ],
            ),
            AppSpacing.gapSm,
            popularAsync.when(
              data: (products) => _buildHorizontalProductList(context, products, activeSport.name),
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
      BuildContext context, List<Product> products, String sportName) {
    if (products.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            const Icon(Icons.inventory_2_outlined, color: Colors.grey, size: 36),
            const SizedBox(height: 8),
            Text(
              'No $sportName products currently available.',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 4),
            const Text(
              'Check back soon or explore other sports equipment.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      );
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
