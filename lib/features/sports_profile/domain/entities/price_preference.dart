enum PricePreference {
  budget,
  moderate,
  premium,
  noPreference;

  String get displayName {
    switch (this) {
      case PricePreference.budget:
        return 'Budget Friendly (Value options)';
      case PricePreference.moderate:
        return 'Moderate (Standard pricing)';
      case PricePreference.premium:
        return 'Premium (High-end facilities & top coaches)';
      case PricePreference.noPreference:
        return 'No Preference';
    }
  }
}
