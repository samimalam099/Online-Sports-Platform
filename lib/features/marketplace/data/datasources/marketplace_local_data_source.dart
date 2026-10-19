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
    _categories.addAll([
      const MarketplaceCategory(
        id: 'cat_cricket',
        name: 'Cricket Gear',
        slug: 'cricket-gear',
        iconName: 'sports_cricket_rounded',
        sportId: 'cricket',
      ),
      const MarketplaceCategory(
        id: 'cat_football',
        name: 'Football Gear',
        slug: 'football-gear',
        iconName: 'sports_soccer_rounded',
        sportId: 'football',
      ),
      const MarketplaceCategory(
        id: 'cat_badminton',
        name: 'Badminton Gear',
        slug: 'badminton-gear',
        iconName: 'sports_tennis_rounded',
        sportId: 'badminton',
      ),
      const MarketplaceCategory(
        id: 'cat_tennis',
        name: 'Tennis Gear',
        slug: 'tennis-gear',
        iconName: 'sports_tennis_rounded',
        sportId: 'tennis',
      ),
      const MarketplaceCategory(
        id: 'cat_basketball',
        name: 'Basketball Gear',
        slug: 'basketball-gear',
        iconName: 'sports_basketball_rounded',
        sportId: 'basketball',
      ),
      const MarketplaceCategory(
        id: 'cat_volleyball',
        name: 'Volleyball Gear',
        slug: 'volleyball-gear',
        iconName: 'sports_volleyball_rounded',
        sportId: 'volleyball',
      ),
      const MarketplaceCategory(
        id: 'cat_pickleball',
        name: 'Pickleball Gear',
        slug: 'pickleball-gear',
        iconName: 'sports_tennis_rounded',
        sportId: 'pickleball',
      ),
      const MarketplaceCategory(
        id: 'cat_table_tennis',
        name: 'Table Tennis',
        slug: 'table-tennis',
        iconName: 'sports_kabaddi_rounded',
        sportId: 'table_tennis',
      ),
      const MarketplaceCategory(
        id: 'cat_swimming',
        name: 'Swim Gear',
        slug: 'swim-gear',
        iconName: 'pool_rounded',
        sportId: 'swimming',
      ),
      const MarketplaceCategory(
        id: 'cat_athletics',
        name: 'Athletics & Track',
        slug: 'athletics-track',
        iconName: 'directions_run_rounded',
        sportId: 'athletics',
      ),
      const MarketplaceCategory(
        id: 'cat_squash',
        name: 'Squash Gear',
        slug: 'squash-gear',
        iconName: 'sports_handball_rounded',
        sportId: 'squash',
      ),
      const MarketplaceCategory(
        id: 'cat_hockey',
        name: 'Field Hockey',
        slug: 'field-hockey',
        iconName: 'sports_hockey_rounded',
        sportId: 'hockey',
      ),
      const MarketplaceCategory(
        id: 'cat_chess',
        name: 'Chess & Board',
        slug: 'chess-board',
        iconName: 'extension_rounded',
        sportId: 'chess',
      ),
      const MarketplaceCategory(
        id: 'cat_fitness',
        name: 'Gym & Fitness',
        slug: 'gym-fitness',
        iconName: 'fitness_center_rounded',
        sportId: 'fitness',
      ),
      const MarketplaceCategory(
        id: 'cat_combat',
        name: 'Combat & Boxing',
        slug: 'combat-boxing',
        iconName: 'sports_mma_rounded',
        sportId: 'combat',
      ),
    ]);

    final now = DateTime.now();

    _products.addAll([
      // Cricket
      Product(
        id: 'prod_cricket_1',
        sellerId: 'seller_1',
        categoryId: 'cat_cricket',
        sportId: 'cricket',
        name: 'SG Sierra 350 English Willow Bat',
        slug: 'sg-sierra-350-english-willow-bat',
        description: 'Premium grade English Willow bat with large sweet spot and ergonomic handle for professional performance.',
        brand: 'SG',
        images: const [
          ProductImage(
            id: 'img_c1',
            productId: 'prod_cricket_1',
            url: 'https://images.unsplash.com/photo-1531415074968-036ba1b575da?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 449900,
        compareAtPriceInPaise: 599900,
        rating: 4.8,
        reviewCount: 124,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_cricket_2',
        sellerId: 'seller_1',
        categoryId: 'cat_cricket',
        sportId: 'cricket',
        name: 'Kookaburra Turf Leather Balls (Pack of 6)',
        slug: 'kookaburra-turf-leather-balls',
        description: 'Official test match quality red leather cricket balls for match and practice play.',
        brand: 'Kookaburra',
        images: const [
          ProductImage(
            id: 'img_c2',
            productId: 'prod_cricket_2',
            url: 'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 189900,
        compareAtPriceInPaise: 249900,
        rating: 4.7,
        reviewCount: 85,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_cricket_3',
        sellerId: 'seller_1',
        categoryId: 'cat_cricket',
        sportId: 'cricket',
        name: 'Shrey Star Steel Visor Cricket Helmet',
        slug: 'shrey-star-steel-visor-cricket-helmet',
        description: 'Lightweight high-impact protection helmet with adjustable chin strap and breathable airflow.',
        brand: 'Shrey',
        images: const [
          ProductImage(
            id: 'img_c3',
            productId: 'prod_cricket_3',
            url: 'https://images.unsplash.com/photo-1587280501635-68a0e82cd5ff?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 219900,
        compareAtPriceInPaise: 279900,
        rating: 4.9,
        reviewCount: 94,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now,
      ),

      // Football
      Product(
        id: 'prod_football_1',
        sellerId: 'seller_2',
        categoryId: 'cat_football',
        sportId: 'football',
        name: 'Nike Flight FIFA Match Football Size 5',
        slug: 'nike-flight-fifa-match-football',
        description: 'Aerowsculpt micro-textured ball engineered for accurate flight trajectory and durable outer shell.',
        brand: 'Nike',
        images: const [
          ProductImage(
            id: 'img_f1',
            productId: 'prod_football_1',
            url: 'https://images.unsplash.com/photo-1614632537197-38a17061c2bd?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 279900,
        compareAtPriceInPaise: 349900,
        rating: 4.9,
        reviewCount: 210,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_football_2',
        sellerId: 'seller_2',
        categoryId: 'cat_football',
        sportId: 'football',
        name: 'Adidas Predator Turf Cleats Shoes',
        slug: 'adidas-predator-turf-cleats',
        description: 'High performance artificial turf shoes with Demonskin grip control upper and rubber stud outsole.',
        brand: 'Adidas',
        images: const [
          ProductImage(
            id: 'img_f2',
            productId: 'prod_football_2',
            url: 'https://images.unsplash.com/photo-1511886929837-354d827aae26?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 399900,
        compareAtPriceInPaise: 499900,
        rating: 4.8,
        reviewCount: 145,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now,
      ),

      // Badminton
      Product(
        id: 'prod_badminton_1',
        sellerId: 'seller_3',
        categoryId: 'cat_badminton',
        sportId: 'badminton',
        name: 'Yonex Astrox 99 Play Carbon Racket',
        slug: 'yonex-astrox-99-play',
        description: 'Head-heavy power racket built for explosive smashes and quick reaction speed on court.',
        brand: 'Yonex',
        images: const [
          ProductImage(
            id: 'img_b1',
            productId: 'prod_badminton_1',
            url: 'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 329900,
        compareAtPriceInPaise: 420000,
        rating: 4.9,
        reviewCount: 310,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_badminton_2',
        sellerId: 'seller_3',
        categoryId: 'cat_badminton',
        sportId: 'badminton',
        name: 'Yonex AS-20 Goose Feather Shuttlecocks (12 Pack)',
        slug: 'yonex-as-20-goose-feather-shuttles',
        description: 'Tournament grade genuine goose feather shuttles designed for stable flight and durability.',
        brand: 'Yonex',
        images: const [
          ProductImage(
            id: 'img_b2',
            productId: 'prod_badminton_2',
            url: 'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 135000,
        compareAtPriceInPaise: 169900,
        rating: 4.8,
        reviewCount: 180,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 6)),
        updatedAt: now,
      ),

      // Tennis
      Product(
        id: 'prod_tennis_1',
        sellerId: 'seller_3',
        categoryId: 'cat_tennis',
        sportId: 'tennis',
        name: 'Wilson Pro Staff 97 v14 Tennis Racket',
        slug: 'wilson-pro-staff-97-v14',
        description: 'Precision and feel control tennis racket used by tour professionals.',
        brand: 'Wilson',
        images: const [
          ProductImage(
            id: 'img_t1',
            productId: 'prod_tennis_1',
            url: 'https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 899900,
        compareAtPriceInPaise: 1199900,
        rating: 4.9,
        reviewCount: 88,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 9)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_tennis_2',
        sellerId: 'seller_3',
        categoryId: 'cat_tennis',
        sportId: 'tennis',
        name: 'Head Tour Extra Duty Tennis Balls (Can of 3)',
        slug: 'head-tour-extra-duty-balls',
        description: 'Pressurized premium felt tennis balls for hard courts and clay surfaces.',
        brand: 'Head',
        images: const [
          ProductImage(
            id: 'img_t2',
            productId: 'prod_tennis_2',
            url: 'https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 49900,
        compareAtPriceInPaise: 65000,
        rating: 4.8,
        reviewCount: 230,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 14)),
        updatedAt: now,
      ),

      // Basketball
      Product(
        id: 'prod_basketball_1',
        sellerId: 'seller_2',
        categoryId: 'cat_basketball',
        sportId: 'basketball',
        name: 'Molten BG4500 FIBA Leather Basketball',
        slug: 'molten-bg4500-fiba-leather-basketball',
        description: 'Official FIBA 12-panel composite leather match ball for indoor court tournament play.',
        brand: 'Molten',
        images: const [
          ProductImage(
            id: 'img_bb1',
            productId: 'prod_basketball_1',
            url: 'https://images.unsplash.com/photo-1546519638-68e109498ffc?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 289900,
        compareAtPriceInPaise: 350000,
        rating: 4.8,
        reviewCount: 160,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now,
      ),

      // Volleyball
      Product(
        id: 'prod_volleyball_1',
        sellerId: 'seller_2',
        categoryId: 'cat_volleyball',
        sportId: 'volleyball',
        name: 'Mikasa V200W Official FIVB Match Volleyball',
        slug: 'mikasa-v200w-official-fivb-volleyball',
        description: 'Aerodynamic 18-panel dimpled surface volleyball with soft micro-fiber grip.',
        brand: 'Mikasa',
        images: const [
          ProductImage(
            id: 'img_v1',
            productId: 'prod_volleyball_1',
            url: 'https://images.unsplash.com/photo-1612872087720-bb876e2e67d1?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 319900,
        compareAtPriceInPaise: 399900,
        rating: 4.9,
        reviewCount: 105,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 11)),
        updatedAt: now,
      ),

      // Pickleball
      Product(
        id: 'prod_pickleball_1',
        sellerId: 'seller_3',
        categoryId: 'cat_pickleball',
        sportId: 'pickleball',
        name: 'JOOLA Ben Johns Hyperion Carbon Paddle',
        slug: 'joola-ben-johns-hyperion-paddle',
        description: 'Carbon friction surface pickleball paddle with reactive honeycomb core for ultimate spin.',
        brand: 'JOOLA',
        images: const [
          ProductImage(
            id: 'img_pb1',
            productId: 'prod_pickleball_1',
            url: 'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 649900,
        compareAtPriceInPaise: 799900,
        rating: 4.9,
        reviewCount: 72,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now,
      ),

      // Table Tennis
      Product(
        id: 'prod_tt_1',
        sellerId: 'seller_3',
        categoryId: 'cat_table_tennis',
        sportId: 'table_tennis',
        name: 'Stiga 5-Star Pro Carbon Ping Pong Racket',
        slug: 'stiga-5-star-pro-carbon-racket',
        description: 'ITF approved rubber 5-star pro racket with integrated carbon technology for max speed.',
        brand: 'Stiga',
        images: const [
          ProductImage(
            id: 'img_tt1',
            productId: 'prod_tt_1',
            url: 'https://images.unsplash.com/photo-1511067007398-7e4b90cfa4bc?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 279900,
        compareAtPriceInPaise: 349900,
        rating: 4.7,
        reviewCount: 88,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 7)),
        updatedAt: now,
      ),

      // Swimming
      Product(
        id: 'prod_swim_1',
        sellerId: 'seller_2',
        categoryId: 'cat_swimming',
        sportId: 'swimming',
        name: 'Speedo Fastskin Mirror Anti-Fog Goggles',
        slug: 'speedo-fastskin-mirror-goggles',
        description: 'Hydrodynamic anti-fog competition swim goggles with UV protection lens.',
        brand: 'Speedo',
        images: const [
          ProductImage(
            id: 'img_sw1',
            productId: 'prod_swim_1',
            url: 'https://images.unsplash.com/photo-1530549387789-4c1017266635?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 189900,
        compareAtPriceInPaise: 239900,
        rating: 4.8,
        reviewCount: 130,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now,
      ),

      // Athletics
      Product(
        id: 'prod_athletics_1',
        sellerId: 'seller_1',
        categoryId: 'cat_athletics',
        sportId: 'athletics',
        name: 'Nike ZoomX Vaporfly Next% 3 Carbon Shoes',
        slug: 'nike-zoomx-vaporfly-next-3',
        description: 'Elite marathon and sprint road racing shoes with responsive carbon Flyplate.',
        brand: 'Nike',
        images: const [
          ProductImage(
            id: 'img_ath1',
            productId: 'prod_athletics_1',
            url: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 1249900,
        compareAtPriceInPaise: 1499900,
        rating: 4.9,
        reviewCount: 84,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
      ),

      // Squash
      Product(
        id: 'prod_squash_1',
        sellerId: 'seller_3',
        categoryId: 'cat_squash',
        sportId: 'squash',
        name: 'Tecnifibre Carboflex 125 Airshaft Racket',
        slug: 'tecnifibre-carboflex-125-airshaft',
        description: 'Ultralight power squash racket featuring Airshaft geometry for accelerated swing speed.',
        brand: 'Tecnifibre',
        images: const [
          ProductImage(
            id: 'img_sq1',
            productId: 'prod_squash_1',
            url: 'https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 749900,
        compareAtPriceInPaise: 899900,
        rating: 4.9,
        reviewCount: 58,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 13)),
        updatedAt: now,
      ),

      // Hockey
      Product(
        id: 'prod_hockey_1',
        sellerId: 'seller_1',
        categoryId: 'cat_hockey',
        sportId: 'hockey',
        name: 'Grays GR8000 Composite Field Hockey Stick',
        slug: 'grays-gr8000-composite-field-hockey-stick',
        description: 'Graphene composite field hockey stick with low bow shape for 3D skill execution.',
        brand: 'Grays',
        images: const [
          ProductImage(
            id: 'img_hk1',
            productId: 'prod_hockey_1',
            url: 'https://images.unsplash.com/photo-1580748141549-71748dbe0bdc?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 629900,
        compareAtPriceInPaise: 749900,
        rating: 4.8,
        reviewCount: 38,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 16)),
        updatedAt: now,
      ),

      // Chess
      Product(
        id: 'prod_chess_1',
        sellerId: 'seller_1',
        categoryId: 'cat_chess',
        sportId: 'chess',
        name: 'DGT 2010 Official FIDE Digital Chess Clock',
        slug: 'dgt-2010-official-fide-digital-chess-clock',
        description: 'Official digital tournament chess timer endorsed by FIDE with delay and Fischer increment modes.',
        brand: 'DGT',
        images: const [
          ProductImage(
            id: 'img_ch1',
            productId: 'prod_chess_1',
            url: 'https://images.unsplash.com/photo-1529699211952-734e80c4d42b?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 349900,
        compareAtPriceInPaise: 419900,
        rating: 4.9,
        reviewCount: 82,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 9)),
        updatedAt: now,
      ),

      // Gym & Fitness
      Product(
        id: 'prod_fitness_1',
        sellerId: 'seller_2',
        categoryId: 'cat_fitness',
        sportId: 'fitness',
        name: 'Decathlon Corength 20kg Dumbbell Set',
        slug: 'decathlon-corength-20kg-dumbbell-set',
        description: 'Cast iron adjustable barbell & dumbbell weight plates set with heavy lock collars.',
        brand: 'Decathlon',
        images: const [
          ProductImage(
            id: 'img_fit1',
            productId: 'prod_fitness_1',
            url: 'https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 399900,
        compareAtPriceInPaise: 499900,
        rating: 4.8,
        reviewCount: 340,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now,
      ),

      // Combat Sports
      Product(
        id: 'prod_combat_1',
        sellerId: 'seller_2',
        categoryId: 'cat_combat',
        sportId: 'combat',
        name: 'Everlast Pro Style Leather Boxing Gloves 14oz',
        slug: 'everlast-pro-style-boxing-gloves',
        description: 'Dual collar wrist support leather boxing gloves with anti-microbial lining.',
        brand: 'Everlast',
        images: const [
          ProductImage(
            id: 'img_com1',
            productId: 'prod_combat_1',
            url: 'https://images.unsplash.com/photo-1549719386-74dfcbf7dbed?auto=format&fit=crop&w=600&q=80',
            sortOrder: 0,
          ),
        ],
        variants: const [],
        priceInPaise: 249900,
        compareAtPriceInPaise: 299900,
        rating: 4.8,
        reviewCount: 120,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: now.subtract(const Duration(days: 7)),
        updatedAt: now,
      ),
    ]);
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
