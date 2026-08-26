import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/models/academy_model.dart';
import 'package:sports_platform/features/academies/domain/entities/academy_sort_option.dart';

void main() {
  group('AcademyModel & AcademySortOption Tests', () {
    test('AcademyModel converts from and to JSON correctly', () {
      final jsonMap = {
        'id': 'demo_1',
        'name': 'Demo Cricket Academy',
        'description': 'Cricket training facility',
        'coverImage': 'assets/cover.jpg',
        'gallery': ['assets/g1.jpg'],
        'isVerified': true,
        'rating': 4.8,
        'reviewCount': 100,
        'address': 'Vaishali Nagar',
        'city': 'Jaipur',
        'state': 'Rajasthan',
        'country': 'India',
        'latitude': 26.915,
        'longitude': 75.79,
        'sports': ['Cricket'],
        'facilities': [
          {
            'id': 'f1',
            'name': 'Nets',
            'iconName': 'cricket',
            'category': 'Training'
          }
        ],
        'coachNames': ['Coach Rahul'],
        'batches': [
          {
            'id': 'b1',
            'sportName': 'Cricket',
            'name': 'Morning Batch',
            'level': 'Beginner',
            'days': ['Mon', 'Wed'],
            'startTime': '6:00 AM',
            'endTime': '7:30 AM',
            'capacity': 20,
            'availableSeats': 12,
            'price': 2000.0,
          }
        ],
        'pricingPlans': [
          {
            'id': 'p1',
            'name': 'Monthly',
            'duration': '1 Month',
            'price': 2000.0,
            'description': 'Regular training',
            'benefits': ['Net access']
          }
        ],
        'operatingHours': [
          {
            'day': 'Monday',
            'openingTime': '6:00 AM',
            'closingTime': '8:00 PM',
            'isClosed': false
          }
        ],
        'reviews': [
          {
            'id': 'r1',
            'userId': 'u1',
            'userName': 'Aman',
            'rating': 5.0,
            'comment': 'Great coaching!',
            'isVerifiedBooking': true,
          }
        ],
        'contactPhone': '+91 9876543210',
        'establishedYear': 2018,
        'startingPrice': 2000.0,
      };

      final model = AcademyModel.fromJson(jsonMap);
      expect(model.id, equals('demo_1'));
      expect(model.name, equals('Demo Cricket Academy'));
      expect(model.startingPrice, equals(2000.0));

      final entity = model.toEntity(calculatedDistance: 2.4);
      expect(entity.isVerified, isTrue);
      expect(entity.batches.length, equals(1));
      expect(entity.batches.first.availableSeats, equals(12));
      expect(entity.distanceInKm, equals(2.4));
    });

    test('AcademySortOption display names are correct', () {
      expect(AcademySortOption.recommended.displayName, equals('Recommended'));
      expect(AcademySortOption.nearest.displayName, equals('Nearest First'));
      expect(
          AcademySortOption.highestRated.displayName, equals('Highest Rated'));
      expect(AcademySortOption.lowestPrice.displayName, equals('Lowest Price'));
    });
  });
}
