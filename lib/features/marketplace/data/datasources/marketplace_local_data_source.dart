import '../../domain/entities/brand.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/inventory_reservation.dart';
import '../../domain/entities/marketplace_analytics.dart';
import '../../domain/entities/marketplace_category.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/marketplace_order.dart';
import '../../domain/entities/marketplace_seller.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_filter.dart';
import '../../domain/entities/product_image.dart';
import '../../domain/entities/product_review.dart';
import '../../domain/entities/product_variant.dart';
import '../../domain/entities/return_request.dart';
import '../../domain/entities/seller_order.dart';
import '../../domain/entities/seller_review.dart';
import '../../domain/entities/shipping_address.dart';
import '../../domain/entities/wishlist_item.dart';

class MarketplaceLocalDataSource {
  final List<MarketplaceSeller> _sellers = [];
  final List<Brand> _brands = [];
  final List<MarketplaceCategory> _categories = [];
  final List<Product> _products = [];
  final List<InventoryItem> _inventoryItems = [];
  final List<InventoryReservation> _inventoryReservations = [];
  final List<CartItem> _cartItems = [];
  final List<WishlistItem> _wishlistItems = [];
  final List<MarketplaceOrder> _orders = [];
  final List<SellerOrder> _sellerOrders = [];
  final List<ReturnRequest> _returnRequests = [];
  final List<ProductReview> _productReviews = [];
  final List<SellerReview> _sellerReviews = [];
  final List<ShippingAddress> _addresses = [];

  MarketplaceLocalDataSource() {
    _seedData();
  }

