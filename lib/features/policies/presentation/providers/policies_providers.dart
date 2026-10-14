import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/policies_remote_data_source.dart';
import '../../domain/entities/policy_item.dart';

final policiesRemoteDataSourceProvider = Provider<PoliciesRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return PoliciesRemoteDataSourceImpl(apiClient);
});

final publishedPoliciesProvider = FutureProvider<List<PolicyItem>>((ref) async {
  final ds = ref.watch(policiesRemoteDataSourceProvider);
  final policies = await ds.fetchPublishedPolicies();
  final acceptances = await ds.fetchMyAcceptances();
  final acceptedVersionIds = acceptances.map((a) => a['versionId']?.toString()).toSet();

  return policies.map((p) {
    final isAccepted = acceptedVersionIds.contains(p.versionId);
    return p.copyWith(hasAccepted: isAccepted);
  }).toList();
});

final policyDetailProvider = FutureProvider.family<PolicyItem, String>((ref, type) async {
  final ds = ref.watch(policiesRemoteDataSourceProvider);
  final policy = await ds.fetchPolicyByType(type);
  final acceptances = await ds.fetchMyAcceptances();
  final acceptedVersionIds = acceptances.map((a) => a['versionId']?.toString()).toSet();
  return policy.copyWith(hasAccepted: acceptedVersionIds.contains(policy.versionId));
});

final cancellationQuoteProvider =
    FutureProvider.family<CancellationQuote, String>((ref, bookingId) async {
  final ds = ref.watch(policiesRemoteDataSourceProvider);
  return ds.getCancellationQuote(bookingId);
});

final adminRefundsFilterStatusProvider = StateProvider<String>((ref) => 'ALL');

final adminRefundsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final ds = ref.watch(policiesRemoteDataSourceProvider);
  final status = ref.watch(adminRefundsFilterStatusProvider);
  return ds.adminGetRefunds(status: status);
});
