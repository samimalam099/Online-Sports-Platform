enum LocationPreferenceMode {
  currentLocation,
  selectedCity,
  customRadius;
}

class LocationPreference {
  final LocationPreferenceMode mode;
  final String? cityName;
  final double radiusKm;

  const LocationPreference({
    this.mode = LocationPreferenceMode.customRadius,
    this.cityName = 'Bengaluru',
    this.radiusKm = 10.0,
  });

  String get displayLabel {
    switch (mode) {
      case LocationPreferenceMode.currentLocation:
        return 'Near Current Location (${radiusKm.toInt()} km)';
      case LocationPreferenceMode.selectedCity:
        return '$cityName City Region';
      case LocationPreferenceMode.customRadius:
        return 'Within ${radiusKm.toInt()} km radius';
    }
  }
}
