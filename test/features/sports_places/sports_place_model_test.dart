import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/sports_places/data/models/sports_place_model.dart';
import 'package:sports_platform/features/sports_places/domain/entities/place_type.dart';

void main() {
  group('SportsPlaceModel & PlaceType Tests', () {
    test('SportsPlaceModel converts from and to JSON correctly', () {
      final jsonMap = {
        'id': 'demo_1',
        'name': 'Demo Arena',
        'type': 'ACADEMY',
        'latitude': 26.915,
        'longitude': 75.79,
        'address': 'Vaishali Nagar',
        'city': 'Jaipur',
        'state': 'Rajasthan',
        'sports': ['Cricket', 'Football'],
        'rating': 4.8,
        'reviewCount': 100,
        'isVerified': true,
      };

      final model = SportsPlaceModel.fromJson(jsonMap);
      expect(model.id, equals('demo_1'));
      expect(model.name, equals('Demo Arena'));
      expect(model.type, equals('ACADEMY'));

      final entity = model.toEntity(calculatedDistance: 1.5);
      expect(entity.type, equals(PlaceType.academy));
      expect(entity.distanceInKm, equals(1.5));
      expect(entity.sports, containsAll(['Cricket', 'Football']));

      final backToJson = model.toJson();
      expect(backToJson['id'], equals('demo_1'));
    });

    test('PlaceType string serialization works as expected', () {
      expect(PlaceTypeX.fromString('ACADEMY'), equals(PlaceType.academy));
      expect(PlaceTypeX.fromString('GROUND'), equals(PlaceType.ground));
      expect(PlaceTypeX.fromString('COACH'), equals(PlaceType.coach));
      expect(PlaceTypeX.fromString('ALL'), equals(PlaceType.all));
    });
  });
}
