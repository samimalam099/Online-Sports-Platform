enum PreferredPlayingTime {
  morning,
  afternoon,
  evening,
  night;

  String get displayName {
    switch (this) {
      case PreferredPlayingTime.morning:
        return 'Morning (6 AM - 12 PM)';
      case PreferredPlayingTime.afternoon:
        return 'Afternoon (12 PM - 4 PM)';
      case PreferredPlayingTime.evening:
        return 'Evening (4 PM - 8 PM)';
      case PreferredPlayingTime.night:
        return 'Night (8 PM - 11 PM)';
    }
  }
}
