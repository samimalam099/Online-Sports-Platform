import '../../domain/entities/academy_batch.dart';
import '../../domain/entities/academy_entity.dart';
import '../../domain/entities/academy_review.dart';
import '../../domain/entities/facility.dart';
import '../../domain/entities/operating_hours.dart';
import '../../domain/entities/pricing_plan.dart';

class AcademyModel {
  final String id;
  final String name;
  final String description;
  final String coverImage;
  final List<String> gallery;
  final bool isVerified;
  final double rating;
  final int reviewCount;
  final String address;
  final String city;
  final String state;
  final String country;
  final double latitude;
  final double longitude;
  final List<String> sports;
  final List<Map<String, dynamic>> facilities;
  final List<String> coachNames;
  final List<Map<String, dynamic>> batches;
  final List<Map<String, dynamic>> pricingPlans;
  final List<Map<String, dynamic>> operatingHours;
  final List<Map<String, dynamic>> reviews;
  final String contactPhone;
  final String? contactEmail;
  final String? website;
  final int establishedYear;
  final double startingPrice;

  const AcademyModel({
    required this.id,
    required this.name,
    required this.description,
    required this.coverImage,
    required this.gallery,
    this.isVerified = true,
    required this.rating,
    required this.reviewCount,
    required this.address,
    required this.city,
    required this.state,
    this.country = 'India',
    required this.latitude,
    required this.longitude,
    required this.sports,
    required this.facilities,
    required this.coachNames,
    required this.batches,
    required this.pricingPlans,
    required this.operatingHours,
    required this.reviews,
    required this.contactPhone,
    this.contactEmail,
    this.website,
    required this.establishedYear,
    required this.startingPrice,
  });

