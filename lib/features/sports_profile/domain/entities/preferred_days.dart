enum PreferredDay {
  monday,
  tuesday,
  wednesday,
  thursday,
  friday,
  saturday,
  sunday;

  String get displayName {
    switch (this) {
      case PreferredDay.monday:
        return 'Monday';
      case PreferredDay.tuesday:
        return 'Tuesday';
      case PreferredDay.wednesday:
        return 'Wednesday';
      case PreferredDay.thursday:
        return 'Thursday';
      case PreferredDay.friday:
        return 'Friday';
      case PreferredDay.saturday:
        return 'Saturday';
      case PreferredDay.sunday:
        return 'Sunday';
    }
  }

  bool get isWeekend =>
      this == PreferredDay.saturday || this == PreferredDay.sunday;
}
