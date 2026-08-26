enum PlaceType {
  all,
  academy,
  ground,
  coach,
}

extension PlaceTypeX on PlaceType {
  String get value {
    switch (this) {
      case PlaceType.all:
        return 'ALL';
      case PlaceType.academy:
        return 'ACADEMY';
      case PlaceType.ground:
        return 'GROUND';
      case PlaceType.coach:
        return 'COACH';
    }
  }

  String get displayName {
    switch (this) {
      case PlaceType.all:
        return 'All Facilities';
      case PlaceType.academy:
        return 'Academies';
      case PlaceType.ground:
        return 'Grounds & Courts';
      case PlaceType.coach:
        return 'Coaches';
    }
  }

  static PlaceType fromString(String val) {
    switch (val.toUpperCase()) {
      case 'ACADEMY':
        return PlaceType.academy;
      case 'GROUND':
        return PlaceType.ground;
      case 'COACH':
        return PlaceType.coach;
      default:
        return PlaceType.all;
    }
  }
}
