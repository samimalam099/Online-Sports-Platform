import '../../../academies/domain/entities/operating_hours.dart';
import 'ground_enums.dart';

class SportsVenue {
  final String id;
  final String name;
  final String description;
  final String
      facilityType; // e.g. "Sports Arena", "Cricket Ground", "Court Complex", "Stadium"
  final bool isVerified;
  final String coverImage;
  final List<String> gallery;
  final String address;
  final String city;
  final String state;
  final String country;
  final double latitude;
  final double longitude;
  final List<String> sports; // e.g. ['badminton', 'tennis', 'cricket']
  final List<String>
      facilities; // e.g. ['Parking', 'Changing Room', 'Floodlights']
  final double rating;
  final int reviewCount;
  final OperatingHours operatingHours;
  final String contactPhone;
  final String contactEmail;
  final List<String> rules;
  final int startingPriceInPaise;
  final IndoorOutdoorType indoorOutdoor;
  final String? ownerId;
  final String verificationStatus; // PENDING_VERIFICATION, VERIFIED, REJECTED, SUSPENDED
  final String? rejectionReason;
  final String? suspensionReason;
  final int? weekendPriceInPaise;
  final int? peakHourPriceInPaise;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SportsVenue({
    required this.id,
    required this.name,
    required this.description,
    required this.facilityType,
    required this.isVerified,
    this.verificationStatus = 'VERIFIED',
    this.ownerId,
    this.rejectionReason,
    this.suspensionReason,
    required this.coverImage,
    required this.gallery,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.sports,
    required this.facilities,
    required this.rating,
    required this.reviewCount,
    required this.operatingHours,
    required this.contactPhone,
    required this.contactEmail,
    required this.rules,
    required this.startingPriceInPaise,
    this.weekendPriceInPaise,
    this.peakHourPriceInPaise,
    required this.indoorOutdoor,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isAvailable => verificationStatus == 'VERIFIED' && isVerified;

  /// Short display location suitable for listing cards: e.g. "Tonk Road, Jaipur" or "Jaipur (303012)"
  String get shortLocation {
    final cleanAddr = address.replaceAll(RegExp(r'^[\s,]+|[\s,]+$'), '').trim();
    final cleanCity = city.replaceAll(RegExp(r'^[\s,]+|[\s,]+$'), '').trim();

    if (cleanAddr.isNotEmpty) {
      final isOnlyPincode = RegExp(r'^\d{5,6}$').hasMatch(cleanAddr);
      if (isOnlyPincode) {
        return cleanCity.isNotEmpty ? '$cleanCity ($cleanAddr)' : cleanAddr;
      }
      if (cleanCity.isNotEmpty && !cleanAddr.toLowerCase().contains(cleanCity.toLowerCase())) {
        return '$cleanAddr, $cleanCity';
      }
      return cleanAddr;
    }

    if (cleanCity.isNotEmpty) {
      return cleanCity;
    }

    final cleanState = state.replaceAll(RegExp(r'^[\s,]+|[\s,]+$'), '').trim();
    return cleanState.isNotEmpty ? cleanState : 'Location unavailable';
  }

  /// Full clean address for detail views
  String get formattedAddress {
    final cleanAddr = address.replaceAll(RegExp(r'^[\s,]+|[\s,]+$'), '').trim();
    final cleanCity = city.replaceAll(RegExp(r'^[\s,]+|[\s,]+$'), '').trim();
    final cleanState = state.replaceAll(RegExp(r'^[\s,]+|[\s,]+$'), '').trim();

    if (cleanAddr.isNotEmpty) {
      final isOnlyPincode = RegExp(r'^\d{5,6}$').hasMatch(cleanAddr);
      if (isOnlyPincode) {
        if (cleanCity.isNotEmpty) {
          return cleanState.isNotEmpty && !cleanCity.toLowerCase().contains(cleanState.toLowerCase())
              ? '$cleanCity ($cleanAddr), $cleanState'
              : '$cleanCity ($cleanAddr)';
        }
        return cleanAddr;
      }

      final parts = <String>[cleanAddr];
      if (cleanCity.isNotEmpty && !cleanAddr.toLowerCase().contains(cleanCity.toLowerCase())) {
        parts.add(cleanCity);
      }
      if (cleanState.isNotEmpty && !parts.join(', ').toLowerCase().contains(cleanState.toLowerCase())) {
        parts.add(cleanState);
      }
      return parts.join(', ');
    }

    if (cleanCity.isNotEmpty) {
      if (cleanState.isNotEmpty && !cleanCity.toLowerCase().contains(cleanState.toLowerCase())) {
        return '$cleanCity, $cleanState';
      }
      return cleanCity;
    }

    if (cleanState.isNotEmpty) {
      return cleanState;
    }

    return 'Location unavailable';
  }

  /// Friendly display name for ground category: Leather Cricket Ground, Tennis Cricket Ground, Kabaddi Ground, Box Cricket Turf, etc.
  String get groundTypeDisplayName {
    final type = facilityType.toUpperCase();
    final nameLower = name.toLowerCase();
    if (type.contains('KHO_KHO') || type.contains('KHOKHO') || nameLower.contains('kho-kho') || nameLower.contains('kho kho') || sports.any((s) => s.toLowerCase().contains('kho'))) {
      return 'Kho-Kho Ground';
    }
    if (type.contains('KABADDI') || nameLower.contains('kabaddi') || sports.any((s) => s.toLowerCase() == 'kabaddi')) {
      return 'Kabaddi Ground';
    }
    if (type.contains('TENNIS_CRICKET') || nameLower.contains('tennis cricket')) {
      return 'Tennis Cricket Ground';
    }
    if (type.contains('LEATHER') || nameLower.contains('leather') || type == 'STADIUM' || type == 'CRICKET_GROUND') {
      return 'Leather Cricket Ground';
    }
    if (type.contains('BOX') || nameLower.contains('box')) {
      return 'Box Cricket Turf';
    }
    if (type.contains('TENNIS') || nameLower.contains('tennis') || sports.any((s) => s.toLowerCase() == 'tennis')) {
      return 'Tennis Court';
    }
    if (type.contains('FOOTBALL') || type.contains('FUTSAL') || sports.any((s) => s.toLowerCase() == 'football')) {
      return 'Football Turf';
    }
    if (type.contains('BADMINTON') || sports.any((s) => s.toLowerCase() == 'badminton')) {
      return 'Badminton Court';
    }
    if (type.contains('BASKETBALL') || sports.any((s) => s.toLowerCase() == 'basketball')) {
      return 'Basketball Court';
    }
    if (type.contains('VOLLEYBALL') || sports.any((s) => s.toLowerCase() == 'volleyball')) {
      return 'Volleyball Court';
    }
    if (type.contains('SWIMMING') || sports.any((s) => s.toLowerCase() == 'swimming')) {
      return 'Swimming Pool';
    }
    return facilityType.isNotEmpty ? facilityType : 'Sports Ground';
  }

  /// Icon emoji for the ground type
  String get groundTypeIcon {
    final display = groundTypeDisplayName;
    if (display == 'Kho-Kho Ground') return '🏃';
    if (display == 'Kabaddi Ground') return '🤼';
    if (display == 'Tennis Cricket Ground') return '🎾';
    if (display == 'Leather Cricket Ground') return '🏏';
    if (display == 'Box Cricket Turf') return '🥅';
    if (display == 'Tennis Court') return '🎾';
    if (display == 'Football Turf') return '⚽';
    if (display == 'Badminton Court') return '🏸';
    if (display == 'Basketball Court') return '🏀';
    if (display == 'Volleyball Court') return '🏐';
    if (display == 'Swimming Pool') return '🏊';
    return '🏟️';
  }

  /// Clean booking hours text
  String get bookingHoursText {
    final open = operatingHours.openingTime.trim();
    final close = operatingHours.closingTime.trim();
    if (open.isEmpty && close.isEmpty) return 'Open 24 Hours';
    return '$open – $close';
  }

  bool get isIndoor => indoorOutdoor == IndoorOutdoorType.indoor;
  bool get isOutdoor => indoorOutdoor == IndoorOutdoorType.outdoor;
  String get environmentName => indoorOutdoor.displayName;

  /// Ground Area & Dimensions display text
  String get groundAreaText {
    final desc = description;
    final customMatch = RegExp(
      r'^Playing Area:\s*(.+)$',
      multiLine: true,
      caseSensitive: false,
    ).firstMatch(desc);
    if (customMatch != null && customMatch.group(1)!.trim().isNotEmpty) {
      return customMatch.group(1)!.trim();
    }
    final match = RegExp(r'(\d+[\d,]*\s*(?:sq\.?\s*ft|sqft|square\s*feet|sq\.?\s*m|meters|ft\s*x\s*\d+\s*ft))', caseSensitive: false).firstMatch(desc);
    if (match != null) {
      return match.group(1)!;
    }

    final display = groundTypeDisplayName;
    if (display.contains('Leather Cricket')) return '140,000 sq. ft. (65m boundary radius)';
    if (display.contains('Tennis Cricket')) return '45,000 sq. ft. (40m boundary radius)';
    if (display.contains('Box Cricket')) return '6,400 sq. ft. (80ft x 80ft cage)';
    if (display.contains('Football')) return '54,000 sq. ft. (100m x 50m full turf)';
    if (display.contains('Tennis Court')) return '7,200 sq. ft. (120ft x 60ft regulation)';
    if (display.contains('Badminton')) return '1,800 sq. ft. (44ft x 20ft indoor court)';
    if (display.contains('Basketball')) return '4,700 sq. ft. (94ft x 50ft FIBA court)';
    if (display.contains('Kabaddi')) return '1,400 sq. ft. (13m x 10m mat)';
    if (display.contains('Kho-Kho')) return '4,650 sq. ft. (27m x 16m standard field)';
    return '12,500 sq. ft. Total Playing Area';
  }
}
