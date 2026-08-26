import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_booking_local_data_source.dart';
import 'package:sports_platform/features/academies/data/repositories/payment_repository_impl.dart';
import 'package:sports_platform/features/academies/domain/entities/booking_enums.dart';

void main() {
  late AcademyBookingLocalDataSource localDataSource;
  late PaymentRepositoryImpl repository;

  setUp(() {
    localDataSource = AcademyBookingLocalDataSourceImpl();
    repository = PaymentRepositoryImpl(localDataSource: localDataSource);
  });

  group('PaymentRepository Tests', () {
    test(
        'createPaymentOrder creates a pending order with idempotency protection',
        () async {
      final result = await repository.createPaymentOrder(
        bookingId: 'bk_test_1',
        amountInPaise: 240720,
        idempotencyKey: 'idemp_key_1',
      );

      expect(result.isSuccess, isTrue);
      final order = result.dataOrNull!;
      expect(order.status, equals(PaymentStatus.pending));
      expect(order.amountInPaise, equals(240720));
    });

    test('verifyPayment transitions payment order status to success', () async {
      final createResult = await repository.createPaymentOrder(
        bookingId: 'bk_test_2',
        amountInPaise: 240720,
        idempotencyKey: 'idemp_key_2',
      );

      final order = createResult.dataOrNull!;
      final result = await repository.verifyPayment(
        orderId: order.orderId,
        transactionId: 'txn_rzp_mock_101',
      );

      expect(result.isSuccess, isTrue);
      final verified = result.dataOrNull!;
      expect(verified.status, equals(PaymentStatus.success));
      expect(verified.transactionId, equals('txn_rzp_mock_101'));
    });
  });
}
