import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/academy_management_local_data_source.dart';
import '../../domain/entities/academy_analytics.dart';
import '../../domain/entities/academy_announcement.dart';
import '../../domain/entities/academy_batch.dart';
import '../../domain/entities/academy_facility.dart';
import '../../domain/entities/academy_fee_plan.dart';
import '../../domain/entities/academy_membership.dart';
import '../../domain/entities/academy_sport.dart';
import '../../domain/entities/attendance_record.dart';
import '../../../coaches/domain/entities/coach_availability.dart';
import '../../../coaches/domain/entities/coach_certification.dart';

import '../../../auth/presentation/providers/auth_notifier.dart';

final academyManagementDataSourceProvider =
    Provider<AcademyManagementLocalDataSource>((ref) {
  return AcademyManagementLocalDataSource();
});

final activeAcademyIdProvider = StateProvider<String>((ref) => '');
final activeCoachIdProvider = StateProvider<String>((ref) => '');
final activePlayerIdProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.id ?? '';
});

final academySportsProvider =
    FutureProvider.family<List<AcademySport>, String>((ref, academyId) async {
  final dataSource = ref.watch(academyManagementDataSourceProvider);
  return dataSource.getAcademySports(academyId);
});

final academyFacilitiesProvider =
    FutureProvider.family<List<AcademyFacility>, String>(
        (ref, academyId) async {
  final dataSource = ref.watch(academyManagementDataSourceProvider);
  return dataSource.getAcademyFacilities(academyId);
});

final academyFeePlansProvider =
    FutureProvider.family<List<AcademyFeePlan>, String>((ref, academyId) async {
  final dataSource = ref.watch(academyManagementDataSourceProvider);
  return dataSource.getAcademyFeePlans(academyId);
});

final academyBatchesProvider =
    FutureProvider.family<List<AcademyBatch>, String>((ref, academyId) async {
  final dataSource = ref.watch(academyManagementDataSourceProvider);
  return dataSource.getAcademyBatches(academyId);
});

final playerMembershipsProvider =
    FutureProvider.family<List<AcademyMembership>, String>(
        (ref, playerId) async {
  final dataSource = ref.watch(academyManagementDataSourceProvider);
  return dataSource.getPlayerMemberships(playerId);
});

final playerAttendanceProvider =
    FutureProvider.family<List<AttendanceRecord>, String>(
        (ref, playerId) async {
  final dataSource = ref.watch(academyManagementDataSourceProvider);
  return dataSource.getPlayerAttendance(playerId);
});

final academyAnnouncementsProvider =
    FutureProvider.family<List<AcademyAnnouncement>, String>(
        (ref, academyId) async {
  final dataSource = ref.watch(academyManagementDataSourceProvider);
  return dataSource.getAnnouncements(academyId);
});

final coachWeeklyAvailabilityProvider =
    FutureProvider.family<List<CoachAvailability>, String>(
        (ref, coachId) async {
  final dataSource = ref.watch(academyManagementDataSourceProvider);
  return dataSource.getCoachAvailability(coachId);
});

final coachCertificationsListProvider =
    FutureProvider.family<List<CoachCertification>, String>(
        (ref, coachId) async {
  final dataSource = ref.watch(academyManagementDataSourceProvider);
  return dataSource.getCoachCertifications(coachId);
});

final academyAnalyticsProvider =
    FutureProvider.family<AcademyAnalytics, String>((ref, academyId) async {
  final dataSource = ref.watch(academyManagementDataSourceProvider);
  return dataSource.getAcademyAnalytics(academyId);
});
