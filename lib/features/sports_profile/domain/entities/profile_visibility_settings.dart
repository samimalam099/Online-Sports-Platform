enum VisibilityLevel {
  public,
  friendsOnly,
  private;

  String get displayName {
    switch (this) {
      case VisibilityLevel.public:
        return 'Public (Visible to all users)';
      case VisibilityLevel.friendsOnly:
        return 'Teammates & Friends Only';
      case VisibilityLevel.private:
        return 'Private (Only me)';
    }
  }
}

class ProfileVisibilitySettings {
  final VisibilityLevel profileVisibility;
  final bool sportsVisibility;
  final bool achievementsVisibility;
  final bool activityVisibility;
  final bool locationVisibility;

  const ProfileVisibilitySettings({
    this.profileVisibility = VisibilityLevel.public,
    this.sportsVisibility = true,
    this.achievementsVisibility = true,
    this.activityVisibility = false,
    this.locationVisibility = false,
  });

  ProfileVisibilitySettings copyWith({
    VisibilityLevel? profileVisibility,
    bool? sportsVisibility,
    bool? achievementsVisibility,
    bool? activityVisibility,
    bool? locationVisibility,
  }) {
    return ProfileVisibilitySettings(
      profileVisibility: profileVisibility ?? this.profileVisibility,
      sportsVisibility: sportsVisibility ?? this.sportsVisibility,
      achievementsVisibility:
          achievementsVisibility ?? this.achievementsVisibility,
      activityVisibility: activityVisibility ?? this.activityVisibility,
      locationVisibility: locationVisibility ?? this.locationVisibility,
    );
  }
}
