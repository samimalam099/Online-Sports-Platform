import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/india_location_model.dart';
import 'india_locations_fallback.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/providers/core_providers.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService(apiClient: ref.watch(apiClientProvider));
});

class LocationService {
  IndiaLocationData? _data;
  final ApiClient? _apiClient;

  LocationService({ApiClient? apiClient}) : _apiClient = apiClient {
    _initSynchronously();
  }

  void _initSynchronously() {
    try {
      final Map<String, dynamic> fallbackMap = jsonDecode(kIndiaLocationsRawJson);
      _data = IndiaLocationData.fromJson(fallbackMap);
    } catch (e) {
      // Fallback safeguard
    }
  }

  bool get isLoaded => _data != null;
  bool get isLoading => false;
  IndiaLocationData? get locationData => _data;

  Future<IndiaLocationData> loadLocations() async {
    if (_apiClient != null) {
      try {
        final res = await _apiClient.get('/locations');
        final mapData = res is Map && res.containsKey('data') ? res['data'] : res;
        if (mapData is Map<String, dynamic>) {
          _data = IndiaLocationData.fromJson(mapData);
          return _data!;
        }
      } catch (_) {
        // Fallback to local offline dataset
      }
    }
    if (_data == null) {
      _initSynchronously();
    }
    return _data!;
  }

  List<StateLocation> getStates() {
    if (_data == null) return [];
    return _data!.states;
  }

  List<String> getStateNames() {
    if (_data == null) return [];
    return _data!.states.map((s) => s.name).toList();
  }

  List<String> getDistrictsForState(String stateName) {
    if (_data == null || stateName.trim().isEmpty) return [];

    final foundState = _data!.states.firstWhere(
      (s) => s.name.toLowerCase() == stateName.trim().toLowerCase(),
      orElse: () => const StateLocation(name: '', type: '', districts: []),
    );

    return foundState.districts;
  }

  List<String> searchStates(String query) {
    final names = getStateNames();
    if (query.trim().isEmpty) return names;

    final q = query.trim().toLowerCase();
    return names.where((name) => name.toLowerCase().contains(q)).toList();
  }

  List<String> searchDistricts(String stateName, String query) {
    final districts = getDistrictsForState(stateName);
    if (query.trim().isEmpty) return districts;

    final q = query.trim().toLowerCase();
    return districts.where((d) => d.toLowerCase().contains(q)).toList();
  }

  bool isValidState(String stateName) {
    if (_data == null || stateName.trim().isEmpty) return false;
    return _data!.states.any(
      (s) => s.name.toLowerCase() == stateName.trim().toLowerCase(),
    );
  }

  bool isValidDistrict(String stateName, String districtName) {
    if (!isValidState(stateName) || districtName.trim().isEmpty) return false;
    final districts = getDistrictsForState(stateName);
    return districts.any(
      (d) => d.toLowerCase() == districtName.trim().toLowerCase(),
    );
  }
}
