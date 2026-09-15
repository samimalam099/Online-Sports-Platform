import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';

class DiscoveredPlaceModel {
  final String placeId;
  final String name;
  final String category;
  final String address;
  final String? city;
  final String? state;
  final double latitude;
  final double longitude;
  final double? rating;
  final int? ratingCount;
  final bool? openNow;
  final List<String> supportedSports;
  final bool isPlayxeraVerified;
  final String source;
  final double? pricePerHour;
  final double distanceKm;

  DiscoveredPlaceModel({
    required this.placeId,
    required this.name,
    required this.category,
    required this.address,
    this.city,
    this.state,
    required this.latitude,
    required this.longitude,
    this.rating,
    this.ratingCount,
    this.openNow,
    required this.supportedSports,
    required this.isPlayxeraVerified,
    required this.source,
    this.pricePerHour,
    required this.distanceKm,
  });

  factory DiscoveredPlaceModel.fromJson(Map<String, dynamic> json) {
    return DiscoveredPlaceModel(
      placeId: (json['placeId'] ?? '').toString(),
      name: (json['name'] ?? 'Sports Facility').toString(),
      category: (json['category'] ?? 'Sports Ground').toString(),
      address: (json['address'] ?? '').toString(),
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 26.892,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 75.805,
      rating: (json['rating'] as num?)?.toDouble(),
      ratingCount: (json['ratingCount'] as num?)?.toInt(),
      openNow: json['openNow'] as bool?,
      supportedSports: (json['supportedSports'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['General Sports'],
      isPlayxeraVerified: json['isPlayxeraVerified'] == true,
      source: (json['source'] ?? 'google_places').toString(),
      pricePerHour: (json['pricePerHour'] as num?)?.toDouble(),
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

abstract class GooglePlacesRemoteDataSource {
  Future<List<DiscoveredPlaceModel>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
    String? sport,
    String? keyword,
  });
}

class GooglePlacesRemoteDataSourceImpl implements GooglePlacesRemoteDataSource {
  final ApiClient _apiClient;

  GooglePlacesRemoteDataSourceImpl(this._apiClient);

  List<dynamic> _unwrapList(dynamic res) {
    if (res == null) return [];
    if (res is List) return res;
    if (res is Map) {
      if (res['data'] is List) return res['data'] as List;
      if (res['data'] is Map && (res['data'] as Map)['data'] is List) {
        return (res['data'] as Map)['data'] as List;
      }
    }
    return [];
  }

  @override
  Future<List<DiscoveredPlaceModel>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
    String? sport,
    String? keyword,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'latitude': latitude,
        'longitude': longitude,
        'radius': radiusKm,
      };
      if (sport != null && sport.trim().isNotEmpty && sport != 'all') {
        queryParams['sport'] = sport.trim();
      }
      if (keyword != null && keyword.trim().isNotEmpty) {
        queryParams['keyword'] = keyword.trim();
      }

      final res = await _apiClient.get('/places/nearby', queryParameters: queryParams);
      final rawList = _unwrapList(res);

      return rawList
          .whereType<Map>()
          .map((item) => DiscoveredPlaceModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: 'Failed to discover nearby places: $e');
    }
  }
}
