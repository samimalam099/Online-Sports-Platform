import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'academy_providers.dart';
import '../../data/datasources/academy_management_local_data_source.dart';
import '../../data/repositories/academy_announcement_repository_impl.dart';
import '../../data/repositories/academy_batch_repository_impl.dart';
import '../../data/repositories/academy_facility_repository_impl.dart';
import '../../data/repositories/academy_membership_repository_impl.dart';
import '../../data/repositories/attendance_repository_impl.dart';
import '../../data/repositories/membership_plan_repository_impl.dart';
import '../../data/repositories/training_session_repository_impl.dart';
import '../../../coaches/data/repositories/coach_availability_repository_impl.dart';
import '../../../coaches/data/repositories/coach_review_repository_impl.dart';
import '../../../coaches/data/repositories/coach_session_repository_impl.dart';
import '../../domain/entities/academy_announcement.dart';
import '../../domain/entities/academy_batch.dart';
import '../../domain/entities/academy_facility.dart';
import '../../domain/entities/academy_membership_plan.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/entities/training_session.dart';
import '../../../coaches/domain/entities/coach_availability.dart';
import '../../../coaches/domain/entities/coach_booking.dart';
import '../../../coaches/domain/entities/coach_review.dart';

final academyDataSourceProvider =
    Provider<AcademyManagementLocalDataSource>((ref) {
  return AcademyManagementLocalDataSource();
});

// Repositories
final academyMembershipRepoProvider =
    Provider<AcademyMembershipRepositoryImpl>((ref) {
  return AcademyMembershipRepositoryImpl(
    ref.watch(academyDataSourceProvider),
    ref.watch(academyRemoteDataSourceProvider),
  );
});

final membershipPlanRepoProvider =
    Provider<MembershipPlanRepositoryImpl>((ref) {
  return MembershipPlanRepositoryImpl(ref.watch(academyDataSourceProvider));
});

final academyBatchRepoProvider = Provider<AcademyBatchRepositoryImpl>((ref) {
  return AcademyBatchRepositoryImpl(ref.watch(academyDataSourceProvider));
});

final academyFacilityRepoProvider =
    Provider<AcademyFacilityRepositoryImpl>((ref) {
  return AcademyFacilityRepositoryImpl(ref.watch(academyDataSourceProvider));
});

final trainingSessionRepoProvider =
    Provider<TrainingSessionRepositoryImpl>((ref) {
  return TrainingSessionRepositoryImpl(ref.watch(academyDataSourceProvider));
});

final attendanceRepoProvider = Provider<AttendanceRepositoryImpl>((ref) {
  return AttendanceRepositoryImpl(ref.watch(academyDataSourceProvider));
});

final coachAvailabilityRepoProvider =
    Provider<CoachAvailabilityRepositoryImpl>((ref) {
  return CoachAvailabilityRepositoryImpl(ref.watch(academyDataSourceProvider));
});

final coachSessionRepoProvider = Provider<CoachSessionRepositoryImpl>((ref) {
  return CoachSessionRepositoryImpl(ref.watch(academyDataSourceProvider));
});

final coachReviewRepoProvider = Provider<CoachReviewRepositoryImpl>((ref) {
  return CoachReviewRepositoryImpl(ref.watch(academyDataSourceProvider));
});

final academyAnnouncementRepoProvider =
    Provider<AcademyAnnouncementRepositoryImpl>((ref) {
  return AcademyAnnouncementRepositoryImpl(
      ref.watch(academyDataSourceProvider));
});

// Async Providers
final membershipPlansListProvider =
    FutureProvider.family<List<AcademyMembershipPlan>, String>(
        (ref, academyId) async {
  final res =
      await ref.watch(membershipPlanRepoProvider).getPlansForAcademy(academyId);
  return res.dataOrNull ?? [];
});

final academyBatchesListProvider =
    FutureProvider.family<List<AcademyBatch>, String>((ref, academyId) async {
  final res =
      await ref.watch(academyBatchRepoProvider).getBatchesForAcademy(academyId);
  return res.dataOrNull ?? [];
});

final academyFacilitiesListProvider =
    FutureProvider.family<List<AcademyFacility>, String>(
        (ref, academyId) async {
  final res = await ref
      .watch(academyFacilityRepoProvider)
      .getFacilitiesForAcademy(academyId);
  return res.dataOrNull ?? [];
});

final trainingSessionsListProvider =
    FutureProvider.family<List<TrainingSession>, String>(
        (ref, academyId) async {
  final res = await ref
      .watch(trainingSessionRepoProvider)
      .getSessionsForAcademy(academyId);
  return res.dataOrNull ?? [];
});

final playerAttendanceRecordsProvider =
    FutureProvider.family<List<AttendanceRecord>, String>(
        (ref, playerId) async {
  final res =
      await ref.watch(attendanceRepoProvider).getAttendanceForPlayer(playerId);
  return res.dataOrNull ?? [];
});

final coachAvailabilityListProvider =
    FutureProvider.family<List<CoachAvailability>, String>(
        (ref, coachId) async {
  final res = await ref
      .watch(coachAvailabilityRepoProvider)
      .getCoachAvailability(coachId);
  return res.dataOrNull ?? [];
});

final coachSessionsListProvider =
    FutureProvider.family<List<CoachBooking>, String>((ref, coachId) async {
  final res =
      await ref.watch(coachSessionRepoProvider).getCoachSessions(coachId);
  return res.dataOrNull ?? [];
});

final coachReviewsListProvider =
    FutureProvider.family<List<CoachReview>, String>((ref, coachId) async {
  final res =
      await ref.watch(coachReviewRepoProvider).getReviewsForCoach(coachId);
  return res.dataOrNull ?? [];
});

final academyAnnouncementsListProvider =
    FutureProvider.family<List<AcademyAnnouncement>, String>(
        (ref, academyId) async {
  final res = await ref
      .watch(academyAnnouncementRepoProvider)
      .getAnnouncementsForAcademy(academyId);
  return res.dataOrNull ?? [];
});
