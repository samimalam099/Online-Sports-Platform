enum AcademySortOption {
  recommended,
  nearest,
  highestRated,
  lowestPrice,
  highestPrice,
  mostPopular,
}

extension AcademySortOptionX on AcademySortOption {
  String get displayName {
    switch (this) {
      case AcademySortOption.recommended:
        return 'Recommended';
      case AcademySortOption.nearest:
        return 'Nearest First';
      case AcademySortOption.highestRated:
        return 'Highest Rated';
      case AcademySortOption.lowestPrice:
        return 'Lowest Price';
      case AcademySortOption.highestPrice:
        return 'Highest Price';
      case AcademySortOption.mostPopular:
        return 'Most Popular';
    }
  }
}
