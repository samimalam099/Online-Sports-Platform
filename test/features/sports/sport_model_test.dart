import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/sports/data/models/sport_model.dart';
import 'package:sports_platform/features/sports/domain/entities/sport_category.dart';

void main() {
  group('SportModel & SportCategory Tests', () {
    test('SportModel converts from and to JSON correctly', () {
      final jsonMap = {
        'id': 'cricket',
        'name': 'Cricket',
        'slug': 'cricket',
        'iconName': 'sports_cricket_rounded',
        'description': 'Cricket game',
        'categories': ['OUTDOOR', 'TEAM'],
        'isPopular': true,
        'isActive': true,
        'popularityScore': 9.9,
      };

      final model = SportModel.fromJson(jsonMap);
      expect(model.id, equals('cricket'));
      expect(model.name, equals('Cricket'));
      expect(model.isPopular, isTrue);

      final entity = model.toEntity();
      expect(entity.name, equals('Cricket'));
      expect(entity.categories,
          containsAll([SportCategory.outdoor, SportCategory.team]));

      final backToJson = model.toJson();
      expect(backToJson['id'], equals('cricket'));
    });

    test('SportCategory maps from string safely', () {
      expect(SportCategoryX.fromString('INDOOR'), equals(SportCategory.indoor));
      expect(SportCategoryX.fromString('RACKET'), equals(SportCategory.racket));
      expect(SportCategoryX.fromString('UNKNOWN'), equals(SportCategory.all));
    });
  });
}
