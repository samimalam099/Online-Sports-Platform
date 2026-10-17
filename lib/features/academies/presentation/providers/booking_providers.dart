import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'academy_providers.dart';
import '../../data/datasources/academy_booking_local_data_source.dart';
import 'academy_management_providers.dart';
import '../../data/repositories/academy_admission_repository_impl.dart';
import '../../data/repositories/academy_booking_repository_impl.dart';
import '../../data/repositories/academy_membership_repository_impl.dart';
import '../../data/repositories/payment_repository_impl.dart';
import '../../domain/entities/academy_booking.dart';
import '../../domain/entities/academy_membership.dart';
import '../../domain/entities/payment_order.dart';
import '../../domain/repositories/academy_admission_repository.dart';
import '../../domain/repositories/academy_booking_repository.dart';
import '../../domain/repositories/academy_membership_repository.dart';
import '../../domain/repositories/payment_repository.dart';

final academyBookingLocalDataSourceProvider =
    Provider<AcademyBookingLocalDataSource>((ref) {
  return AcademyBookingLocalDataSourceImpl();
});

final academyAdmissionRepositoryProvider =
    Provider<AcademyAdmissionRepository>((ref) {
  final localDS = ref.watch(academyBookingLocalDataSourceProvider);
  return AcademyAdmissionRepositoryImpl(localDataSource: localDS);
});

final academyMembershipRepositoryProvider =
    Provider<AcademyMembershipRepository>((ref) {
  final localDS = ref.watch(academyManagementDataSourceProvider);
  final remoteDS = ref.watch(academyRemoteDataSourceProvider);
  return AcademyMembershipRepositoryImpl(localDS, remoteDS);
});

final academyBookingRepositoryProvider =
    Provider<AcademyBookingRepository>((ref) {
  final localDS = ref.watch(academyBookingLocalDataSourceProvider);
  return AcademyBookingRepositoryImpl(localDataSource: localDS);
});

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  final localDS = ref.watch(academyBookingLocalDataSourceProvider);
  return PaymentRepositoryImpl(localDataSource: localDS);
});

final myMembershipsProvider =
    FutureProvider<List<AcademyMembership>>((ref) async {
  final repo = ref.watch(academyMembershipRepositoryProvider);
  final result = await repo.getMyMemberships();
  return result.fold(
    onSuccess: (list) => list,
    onFailure: (failure) {
      final msg = failure.message.toLowerCase();
      if (msg.contains('401') || msg.contains('unauthorized')) {
        return const <AcademyMembership>[];
      }
      throw Exception(failure.message);
    },
  );
});

final myBookingsProvider = FutureProvider<List<AcademyBooking>>((ref) async {
  final repo = ref.watch(academyBookingRepositoryProvider);
  final result = await repo.getMyBookings();
  return result.fold(
    onSuccess: (list) => list,
    onFailure: (failure) {
      final msg = failure.message.toLowerCase();
      if (msg.contains('401') || msg.contains('unauthorized')) {
        return const <AcademyBooking>[];
      }
      throw Exception(failure.message);
    },
  );
});

final paymentHistoryProvider = FutureProvider<List<PaymentOrder>>((ref) async {
  final repo = ref.watch(paymentRepositoryProvider);
  final result = await repo.getPaymentHistory();
  return result.fold(
    onSuccess: (list) => list,
    onFailure: (failure) => throw Exception(failure.message),
  );
});
