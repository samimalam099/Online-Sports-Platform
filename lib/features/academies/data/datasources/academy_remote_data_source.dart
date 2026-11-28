import 'package:dio/dio.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/academy_model.dart';
import '../../domain/entities/academy_membership.dart';
import '../../domain/entities/cancellation_policy.dart';

abstract class AcademyRemoteDataSource {
  Future<List<AcademyModel>> getAllAcademies(
      {String? search, String? city, String? sportId});
  Future<List<AcademyModel>> fetchMyAcademies();
  Future<AcademyModel> createAcademy(Map<String, dynamic> data);
  Future<AcademyModel?> getAcademyById(String id);
  Future<Map<String, dynamic>> joinAcademy({
    required String academyId,
    required String sportId,
    required double fee,
    String? planName,
  });
  Future<AcademyModel> updateAcademy(String id, Map<String, dynamic> data);
  Future<void> deleteAcademy(String id);
  Future<List<Map<String, dynamic>>> fetchAcademyMemberships(String academyId);
  Future<List<AcademyMembership>> fetchMyMemberships();
  Future<bool> leaveAcademy(String membershipId);
  Future<bool> updateMembershipStatus(
      String academyId, String membershipId, String status);
  Future<String> uploadPhoto(String filePath);
  Future<CancellationPolicy> getCancellationPolicy(String academyId);
  Future<CancellationPolicy> updateCancellationPolicy(
      String academyId, Map<String, dynamic> data);
}

class AcademyRemoteDataSourceImpl implements AcademyRemoteDataSource {
  final ApiClient _apiClient;

  AcademyRemoteDataSourceImpl(this._apiClient);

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

  Map<String, dynamic>? _unwrapObject(dynamic res) {
    if (res == null || res is! Map) return null;
    var current = Map<String, dynamic>.from(res);
    while (current.containsKey('data') && current['data'] is Map) {
      current = Map<String, dynamic>.from(current['data'] as Map);
    }
    return current;
  }

  @override
  Future<void> deleteAcademy(String id) async {
    try {
      await _apiClient.delete('/academies/$id');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<AcademyModel> updateAcademy(
      String id, Map<String, dynamic> data) async {
    try {
      final res = await _apiClient.patch('/academies/$id', data: data);
      final obj = _unwrapObject(res);
      if (obj == null) {
        throw const UnknownError(message: 'Failed to update academy');
      }
      return AcademyModel.fromJson(obj);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<List<AcademyModel>> fetchMyAcademies() async {
    try {
      final res = await _apiClient.get('/academies/my');
      final rawList = _unwrapList(res);
      return rawList
          .whereType<Map>()
          .where((item) => item['isActive'] != false)
          .map((item) => AcademyModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      if (e is UnauthorizedError) {
        return [];
      }
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<AcademyModel> createAcademy(Map<String, dynamic> data) async {
    try {
      final res = await _apiClient.post('/academies', data: data);
      final obj = _unwrapObject(res);
      if (obj == null) {
        throw const UnknownError(message: 'Failed to create academy');
      }
      return AcademyModel.fromJson(obj);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<List<AcademyModel>> getAllAcademies(
      {String? search, String? city, String? sportId}) async {
    try {
      final queryParams = <String, dynamic>{
        'limit': 50,
      };
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }
      if (city != null && city.trim().isNotEmpty) {
        queryParams['city'] = city.trim();
      }
      if (sportId != null && sportId.trim().isNotEmpty && sportId != 'all') {
        queryParams['sportId'] = sportId.trim();
      }

      final res =
          await _apiClient.get('/academies', queryParameters: queryParams);
      final rawList = _unwrapList(res);

      return rawList
          .whereType<Map>()
          .where((item) =>
              item['isVerified'] == true ||
              item['verificationStatus'] == 'VERIFIED')
          .map((item) => AcademyModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<AcademyModel?> getAcademyById(String id) async {
    try {
      final res = await _apiClient.get('/academies/$id');
      final obj = _unwrapObject(res);
      if (obj == null) return null;
      return AcademyModel.fromJson(obj);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<Map<String, dynamic>> joinAcademy({
    required String academyId,
    required String sportId,
    required double fee,
    String? planName,
  }) async {
    try {
      final res = await _apiClient.post('/academies/$academyId/join', data: {
        'sportId': sportId,
        'fee': fee,
        if (planName != null) 'planName': planName,
      });
      return _unwrapObject(res) ?? {};
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<List<Map<String, dynamic>>> fetchAcademyMemberships(
      String academyId) async {
    try {
      final res = await _apiClient.get('/academies/$academyId/members');
      final rawList = _unwrapList(res);
      return rawList
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<AcademyMembership>> fetchMyMemberships() async {
    try {
      final res = await _apiClient.get('/academies/me/memberships');
      final rawList = _unwrapList(res);
      return rawList
          .whereType<Map>()
          .map((item) =>
              AcademyMembership.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<bool> leaveAcademy(String membershipId) async {
    try {
      await _apiClient.patch('/academies/me/memberships/$membershipId/leave');
      return true;
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<bool> updateMembershipStatus(
      String academyId, String membershipId, String status) async {
    try {
      await _apiClient.patch(
          '/academies/$academyId/members/$membershipId/status',
          data: {'status': status});
      return true;
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<String> uploadPhoto(String filePath) async {
    try {
      final fileName = filePath.split(RegExp(r'[\\/]')).last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });
      final res =
          await _apiClient.upload('/academies/upload', formData: formData);
      final obj = _unwrapObject(res);
      return obj?['url']?.toString() ?? '';
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<CancellationPolicy> getCancellationPolicy(String academyId) async {
    try {
      final res =
          await _apiClient.get('/academies/$academyId/cancellation-policy');
      final obj = _unwrapObject(res);
      if (obj != null) {
        return CancellationPolicy(
          id: (obj['id'] ?? 'acad_pol_$academyId').toString(),
          academyId: academyId,
          cancellationWindowHours:
              (obj['cancellationWindowHours'] as num?)?.toInt() ?? 24,
          refundPercentage:
              (obj['refundPercentage'] as num?)?.toDouble() ?? 100.0,
          rulesDescription: (obj['rulesDescription'] ??
                  'Full refund if cancelled at least 24 hours before batch start date.')
              .toString(),
        );
      }
    } catch (_) {}
    return CancellationPolicy(
      id: 'acad_pol_$academyId',
      academyId: academyId,
      cancellationWindowHours: 24,
      refundPercentage: 100.0,
      rulesDescription:
          'Full refund if cancelled at least 24 hours before batch start date.',
    );
  }

  @override
  Future<CancellationPolicy> updateCancellationPolicy(
    String academyId,
    Map<String, dynamic> data,
  ) async {
    try {
      final res = await _apiClient
          .put('/academies/$academyId/cancellation-policy', data: data);
      final obj = _unwrapObject(res);
      if (obj != null) {
        return CancellationPolicy(
          id: (obj['id'] ?? 'acad_pol_$academyId').toString(),
          academyId: academyId,
          cancellationWindowHours:
              (obj['cancellationWindowHours'] as num?)?.toInt() ?? 24,
          refundPercentage:
              (obj['refundPercentage'] as num?)?.toDouble() ?? 100.0,
          rulesDescription: (obj['rulesDescription'] ?? '').toString(),
        );
      }
    } catch (_) {}
    return getCancellationPolicy(academyId);
  }
}
