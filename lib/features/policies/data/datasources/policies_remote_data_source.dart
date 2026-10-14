import '../../../../core/network/api_client.dart';
import '../../domain/entities/policy_item.dart';

abstract class PoliciesRemoteDataSource {
  Future<List<PolicyItem>> fetchPublishedPolicies();
  Future<PolicyItem> fetchPolicyByType(String type);
  Future<Map<String, dynamic>> recordAcceptance(String versionId);
  Future<List<Map<String, dynamic>>> fetchMyAcceptances();
  Future<CancellationQuote> getCancellationQuote(String bookingId);
  Future<Map<String, dynamic>> cancelBookingWithQuote(
    String bookingId,
    String reason, {
    String? policyVersionId,
  });
  Future<Map<String, dynamic>> getRefundStatus(String bookingId);
  Future<Map<String, dynamic>> adminGetRefunds({String? status, int page = 1, int limit = 20});
  Future<Map<String, dynamic>> adminReviewRefund({
    required String id,
    required String action,
    required String reason,
    double? overrideRefundPercent,
    String? notes,
  });
}

class PoliciesRemoteDataSourceImpl implements PoliciesRemoteDataSource {
  final ApiClient _apiClient;

  PoliciesRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<PolicyItem>> fetchPublishedPolicies() async {
    final res = await _apiClient.get('/policies');
    if (res is List) {
      return res.whereType<Map>().map((m) => PolicyItem.fromJson(Map<String, dynamic>.from(m))).toList();
    }
    return [];
  }

  @override
  Future<PolicyItem> fetchPolicyByType(String type) async {
    final res = await _apiClient.get('/policies/$type');
    if (res is Map) {
      return PolicyItem.fromJson(Map<String, dynamic>.from(res));
    }
    throw Exception('Failed to load policy content for $type');
  }

  @override
  Future<Map<String, dynamic>> recordAcceptance(String versionId) async {
    final res = await _apiClient.post(
      '/policies/acceptance',
      data: {'policyVersionId': versionId},
    );
    return res is Map ? Map<String, dynamic>.from(res) : {};
  }

  @override
  Future<List<Map<String, dynamic>>> fetchMyAcceptances() async {
    try {
      final res = await _apiClient.get('/users/me/policy-acceptances');
      if (res is List) {
        return res.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<CancellationQuote> getCancellationQuote(String bookingId) async {
    final res = await _apiClient.post('/bookings/$bookingId/cancellation-quote');
    if (res is Map) {
      final map = Map<String, dynamic>.from(res);
      final data = map['data'] is Map ? Map<String, dynamic>.from(map['data'] as Map) : map;
      return CancellationQuote.fromJson(data);
    }
    throw Exception('Failed to obtain cancellation quote');
  }

  @override
  Future<Map<String, dynamic>> cancelBookingWithQuote(
    String bookingId,
    String reason, {
    String? policyVersionId,
  }) async {
    final payload = <String, dynamic>{'reason': reason};
    if (policyVersionId != null) payload['policyVersionId'] = policyVersionId;
    final res = await _apiClient.post('/bookings/$bookingId/cancel', data: payload);
    return res is Map ? Map<String, dynamic>.from(res) : {};
  }

  @override
  Future<Map<String, dynamic>> getRefundStatus(String bookingId) async {
    final res = await _apiClient.get('/bookings/$bookingId/refund-status');
    return res is Map ? Map<String, dynamic>.from(res) : {};
  }

  @override
  Future<Map<String, dynamic>> adminGetRefunds({String? status, int page = 1, int limit = 20}) async {
    final queryParams = <String, dynamic>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (status != null && status != 'ALL') {
      queryParams['status'] = status;
    }
    final res = await _apiClient.get('/admin/refunds', queryParameters: queryParams);
    return res is Map ? Map<String, dynamic>.from(res) : {'data': [], 'meta': {}};
  }

  @override
  Future<Map<String, dynamic>> adminReviewRefund({
    required String id,
    required String action,
    required String reason,
    double? overrideRefundPercent,
    String? notes,
  }) async {
    final payload = <String, dynamic>{
      'action': action,
      'reason': reason,
    };
    if (overrideRefundPercent != null) {
      payload['overrideRefundPercent'] = overrideRefundPercent;
    }
    if (notes != null) payload['notes'] = notes;

    final res = await _apiClient.post('/admin/refunds/$id/review', data: payload);
    return res is Map ? Map<String, dynamic>.from(res) : {};
  }
}
