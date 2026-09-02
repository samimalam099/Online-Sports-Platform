import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/organizer_profile.dart';

class OrganizerLocalDataSource {
  static const String _currentOrganizerKey = 'playxera_current_organizer';
  static const String _organizersKey = 'playxera_organizers_db';
  static const String _organizerTokenKey = 'playxera_organizer_token';

  // Seed default demo organizer account
  static final OrganizerProfile _defaultOrganizer = OrganizerProfile(
    id: 'org_001',
    fullName: 'Rajesh Sharma',
    email: 'organizer@playxera.com',
    mobileNumber: '9876543210',
    organizationName: 'Jaipur Sports Association',
    city: 'Jaipur',
    isVerified: true,
    token: 'jwt_token_playxera_org_001_secure',
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
  );

  Future<void> saveCurrentOrganizer(OrganizerProfile organizer) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentOrganizerKey, jsonEncode(organizer.toJson()));
    if (organizer.token != null) {
      await prefs.setString(_organizerTokenKey, organizer.token!);
    }
  }

  Future<OrganizerProfile?> getCurrentOrganizer() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_currentOrganizerKey);
    if (jsonStr == null || jsonStr.isEmpty) {
      // Return default organizer if not set for seamless preview
      return _defaultOrganizer;
    }
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      return OrganizerProfile.fromJson(map);
    } catch (_) {
      return _defaultOrganizer;
    }
  }

  Future<void> clearCurrentOrganizer() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentOrganizerKey);
    await prefs.remove(_organizerTokenKey);
  }

  Future<List<OrganizerProfile>> getAllOrganizers() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_organizersKey);
    if (jsonStr == null || jsonStr.isEmpty) {
      return [_defaultOrganizer];
    }
    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list
          .map((item) => OrganizerProfile.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [_defaultOrganizer];
    }
  }

  Future<void> saveOrganizerToDb(OrganizerProfile organizer) async {
    final currentList = await getAllOrganizers();
    final updatedList = currentList
        .where((o) => o.email != organizer.email && o.mobileNumber != organizer.mobileNumber)
        .toList()
      ..add(organizer);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _organizersKey,
      jsonEncode(updatedList.map((e) => e.toJson()).toList()),
    );
  }
}
