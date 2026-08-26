import '../models/sports_place_model.dart';

abstract class SportsPlaceLocalDataSource {
  Future<List<SportsPlaceModel>> getAllPlaces();
  Future<SportsPlaceModel?> getPlaceById(String id);
}

class SportsPlaceLocalDataSourceImpl implements SportsPlaceLocalDataSource {
  static const List<SportsPlaceModel> _places = [
    SportsPlaceModel(
      id: 'demo_academy_1',
      name: 'Demo Cricket Academy',
      type: 'ACADEMY',
      latitude: 26.9150,
      longitude: 75.7900,
      address: 'Vaishali Nagar, Near Stadium Gate',
      city: 'Jaipur',
      state: 'Rajasthan',
      sports: ['Cricket'],
      rating: 4.8,
      reviewCount: 124,
      isVerified: true,
    ),
    SportsPlaceModel(
      id: 'demo_ground_1',
      name: 'Demo Sports Arena Turf',
      type: 'GROUND',
      latitude: 26.9200,
      longitude: 75.7800,
      address: 'C-Scheme, Main Sports Complex',
      city: 'Jaipur',
      state: 'Rajasthan',
      sports: ['Football', 'Cricket'],
      rating: 4.6,
      reviewCount: 89,
      isVerified: true,
    ),
    SportsPlaceModel(
      id: 'demo_coach_1',
      name: 'Demo Tennis Coach Rahul',
      type: 'COACH',
      latitude: 26.9100,
      longitude: 75.8000,
      address: 'Malviya Nagar Courts',
      city: 'Jaipur',
      state: 'Rajasthan',
      sports: ['Tennis', 'Pickleball'],
      rating: 4.9,
      reviewCount: 56,
      isVerified: true,
    ),
    SportsPlaceModel(
      id: 'demo_academy_2',
      name: 'Demo Badminton Indoor Academy',
      type: 'ACADEMY',
      latitude: 26.8900,
      longitude: 75.7600,
      address: 'Mansi Park, Sector 4',
      city: 'Jaipur',
      state: 'Rajasthan',
      sports: ['Badminton', 'Table Tennis'],
      rating: 4.7,
      reviewCount: 210,
      isVerified: true,
    ),
    SportsPlaceModel(
      id: 'demo_ground_2',
      name: 'Demo Football Turf Pitch',
      type: 'GROUND',
      latitude: 26.9300,
      longitude: 75.8100,
      address: 'Raja Park Ground, Block B',
      city: 'Jaipur',
      state: 'Rajasthan',
      sports: ['Football'],
      rating: 4.5,
      reviewCount: 42,
      isVerified: true,
    ),
    SportsPlaceModel(
      id: 'demo_academy_3',
      name: 'Demo Aquatics Swimming Complex',
      type: 'ACADEMY',
      latitude: 26.9050,
      longitude: 75.7700,
      address: 'Tonk Road, Opp. City Park',
      city: 'Jaipur',
      state: 'Rajasthan',
      sports: ['Swimming', 'Athletics'],
      rating: 4.8,
      reviewCount: 95,
      isVerified: true,
    ),
    SportsPlaceModel(
      id: 'demo_coach_2',
      name: 'Demo Basketball Trainer Vikram',
      type: 'COACH',
      latitude: 26.9180,
      longitude: 75.7950,
      address: 'Vidhyadhar Nagar Courts',
      city: 'Jaipur',
      state: 'Rajasthan',
      sports: ['Basketball'],
      rating: 4.8,
      reviewCount: 38,
      isVerified: true,
    ),
    SportsPlaceModel(
      id: 'demo_ground_3',
      name: 'Demo Pickleball & Squash Club',
      type: 'GROUND',
      latitude: 26.9250,
      longitude: 75.7850,
      address: 'Bani Park Sports Hub',
      city: 'Jaipur',
      state: 'Rajasthan',
      sports: ['Pickleball', 'Squash', 'Badminton'],
      rating: 4.9,
      reviewCount: 178,
      isVerified: true,
    ),
  ];

  @override
  Future<List<SportsPlaceModel>> getAllPlaces() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _places;
  }

  @override
  Future<SportsPlaceModel?> getPlaceById(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    try {
      return _places.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}
