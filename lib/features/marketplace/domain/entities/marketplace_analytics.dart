class TopSellingProductSummary {
  final String productId;
  final String productName;
  final int totalUnitsSold;
  final int totalRevenueInPaise;

  const TopSellingProductSummary({
    required this.productId,
    required this.productName,
    required this.totalUnitsSold,
    required this.totalRevenueInPaise,
  });

  double get totalRevenueInRupees => totalRevenueInPaise / 100.0;
}

class MarketplaceAnalytics {
  final String sellerId;
  final int totalSalesInPaise;
  final int totalOrdersCount;
  final int activeProductsCount;
  final int lowStockCount;
  final int returnRequestsCount;
  final double conversionRatePercentage;
  final double returnRatePercentage;
  final List<TopSellingProductSummary> topProducts;

  const MarketplaceAnalytics({
    required this.sellerId,
    required this.totalSalesInPaise,
    required this.totalOrdersCount,
    required this.activeProductsCount,
    required this.lowStockCount,
    required this.returnRequestsCount,
    required this.conversionRatePercentage,
    required this.returnRatePercentage,
    required this.topProducts,
  });

  double get totalSalesInRupees => totalSalesInPaise / 100.0;
}