  factory AcademyModel.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? json['academyName'] ?? 'Sports Academy').toString();
    final isVer = json['isVerified'] == true || json['verificationStatus'] == 'VERIFIED';
    final images = (json['images'] as List?)
            ?.map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];
    final rawCover = (json['coverImage'] ?? '').toString().trim();
    final rawLogo = (json['logoUrl'] ?? '').toString().trim();
    final cover = rawCover.isNotEmpty
        ? rawCover
        : (rawLogo.isNotEmpty
            ? rawLogo
            : (images.isNotEmpty
                ? images.first
                : 'https://images.unsplash.com/photo-1541534741688-6078c6bfb5c5?auto=format&fit=crop&w=800&q=80'));

    List<Map<String, dynamic>> facList = [];
    if (json['facilities'] is List) {
      for (final f in json['facilities'] as List) {
        if (f is Map) {
          facList.add(Map<String, dynamic>.from(f));
        } else {
          facList.add({'id': 'f_${f.toString().toLowerCase()}', 'name': f.toString(), 'iconName': 'sports', 'category': 'Facility'});
        }
      }
    }

    List<String> sportsList = [];
    if (json['sports'] is List) {
      for (final s in json['sports'] as List) {
        if (s is Map) {
          final sName = (s['sport']?['name'] ?? s['name'])?.toString();
          if (sName != null && sName.isNotEmpty) sportsList.add(sName);
        } else if (s != null && s.toString().isNotEmpty) {
          sportsList.add(s.toString());
        }
      }
    }
    if (sportsList.isEmpty && json['academySports'] is List) {
      for (final as_ in json['academySports'] as List) {
        if (as_ is Map && as_['sport'] != null) {
          final sName = as_['sport']['name']?.toString();
          if (sName != null && sName.isNotEmpty) sportsList.add(sName);
        }
      }
    }
    if (sportsList.isEmpty) {
      final nameLower = (json['academyName'] ?? json['name'] ?? '').toString().toLowerCase();
      final descLower = (json['description'] ?? '').toString().toLowerCase();
      final combined = '$nameLower $descLower';
      if (combined.contains('cricket')) sportsList.add('Cricket');
      if (combined.contains('badminton')) sportsList.add('Badminton');
      if (combined.contains('football') || combined.contains('soccer')) sportsList.add('Football');
      if (combined.contains('tennis')) sportsList.add('Tennis');
      if (combined.contains('basketball')) sportsList.add('Basketball');
      if (sportsList.isEmpty) sportsList = ['Sports'];
    }

    List<Map<String, dynamic>> batchList = [];
    if (json['batches'] is List) {
      batchList = List<Map<String, dynamic>>.from(json['batches'] as List);
    } else if (json['sessions'] is List) {
      for (final sess in json['sessions'] as List) {
        if (sess is Map) {
          batchList.add({
            'id': sess['id']?.toString() ?? 'b1',
            'sportName': sess['sport']?['name']?.toString() ?? 'Cricket',
            'name': sess['title']?.toString() ?? 'Training Session',
            'level': 'All Levels',
            'days': [sess['dayOfWeek']?.toString() ?? 'Monday'],
            'startTime': sess['startTime']?.toString() ?? '06:00 AM',
            'endTime': sess['endTime']?.toString() ?? '07:30 AM',
            'capacity': (sess['capacity'] as num?)?.toInt() ?? 20,
            'availableSeats': 10,
            'price': (sess['price'] as num?)?.toDouble() ?? 2000.0,
          });
        }
      }
    }

    final rawDescription = (json['description'] ?? '').toString();
    final monthlyFeeMatch = RegExp(
      r'^Monthly Fee:\s*₹?\s*([\d,]+(?:\.\d+)?)',
      multiLine: true,
      caseSensitive: false,
    ).firstMatch(rawDescription);
    final parsedMonthlyFee = monthlyFeeMatch != null
        ? double.tryParse(monthlyFeeMatch.group(1)!.replaceAll(',', ''))
        : null;
    final lowestBatchPrice = batchList
        .map((b) => (b['price'] as num?)?.toDouble())
        .whereType<double>()
        .where((p) => p > 0)
        .fold<double?>(null, (min, p) => min == null || p < min ? p : min);

    final coachMetaMatch = RegExp(
      r'^Head Coach:\s*(.+)',
      multiLine: true,
      caseSensitive: false,
    ).firstMatch(rawDescription);
    final parsedCoachNames = coachMetaMatch != null
        ? coachMetaMatch
            .group(1)!
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList()
        : <String>[];

    final resolvedCoaches = parsedCoachNames.isNotEmpty
        ? parsedCoachNames
        : ((json['coachNames'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .where((s) => s.trim().isNotEmpty)
                .toList() ??
            ['Head Coach']);

    final nameHash = name.hashCode.abs();
    final defaultRating = 4.5 + ((nameHash % 5) * 0.1);
    final defaultReviews = 15 + (nameHash % 45);
    final resolvedPrice = parsedMonthlyFee ??
        (json['startingPrice'] as num?)?.toDouble() ??
        lowestBatchPrice ??
        0.0;

    return AcademyModel(
      id: (json['id'] ?? '').toString(),
      name: name,
      description: rawDescription.isNotEmpty
          ? rawDescription
          : 'Professional coaching academy.',
      coverImage: cover,
      gallery: images.isNotEmpty ? images : [cover],
      isVerified: isVer,
      rating: (json['rating'] as num?)?.toDouble() ?? defaultRating,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? defaultReviews,
      address: (json['address'] ?? 'Sports Complex').toString(),
      city: (json['city'] ?? 'Jaipur').toString(),
      state: (json['state'] ?? 'Rajasthan').toString(),
      country: (json['country'] ?? 'India').toString(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 26.9124,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 75.7873,
      sports: sportsList,
      facilities: facList,
      coachNames: resolvedCoaches.isNotEmpty ? resolvedCoaches : ['Head Coach'],
      batches: batchList,
      pricingPlans: json['pricingPlans'] is List ? List<Map<String, dynamic>>.from(json['pricingPlans'] as List) : [],
      operatingHours: json['operatingHours'] is List ? List<Map<String, dynamic>>.from(json['operatingHours'] as List) : [],
      reviews: json['reviews'] is List ? List<Map<String, dynamic>>.from(json['reviews'] as List) : [],
      contactPhone: (json['contactPhone'] ?? json['phone'] ?? '').toString(),
      contactEmail: (json['contactEmail'] ?? json['email'])?.toString(),
      website: json['website']?.toString(),
      establishedYear: (json['establishedYear'] as num?)?.toInt() ?? 2018,
      startingPrice: resolvedPrice,
    );
  }

  AcademyEntity toEntity({double? calculatedDistance}) {
    return AcademyEntity(
      id: id,
      name: name,
      description: description,
      coverImage: coverImage,
      gallery: gallery,
      isVerified: isVerified,
      rating: rating,
      reviewCount: reviewCount,
      address: address,
      city: city,
      state: state,
      country: country,
      latitude: latitude,
      longitude: longitude,
      sports: sports,
      facilities: facilities.map((f) {
        return Facility(
          id: f['id'] as String? ?? 'f1',
          name: f['name'] as String? ?? 'Facility',
          iconName: f['iconName'] as String? ?? 'check_circle',
          category: f['category'] as String? ?? 'Basic',
        );
      }).toList(),
      coachNames: coachNames,
      batches: batches.map((b) {
        return AcademyBatch(
          id: b['id'] as String? ?? 'b1',
          academyId: id,
          sportName: b['sportName'] as String? ?? sports.first,
          name: b['name'] as String? ?? 'General Batch',
          level: b['level'] as String? ?? 'Beginner',
          daysOfWeek: (b['days'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              ['Mon', 'Wed', 'Fri'],
          startTime: b['startTime'] as String? ?? '6:00 AM',
          endTime: b['endTime'] as String? ?? '7:30 AM',
          capacity: b['capacity'] as int? ?? 20,
          currentEnrollment: b['currentEnrollment'] as int? ?? 8,
          price: (b['price'] as num?)?.toDouble() ?? startingPrice,
          pricePeriod: b['pricePeriod'] as String? ?? 'month',
          coachName: b['coachName'] as String?,
        );
      }).toList(),
      pricingPlans: pricingPlans.map((p) {
        return AcademyPricingPlan(
          id: p['id'] as String? ?? 'p1',
          academyId: id,
          name: p['name'] as String? ?? 'Monthly Plan',
          duration: p['duration'] as String? ?? '1 Month',
          price: (p['price'] as num?)?.toDouble() ?? startingPrice,
          description:
              p['description'] as String? ?? 'Standard coaching membership',
          benefits: (p['benefits'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [],
        );
      }).toList(),
      operatingHours: operatingHours.map((o) {
        return OperatingHours(
          day: o['day'] as String? ?? 'Monday',
          openingTime: o['openingTime'] as String? ?? '6:00 AM',
          closingTime: o['closingTime'] as String? ?? '9:00 PM',
          isClosed: o['isClosed'] as bool? ?? false,
        );
      }).toList(),
      reviews: reviews.map((r) {
        return AcademyReview(
          id: r['id'] as String? ?? 'r1',
          academyId: id,
          userId: r['userId'] as String? ?? 'u1',
          userName: r['userName'] as String? ?? 'Sports Enthusiast',
          rating: (r['rating'] as num?)?.toDouble() ?? 5.0,
          comment: r['comment'] as String? ?? 'Great facilities!',
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
          isVerifiedBooking: r['isVerifiedBooking'] as bool? ?? true,
        );
      }).toList(),
      contactPhone: contactPhone,
      contactEmail: contactEmail,
      website: website,
      establishedYear: establishedYear,
      startingPrice: startingPrice,
      distanceInKm: calculatedDistance,
    );
  }
}