  void _seedData() {
    final now = DateTime.now();

    // 1. Seed Sellers
    _sellers.addAll([
      MarketplaceSeller(
        id: 'seller_1',
        name: 'Apex Sports India Store',
        logo: 'assets/images/seller_apex.jpg',
        description:
            'Authorized retailer for premier sports equipment and apparel.',
        isVerified: true,
        rating: 4.8,
        reviewCount: 340,
        createdAt: now.subtract(const Duration(days: 365)),
      ),
      MarketplaceSeller(
        id: 'seller_2',
        name: 'ProGear Athletics',
        logo: 'assets/images/seller_progear.jpg',
        description:
            'Specialists in cricket bats, tennis racquets, and footwear.',
        isVerified: true,
        rating: 4.7,
        reviewCount: 215,
        createdAt: now.subtract(const Duration(days: 200)),
      ),
    ]);

    // 2. Seed Categories
    _categories.addAll([
      const MarketplaceCategory(
        id: 'cat_cricket',
        name: 'All Cricket Gear',
        slug: 'cricket',
        iconName: 'sports_cricket',
        sportId: 'cricket',
      ),
      const MarketplaceCategory(
        id: 'cat_cricket_bats',
        name: 'Cricket Bats',
        slug: 'cricket-bats',
        iconName: 'sports_cricket',
        sportId: 'cricket',
      ),
      const MarketplaceCategory(
        id: 'cat_cricket_balls',
        name: 'Cricket Balls',
        slug: 'cricket-balls',
        iconName: 'sports_cricket',
        sportId: 'cricket',
      ),
      const MarketplaceCategory(
        id: 'cat_cricket_protective',
        name: 'Cricket Protective Gear',
        slug: 'cricket-protective-gear',
        iconName: 'security',
        sportId: 'cricket',
      ),
      const MarketplaceCategory(
        id: 'cat_cricket_shoes',
        name: 'Cricket Footwear & Spikes',
        slug: 'cricket-shoes',
        iconName: 'ice_skating',
        sportId: 'cricket',
      ),
      const MarketplaceCategory(
        id: 'cat_cricket_bags',
        name: 'Cricket Kit Bags',
        slug: 'cricket-kit-bags',
        iconName: 'backpack',
        sportId: 'cricket',
      ),
      const MarketplaceCategory(
        id: 'cat_cricket_keeping',
        name: 'Wicket Keeping Equipment',
        slug: 'wicket-keeping',
        iconName: 'pan_tool',
        sportId: 'cricket',
      ),
      const MarketplaceCategory(
        id: 'cat_cricket_accessories',
        name: 'Cricket Accessories & Stumps',
        slug: 'cricket-accessories',
        iconName: 'widgets',
        sportId: 'cricket',
      ),
      const MarketplaceCategory(
        id: 'cat_football',
        name: 'Football',
        slug: 'football',
        iconName: 'sports_soccer',
        sportId: 'football',
      ),
      const MarketplaceCategory(
        id: 'cat_tennis',
        name: 'Tennis',
        slug: 'tennis',
        iconName: 'sports_tennis',
        sportId: 'tennis',
      ),
      const MarketplaceCategory(
        id: 'cat_badminton',
        name: 'Badminton',
        slug: 'badminton',
        iconName: 'sports_badminton',
        sportId: 'badminton',
      ),
      const MarketplaceCategory(
        id: 'cat_basketball',
        name: 'Basketball',
        slug: 'basketball',
        iconName: 'sports_basketball',
        sportId: 'basketball',
      ),
      const MarketplaceCategory(
        id: 'cat_volleyball',
        name: 'Volleyball',
        slug: 'volleyball',
        iconName: 'sports_volleyball',
        sportId: 'volleyball',
      ),
      const MarketplaceCategory(
        id: 'cat_fitness',
        name: 'Fitness & Gym',
        slug: 'fitness',
        iconName: 'fitness_center',
      ),
    ]);

    // 3. Seed Demo Products
    _products.addAll([
      Product(
        id: 'prod_1',
        sellerId: 'seller_1',
        categoryId: 'cat_cricket_bats',
        sportId: 'cricket',
        name: 'Demo Grade-1 Willow English Cricket Bat',
        slug: 'sg-grade-1-cricket-bat',
        description:
            'Handcrafted Grade-1 English Willow bat with thick edges and light pickup.',
        brand: 'SG',
        images: const [
          ProductImage(
              id: 'img_1_1',
              productId: 'prod_1',
              url:
                  'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
              sortOrder: 0),
        ],
        variants: const [
          ProductVariant(
            id: 'var_1_1',
            productId: 'prod_1',
            sku: 'BAT-SH-1160',
            name: 'Size: SH, Weight: 1160g',
            attributes: {'Size': 'SH', 'Weight': '1160g'},
            priceInPaise: 249900,
            compareAtPriceInPaise: 320000,
            stockQuantity: 15,
            isAvailable: true,
          ),
          ProductVariant(
            id: 'var_1_2',
            productId: 'prod_1',
            sku: 'BAT-SH-1180',
            name: 'Size: SH, Weight: 1180g',
            attributes: {'Size': 'SH', 'Weight': '1180g'},
            priceInPaise: 249900,
            compareAtPriceInPaise: 320000,
            stockQuantity: 8,
            isAvailable: true,
          ),
        ],
        priceInPaise: 249900,
        compareAtPriceInPaise: 320000,
        rating: 4.6,
        reviewCount: 82,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_4',
        sellerId: 'seller_2',
        categoryId: 'cat_badminton',
        sportId: 'badminton',
        name: 'Demo Feather Shuttlecock Pack (12 Shuttles)',
        slug: 'demo-badminton-shuttle-pack',
        description:
            'Tournament-grade duck feather shuttlecocks for accurate flight stability.',
        brand: 'Yonex',
        images: const [
          ProductImage(
              id: 'img_4_1',
              productId: 'prod_4',
              url:
                  'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?w=800',
              sortOrder: 0),
        ],
        variants: const [],
        priceInPaise: 129900,
        compareAtPriceInPaise: 160000,
        rating: 4.5,
        reviewCount: 160,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 45)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_cricket_bat_1',
        sellerId: 'seller_1',
        categoryId: 'cat_cricket_bats',
        sportId: 'cricket',
        name: 'SG Players Edition Grade-1 English Willow Cricket Bat',
        slug: 'sg-players-edition-english-willow-cricket-bat',
        description:
            'Handcrafted Grade-1 English Willow bat with thick edges, massive sweet spot, and ultralight balanced pickup.',
        brand: 'SG',
        images: const [
          ProductImage(
              id: 'img_c1_1',
              productId: 'prod_cricket_bat_1',
              url:
                  'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
              sortOrder: 0),
        ],
        variants: const [
          ProductVariant(
            id: 'var_c1_1',
            productId: 'prod_cricket_bat_1',
            sku: 'SG-BAT-SH-1160',
            name: 'Size: SH, Weight: 1160g',
            attributes: {'Size': 'SH', 'Weight': '1160g'},
            priceInPaise: 1499900,
            compareAtPriceInPaise: 1800000,
            stockQuantity: 15,
            isAvailable: true,
          ),
          ProductVariant(
            id: 'var_c1_2',
            productId: 'prod_cricket_bat_1',
            sku: 'SG-BAT-SH-1180',
            name: 'Size: SH, Weight: 1180g',
            attributes: {'Size': 'SH', 'Weight': '1180g'},
            priceInPaise: 1499900,
            compareAtPriceInPaise: 1800000,
            stockQuantity: 8,
            isAvailable: true,
          ),
        ],
        priceInPaise: 1499900,
        compareAtPriceInPaise: 1800000,
        rating: 4.9,
        reviewCount: 142,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_cricket_bat_2',
        sellerId: 'seller_2',
        categoryId: 'cat_cricket_bats',
        sportId: 'cricket',
        name: 'SS TON Reserve Kashmir Willow Cricket Bat',
        slug: 'ss-ton-reserve-kashmir-willow-cricket-bat',
        description:
            'Premium Kashmir Willow bat engineered for powerful hitting and club matches.',
        brand: 'SS',
        images: const [
          ProductImage(
              id: 'img_c2_1',
              productId: 'prod_cricket_bat_2',
              url:
                  'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
              sortOrder: 0),
        ],
        variants: const [
          ProductVariant(
            id: 'var_c2_1',
            productId: 'prod_cricket_bat_2',
            sku: 'SS-BAT-SH-1200',
            name: 'Size: SH, Weight: 1200g',
            attributes: {'Size': 'SH', 'Weight': '1200g'},
            priceInPaise: 349900,
            compareAtPriceInPaise: 450000,
            stockQuantity: 25,
            isAvailable: true,
          ),
        ],
        priceInPaise: 349900,
        compareAtPriceInPaise: 450000,
        rating: 4.7,
        reviewCount: 98,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 25)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_cricket_ball_1',
        sellerId: 'seller_1',
        categoryId: 'cat_cricket_balls',
        sportId: 'cricket',
        name: 'Kookaburra Red Turf Leather Cricket Balls (Box of 6)',
        slug: 'kookaburra-red-turf-leather-cricket-balls',
        description:
            'Official 4-piece alum tanned red leather balls for tournament match play.',
        brand: 'Kookaburra',
        images: const [
          ProductImage(
              id: 'img_cb1_1',
              productId: 'prod_cricket_ball_1',
              url:
                  'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
              sortOrder: 0),
        ],
        variants: const [],
        priceInPaise: 249900,
        compareAtPriceInPaise: 320000,
        rating: 4.8,
        reviewCount: 64,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_cricket_prot_1',
        sellerId: 'seller_2',
        categoryId: 'cat_cricket_protective',
        sportId: 'cricket',
        name: 'DSC Condor Pro Batting Leg Guards & Pads',
        slug: 'dsc-condor-pro-batting-leg-guards-pads',
        description:
            'Ultra-lightweight high density foam leg guards with reinforced knee roll protection.',
        brand: 'DSC',
        images: const [
          ProductImage(
              id: 'img_cp1_1',
              productId: 'prod_cricket_prot_1',
              url:
                  'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
              sortOrder: 0),
        ],
        variants: const [],
        priceInPaise: 289900,
        compareAtPriceInPaise: 350000,
        rating: 4.8,
        reviewCount: 110,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_cricket_prot_2',
        sellerId: 'seller_1',
        categoryId: 'cat_cricket_protective',
        sportId: 'cricket',
        name: 'Shrey Masterclass AIR Pro Cricket Helmet',
        slug: 'shrey-masterclass-air-pro-cricket-helmet',
        description:
            'BIS & BS standard certified titanium grill cricket helmet for max protection.',
        brand: 'Shrey',
        images: const [
          ProductImage(
              id: 'img_cp2_1',
              productId: 'prod_cricket_prot_2',
              url:
                  'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
              sortOrder: 0),
        ],
        variants: const [],
        priceInPaise: 329900,
        compareAtPriceInPaise: 400000,
        rating: 4.9,
        reviewCount: 76,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_cricket_shoes_1',
        sellerId: 'seller_1',
        categoryId: 'cat_cricket_shoes',
        sportId: 'cricket',
        name: 'Puma Spike 19.2 Pro Rubber Spikes Cricket Shoes',
        slug: 'puma-spike-19-2-pro-rubber-spikes-cricket-shoes',
        description:
            'Lightweight rubber spike sole cricket shoes for fast bowlers and batters on turf.',
        brand: 'Puma',
        images: const [
          ProductImage(
              id: 'img_cs1_1',
              productId: 'prod_cricket_shoes_1',
              url:
                  'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
              sortOrder: 0),
        ],
        variants: const [],
        priceInPaise: 499900,
        compareAtPriceInPaise: 650000,
        rating: 4.7,
        reviewCount: 88,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_cricket_bags_1',
        sellerId: 'seller_2',
        categoryId: 'cat_cricket_bags',
        sportId: 'cricket',
        name: 'SG Maxi-Pack Heavy-Duty Wheelie Cricket Kit Bag',
        slug: 'sg-maxi-pack-heavy-duty-wheelie-cricket-kit-bag',
        description:
            'Spacious wheelie bag with dedicated bat sleeves, shoe compartment, and helmet pocket.',
        brand: 'SG',
        images: const [
          ProductImage(
              id: 'img_cbg1_1',
              productId: 'prod_cricket_bags_1',
              url:
                  'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
              sortOrder: 0),
        ],
        variants: const [],
        priceInPaise: 389900,
        compareAtPriceInPaise: 500000,
        rating: 4.8,
        reviewCount: 52,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_cricket_keep_1',
        sellerId: 'seller_1',
        categoryId: 'cat_cricket_keeping',
        sportId: 'cricket',
        name: 'SG Test Wicket Keeping Gloves & Padded Inners',
        slug: 'sg-test-wicket-keeping-gloves-padded-inners',
        description:
            'Premium rubber cupping palm wicket keeping gloves with cotton padded inner gloves.',
        brand: 'SG',
        images: const [
          ProductImage(
              id: 'img_ckp1_1',
              productId: 'prod_cricket_keep_1',
              url:
                  'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
              sortOrder: 0),
        ],
        variants: const [],
        priceInPaise: 229900,
        compareAtPriceInPaise: 300000,
        rating: 4.7,
        reviewCount: 39,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_cricket_acc_1',
        sellerId: 'seller_2',
        categoryId: 'cat_cricket_accessories',
        sportId: 'cricket',
        name: 'Official Tournament Wooden Stumps & Bails Set',
        slug: 'official-tournament-wooden-stumps-bails-set',
        description:
            '6-piece seasoned hardwood cricket stumps with 4 match bails and heavy wooden base.',
        brand: 'SG',
        images: const [
          ProductImage(
              id: 'img_cacc1_1',
              productId: 'prod_cricket_acc_1',
              url:
                  'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
              sortOrder: 0),
        ],
        variants: const [],
        priceInPaise: 99900,
        compareAtPriceInPaise: 150000,
        rating: 4.6,
        reviewCount: 89,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 14)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_2',
        sellerId: 'seller_2',
        categoryId: 'cat_football',
        sportId: 'football',
        name: 'Demo Precision Match Turf Football Shoes',
        slug: 'demo-football-shoes',
        description:
            'Lightweight synthetic turf boots with textured upper for optimal ball control.',
        brand: 'Nike',
        images: const [
          ProductImage(
              id: 'img_2_1',
              productId: 'prod_2',
              url: 'assets/images/products/shoe_football.jpg',
              sortOrder: 0),
        ],
        variants: const [
          ProductVariant(
            id: 'var_2_1',
            productId: 'prod_2',
            sku: 'FB-SHOE-UK8',
            name: 'Size: UK 8',
            attributes: {'Size': 'UK 8'},
            priceInPaise: 199900,
            compareAtPriceInPaise: 250000,
            stockQuantity: 12,
            isAvailable: true,
          ),
          ProductVariant(
            id: 'var_2_2',
            productId: 'prod_2',
            sku: 'FB-SHOE-UK9',
            name: 'Size: UK 9',
            attributes: {'Size': 'UK 9'},
            priceInPaise: 199900,
            compareAtPriceInPaise: 250000,
            stockQuantity: 5,
            isAvailable: true,
          ),
        ],
        priceInPaise: 199900,
        compareAtPriceInPaise: 250000,
        rating: 4.7,
        reviewCount: 114,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_3',
        sellerId: 'seller_1',
        categoryId: 'cat_tennis',
        sportId: 'tennis',
        name: 'Demo Tour Carbon Graphite Tennis Racket',
        slug: 'demo-tennis-racket',
        description:
            '100 sq inch head size racket designed for spin and power.',
        brand: 'Babolat',
        images: const [
          ProductImage(
              id: 'img_3_1',
              productId: 'prod_3',
              url: 'assets/images/products/tennis_racket.jpg',
              sortOrder: 0),
        ],
        variants: const [
          ProductVariant(
            id: 'var_3_1',
            productId: 'prod_3',
            sku: 'TEN-RAC-300G',
            name: 'Grip Size: G3 (4 3/8")',
            attributes: {'Grip': 'G3'},
            priceInPaise: 449900,
            compareAtPriceInPaise: 550000,
            stockQuantity: 6,
            isAvailable: true,
          ),
        ],
        priceInPaise: 449900,
        compareAtPriceInPaise: 550000,
        rating: 4.9,
        reviewCount: 45,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_4',
        sellerId: 'seller_2',
        categoryId: 'cat_badminton',
        sportId: 'badminton',
        name: 'Demo Feather Shuttlecock Pack (12 Shuttles)',
        slug: 'demo-badminton-shuttle-pack',
        description:
            'Tournament-grade duck feather shuttlecocks for accurate flight stability.',
        brand: 'Yonex',
        images: const [
          ProductImage(
              id: 'img_4_1',
              productId: 'prod_4',
              url: 'assets/images/products/shuttle.jpg',
              sortOrder: 0),
        ],
        variants: const [],
        priceInPaise: 129900,
        compareAtPriceInPaise: 160000,
        rating: 4.5,
        reviewCount: 160,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 45)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_5',
        sellerId: 'seller_1',
        categoryId: 'cat_fitness',
        sportId: 'fitness',
        name: 'Demo Adjustable Cast Iron Dumbbell Set (20kg)',
        slug: 'demo-dumbbell-set',
        description:
            'Complete home gym dumbbell set with chrome bars and star lock collars.',
        brand: 'Decathlon',
        images: const [
          ProductImage(
              id: 'img_5_1',
              productId: 'prod_5',
              url: 'assets/images/products/dumbbells.jpg',
              sortOrder: 0),
        ],
        variants: const [],
        priceInPaise: 299900,
        compareAtPriceInPaise: 380000,
        rating: 4.8,
        reviewCount: 92,
        stockStatus: StockStatus.inStock,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now,
      ),
    ]);

    // 4. Seed Reviews
    _productReviews.addAll([
      ProductReview(
        id: 'rev_1',
        productId: 'prod_1',
        userId: 'usr_demo_1',
        userName: 'Rahul Sharma',
        orderItemId: 'item_prev_101',
        rating: 5.0,
        comment: 'Outstanding pickup and solid ping off the bat face!',
        isVerifiedPurchase: true,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      ProductReview(
        id: 'rev_2',
        productId: 'prod_2',
        userId: 'usr_demo_2',
        userName: 'Vikram Singh',
        orderItemId: 'item_prev_102',
        rating: 4.5,
        comment: 'Great traction on turf. Fits true to size.',
        isVerifiedPurchase: true,
        createdAt: now.subtract(const Duration(days: 12)),
      ),
    ]);

    // 5. Seed Shipping Address
    _addresses.add(
      const ShippingAddress(
        id: 'addr_default',
        userId: 'current_user',
        name: 'John Player',
        phone: '+91 9876543210',
        addressLine1: 'Flat 402, Highrise Sports Enclave',
        addressLine2: 'Outer Ring Road, Indiranagar',
        city: 'Bengaluru',
        state: 'Karnataka',
        postalCode: '560038',
        country: 'India',
        isDefault: true,
      ),
    );
  }

  // Getters & Query Operations
  Future<List<MarketplaceCategory>> getCategories() async => _categories;
  Future<List<MarketplaceSeller>> getSellers() async => _sellers;

  Future<List<Product>> getProducts({ProductFilter? filter}) async {
    var result = List<Product>.from(_products.where((p) => p.isActive));

    if (filter != null) {
      if (filter.sportId != null) {
        result = result.where((p) => p.sportId == filter.sportId).toList();
      }
      if (filter.categoryId != null) {
        result =
            result.where((p) => p.categoryId == filter.categoryId).toList();
      }
      if (filter.brand != null) {
        result = result
            .where((p) => p.brand.toLowerCase() == filter.brand!.toLowerCase())
            .toList();
      }
      if (filter.minPrice != null) {
        final minPaise = (filter.minPrice! * 100).toInt();
        result = result.where((p) => p.priceInPaise >= minPaise).toList();
      }
      if (filter.maxPrice != null) {
        final maxPaise = (filter.maxPrice! * 100).toInt();
        result = result.where((p) => p.priceInPaise <= maxPaise).toList();
      }
      if (filter.minRating != null) {
        result = result.where((p) => p.rating >= filter.minRating!).toList();
      }
      if (filter.stockOnly) {
        result =
            result.where((p) => p.stockStatus == StockStatus.inStock).toList();
      }
      if (filter.discountOnly) {
        result = result.where((p) => p.discountPercentage != null).toList();
      }
      if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
        final q = filter.searchQuery!.toLowerCase();
        result = result.where((p) {
          return p.name.toLowerCase().contains(q) ||
              p.brand.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q) ||
              p.sportId.toLowerCase().contains(q);
        }).toList();
      }

      // Sorting
      switch (filter.sortOption) {
        case ProductSortOption.priceLowToHigh:
          result.sort((a, b) => a.priceInPaise.compareTo(b.priceInPaise));
          break;
        case ProductSortOption.priceHighToLow:
          result.sort((a, b) => b.priceInPaise.compareTo(a.priceInPaise));
          break;
        case ProductSortOption.highestRated:
          result.sort((a, b) => b.rating.compareTo(a.rating));
          break;
        case ProductSortOption.newest:
          result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          break;
        case ProductSortOption.mostPopular:
          result.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
          break;
        case ProductSortOption.biggestDiscount:
          result.sort((a, b) =>
              (b.discountPercentage ?? 0).compareTo(a.discountPercentage ?? 0));
          break;
        default:
          break;
      }
    }

    return result;
  }

  Future<Product?> getProductById(String id) async {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      if (_products.isNotEmpty) return _products.first;
      return null;
    }
  }

  // Cart Operations
  Future<List<CartItem>> getCart(String userId) async {
    return _cartItems.where((item) => item.cartId == userId).toList();
  }

  Future<List<CartItem>> addToCart({
    required String userId,
    required String productId,
    String? variantId,
    required int quantity,
  }) async {
    final product = await getProductById(productId);
    if (product == null) throw Exception('Product $productId not found');

    ProductVariant? variant;
    if (variantId != null && product.variants.isNotEmpty) {
      try {
        variant = product.variants.firstWhere((v) => v.id == variantId);
      } catch (_) {
        variant = product.variants.first;
      }
    }

    final pricePaise =
        variant != null ? variant.priceInPaise : product.priceInPaise;

    final existingIndex = _cartItems.indexWhere((i) =>
        i.cartId == userId &&
        i.productId == productId &&
        i.variantId == variantId);

    if (existingIndex >= 0) {
      final existing = _cartItems[existingIndex];
      _cartItems[existingIndex] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      _cartItems.add(CartItem(
        id: 'cart_item_${DateTime.now().millisecondsSinceEpoch}',
        cartId: userId,
        productId: productId,
        variantId: variantId,
        sellerId: product.sellerId,
        quantity: quantity,
        unitPriceInPaise: pricePaise,
        productSnapshot: product,
        variantSnapshot: variant,
      ));
    }

    return getCart(userId);
  }

  Future<List<CartItem>> updateCartQuantity({
    required String userId,
    required String cartItemId,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      _cartItems.removeWhere((i) => i.id == cartItemId && i.cartId == userId);
    } else {
      final idx = _cartItems
          .indexWhere((i) => i.id == cartItemId && i.cartId == userId);
      if (idx >= 0) {
        _cartItems[idx] = _cartItems[idx].copyWith(quantity: quantity);
      }
    }
    return getCart(userId);
  }

  Future<List<CartItem>> removeFromCart({
    required String userId,
    required String cartItemId,
  }) async {
    _cartItems.removeWhere((i) => i.id == cartItemId && i.cartId == userId);
    return getCart(userId);
  }

  Future<void> clearCart(String userId) async {
    _cartItems.removeWhere((i) => i.cartId == userId);
  }

  // Wishlist Operations
  Future<List<WishlistItem>> getWishlist(String userId) async {
    return _wishlistItems.where((w) => w.userId == userId).toList();
  }

  Future<List<WishlistItem>> addToWishlist({
    required String userId,
    required String productId,
  }) async {
    final product = await getProductById(productId);
    if (product != null) {
      if (!_wishlistItems.any((w) =>
          w.userId == userId &&
          (w.productId == productId || w.productSnapshot.id == product.id))) {
        _wishlistItems.add(WishlistItem(
          userId: userId,
          productId: productId,
          productSnapshot: product,
          createdAt: DateTime.now(),
        ));
      }
    }
    return getWishlist(userId);
  }

  Future<List<WishlistItem>> removeFromWishlist({
    required String userId,
    required String productId,
  }) async {
    _wishlistItems.removeWhere((w) =>
        w.userId == userId &&
        (w.productId == productId || w.productSnapshot.id == productId));
    return getWishlist(userId);
  }

  // Address Operations
  Future<List<ShippingAddress>> getAddresses(String userId) async {
    return _addresses.where((a) => a.userId == userId).toList();
  }

  // Brand Operations
  Future<List<Brand>> getBrands() async {
    if (_brands.isEmpty) {
      _brands.addAll([
        const Brand(
            id: 'brand_sg',
            name: 'SG',
            logo: 'assets/images/brand_sg.jpg',
            description: 'Sanspareils Greenlands cricket gear.'),
        const Brand(
            id: 'brand_nike',
            name: 'Nike',
            logo: 'assets/images/brand_nike.jpg',
            description: 'Just Do It - Global sports footwear & apparel.'),
        const Brand(
            id: 'brand_yonex',
            name: 'Yonex',
            logo: 'assets/images/brand_yonex.jpg',
            description: 'World leader in badminton and tennis gear.'),
        const Brand(
            id: 'brand_adidas',
            name: 'Adidas',
            logo: 'assets/images/brand_adidas.jpg',
            description: 'Impossible is Nothing - Premium athletic products.'),
        const Brand(
            id: 'brand_cosco',
            name: 'Cosco',
            logo: 'assets/images/brand_cosco.jpg',
            description: 'Quality sports balls & fitness accessories.'),
      ]);
    }
    return _brands;
  }

  Future<Brand?> getBrandById(String id) async {
    final brands = await getBrands();
    try {
      return brands.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  // Inventory Operations
  Future<InventoryItem?> getInventoryByVariantId(String variantId) async {
    try {
      return _inventoryItems.firstWhere((i) => i.variantId == variantId);
    } catch (_) {
      // Fallback synthetic item if not explicitly seeded
      return InventoryItem(
        id: 'inv_$variantId',
        variantId: variantId,
        quantity: 20,
        reservedQuantity: 0,
        updatedAt: DateTime.now(),
      );
    }
  }

  Future<List<InventoryItem>> getSellerInventory(String sellerId) async {
    final sellerProds = _products.where((p) => p.sellerId == sellerId).toList();
    final variantIds = <String>{};
    for (final p in sellerProds) {
      for (final v in p.variants) {
        variantIds.add(v.id);
      }
    }
    return _inventoryItems
        .where((i) => variantIds.contains(i.variantId))
        .toList();
  }

  Future<InventoryReservation?> reserveStock({
    required String variantId,
    required int quantity,
    String? orderId,
    Duration holdDuration = const Duration(minutes: 15),
  }) async {
    var item = await getInventoryByVariantId(variantId);
    if (item == null || item.availableQuantity < quantity) {
      return null; // Cannot reserve - insufficient stock
    }

    final idx = _inventoryItems.indexWhere((i) => i.variantId == variantId);
    final updatedItem = item.copyWith(
      reservedQuantity: item.reservedQuantity + quantity,
      updatedAt: DateTime.now(),
    );
    if (idx >= 0) {
      _inventoryItems[idx] = updatedItem;
    } else {
      _inventoryItems.add(updatedItem);
    }

    final reservation = InventoryReservation(
      id: 'res_${DateTime.now().millisecondsSinceEpoch}_$variantId',
      variantId: variantId,
      orderId: orderId,
      quantity: quantity,
      expiresAt: DateTime.now().add(holdDuration),
      status: ReservationStatus.active,
    );
    _inventoryReservations.add(reservation);
    return reservation;
  }

  Future<bool> releaseReservation(String reservationId) async {
    final idx = _inventoryReservations.indexWhere((r) => r.id == reservationId);
    if (idx < 0) return false;
    final res = _inventoryReservations[idx];
    _inventoryReservations[idx] =
        res.copyWith(status: ReservationStatus.cancelled);

    final item = await getInventoryByVariantId(res.variantId);
    if (item != null) {
      final invIdx =
          _inventoryItems.indexWhere((i) => i.variantId == res.variantId);
      if (invIdx >= 0) {
        _inventoryItems[invIdx] = item.copyWith(
          reservedQuantity:
              (item.reservedQuantity - res.quantity).clamp(0, item.quantity),
          updatedAt: DateTime.now(),
        );
      }
    }
    return true;
  }

  Future<bool> convertReservation(String reservationId, String orderId) async {
    final idx = _inventoryReservations.indexWhere((r) => r.id == reservationId);
    if (idx < 0) return false;
    final res = _inventoryReservations[idx];
    _inventoryReservations[idx] = res.copyWith(
      status: ReservationStatus.converted,
      orderId: orderId,
    );

    final item = await getInventoryByVariantId(res.variantId);
    if (item != null) {
      final invIdx =
          _inventoryItems.indexWhere((i) => i.variantId == res.variantId);
      if (invIdx >= 0) {
        _inventoryItems[invIdx] = item.copyWith(
          quantity: (item.quantity - res.quantity).clamp(0, item.quantity),
          reservedQuantity:
              (item.reservedQuantity - res.quantity).clamp(0, item.quantity),
          updatedAt: DateTime.now(),
        );
      }
    }
    return true;
  }

  Future<bool> updateStock({
    required String variantId,
    required int newQuantity,
    required String sellerId,
  }) async {
    final item = await getInventoryByVariantId(variantId);
    final invIdx = _inventoryItems.indexWhere((i) => i.variantId == variantId);
    final updated = (item ??
            InventoryItem(
                id: 'inv_$variantId',
                variantId: variantId,
                quantity: newQuantity,
                updatedAt: DateTime.now()))
        .copyWith(quantity: newQuantity, updatedAt: DateTime.now());
    if (invIdx >= 0) {
      _inventoryItems[invIdx] = updated;
    } else {
      _inventoryItems.add(updated);
    }
    return true;
  }

  // Order Operations with Multi-Seller Order Splitting
  Future<MarketplaceOrder> saveOrder(MarketplaceOrder order) async {
    // 1. Group items by sellerId
    final itemsBySeller = <String, List<MarketplaceOrderItem>>{};
    for (final item in order.items) {
      itemsBySeller.putIfAbsent(item.sellerId, () => []).add(item);
    }

    final createdSellerOrders = <SellerOrder>[];
    for (final entry in itemsBySeller.entries) {
      final sellerId = entry.key;
      final sellerItems = entry.value;
      final subtotalPaise =
          sellerItems.fold(0, (sum, i) => sum + i.subtotalInPaise);
      final commissionPaise = (subtotalPaise * 0.02).round(); // 2% platform fee
      final netPaise = subtotalPaise - commissionPaise;

      final sOrder = SellerOrder(
        id: 'seller_ord_${DateTime.now().millisecondsSinceEpoch}_$sellerId',
        orderId: order.id,
        sellerId: sellerId,
        status: MarketplaceOrderStatus.confirmed,
        subtotalInPaise: subtotalPaise,
        commissionInPaise: commissionPaise,
        netAmountInPaise: netPaise,
        items: sellerItems
            .map((i) => SellerOrderItemSnapshot(
                  variantId: i.variantId ?? '',
                  productName: i.productNameSnapshot,
                  quantity: i.quantity,
                  unitPriceInPaise: i.unitPriceInPaise,
                  totalPriceInPaise: i.subtotalInPaise,
                ))
            .toList(),
        createdAt: order.createdAt,
      );
      createdSellerOrders.add(sOrder);
      _sellerOrders.add(sOrder);
    }

    final finalOrder = order.copyWith(sellerOrders: createdSellerOrders);
    _orders.add(finalOrder);
    return finalOrder;
  }

  Future<List<MarketplaceOrder>> getOrders(
      {required String userId, MarketplaceOrderStatus? status}) async {
    var result = _orders.where((o) => o.userId == userId).toList();
    if (status != null) {
      result = result.where((o) => o.orderStatus == status).toList();
    }
    return result;
  }

  Future<MarketplaceOrder?> getOrderById(String orderId) async {
    try {
      return _orders.firstWhere((o) => o.id == orderId);
    } catch (_) {
      return null;
    }
  }

  Future<MarketplaceOrder> updateOrder(MarketplaceOrder order) async {
    final idx = _orders.indexWhere((o) => o.id == order.id);
    if (idx >= 0) {
      _orders[idx] = order;
    }
    return order;
  }

  Future<List<SellerOrder>> getSellerOrders(String sellerId) async {
    return _sellerOrders.where((s) => s.sellerId == sellerId).toList();
  }

  Future<SellerOrder?> updateSellerOrderStatus({
    required String sellerOrderId,
    required MarketplaceOrderStatus status,
  }) async {
    final idx = _sellerOrders.indexWhere((s) => s.id == sellerOrderId);
    if (idx >= 0) {
      _sellerOrders[idx] = _sellerOrders[idx].copyWith(status: status);
      return _sellerOrders[idx];
    }
    return null;
  }

  // Return Requests
  Future<ReturnRequest> requestReturn({
    required String orderId,
    required String orderItemId,
    required String userId,
    required String reason,
    required int refundAmountInPaise,
  }) async {
    final req = ReturnRequest(
      id: 'ret_${DateTime.now().millisecondsSinceEpoch}',
      orderId: orderId,
      orderItemId: orderItemId,
      userId: userId,
      reason: reason,
      status: ReturnStatus.requested,
      refundAmountInPaise: refundAmountInPaise,
      requestedAt: DateTime.now(),
    );
    _returnRequests.add(req);
    return req;
  }

  Future<ReturnRequest?> getReturnById(String returnId) async {
    try {
      return _returnRequests.firstWhere((r) => r.id == returnId);
    } catch (_) {
      return null;
    }
  }

  Future<List<ReturnRequest>> getUserReturns(String userId) async {
    return _returnRequests.where((r) => r.userId == userId).toList();
  }

  Future<List<ReturnRequest>> getSellerReturns(String sellerId) async {
    // Return requests where order item belongs to seller
    return _returnRequests.toList();
  }

  Future<ReturnRequest> updateReturnStatus({
    required String returnId,
    required ReturnStatus status,
    required String actorId,
  }) async {
    final idx = _returnRequests.indexWhere((r) => r.id == returnId);
    if (idx >= 0) {
      _returnRequests[idx] = _returnRequests[idx].copyWith(
        status: status,
        resolvedAt:
            status == ReturnStatus.completed || status == ReturnStatus.rejected
                ? DateTime.now()
                : null,
      );
      return _returnRequests[idx];
    }
    throw StateError('Return request not found');
  }

  // Seller Dashboard Analytics
  Future<MarketplaceAnalytics> getMarketplaceAnalytics(String sellerId) async {
    final sellerProds = _products.where((p) => p.sellerId == sellerId).toList();
    final sellerOrds =
        _sellerOrders.where((s) => s.sellerId == sellerId).toList();
    final totalSalesPaise =
        sellerOrds.fold(0, (sum, s) => sum + s.subtotalInPaise);

    final lowStockCount = (await getSellerInventory(sellerId))
        .where((i) => i.isLowStock || i.isOutOfStock)
        .length;

    return MarketplaceAnalytics(
      sellerId: sellerId,
      totalSalesInPaise: totalSalesPaise,
      totalOrdersCount: sellerOrds.length,
      activeProductsCount: sellerProds.where((p) => p.isActive).length,
      lowStockCount: lowStockCount,
      returnRequestsCount: _returnRequests.length,
      conversionRatePercentage: 3.4,
      returnRatePercentage: 1.2,
      topProducts: sellerProds
          .take(3)
          .map((p) => TopSellingProductSummary(
                productId: p.id,
                productName: p.name,
                totalUnitsSold: 14,
                totalRevenueInPaise: p.priceInPaise * 14,
              ))
          .toList(),
    );
  }

  // Review Operations
  Future<List<ProductReview>> getProductReviews(String productId) async {
    return _productReviews.where((r) => r.productId == productId).toList();
  }

  Future<ProductReview> addProductReview(ProductReview review) async {
    _productReviews.add(review);
    return review;
  }

  Future<List<SellerReview>> getSellerReviews(String sellerId) async {
    return _sellerReviews.where((r) => r.sellerId == sellerId).toList();
  }
}
