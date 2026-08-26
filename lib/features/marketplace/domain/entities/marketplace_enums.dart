enum StockStatus {
  inStock,
  lowStock,
  outOfStock,
  unavailable,
}

enum ProductStatus {
  draft,
  active,
  inactive,
  outOfStock,
  rejected,
}

enum VariantStatus {
  active,
  inactive,
  outOfStock,
}

enum ReservationStatus {
  active,
  converted,
  expired,
  cancelled,
}

enum DiscountType {
  percentage,
  fixed,
}

enum ShipmentStatus {
  pending,
  packed,
  shipped,
  inTransit,
  outForDelivery,
  delivered,
  returned,
}

enum ReturnStatus {
  requested,
  approved,
  rejected,
  received,
  completed,
}

enum ReviewStatus {
  pending,
  published,
  rejected,
}

enum SellerVerificationStatus {
  unverified,
  pending,
  verified,
  rejected,
}

enum ProductModerationStatus {
  pending,
  approved,
  rejected,
}

enum ProductSortOption {
  recommended,
  priceLowToHigh,
  priceHighToLow,
  highestRated,
  newest,
  mostPopular,
  biggestDiscount,
}

enum MarketplaceOrderStatus {
  pending,
  paymentPending,
  confirmed,
  processing,
  shipped,
  delivered,
  cancelled,
  returned,
  refunded,
  failed,
}

enum MarketplacePaymentStatus {
  pending,
  paid,
  refunded,
  failed,
}
