import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/marketplace/data/datasources/marketplace_local_data_source.dart';
import 'package:sports_platform/features/marketplace/data/repositories/return_repository_impl.dart';
import 'package:sports_platform/features/marketplace/domain/entities/marketplace_enums.dart';

void main() {
  group('Return Request & Refund Integration Tests', () {
    late MarketplaceLocalDataSource dataSource;
    late ReturnRepositoryImpl repo;

    setUp(() {
      dataSource = MarketplaceLocalDataSource();
      repo = ReturnRepositoryImpl(dataSource);
    });

    test('requestReturn creates a pending return request with refund amount',
        () async {
      final request = await repo.requestReturn(
        orderId: 'ord_9001',
        orderItemId: 'item_9001',
        userId: 'user_1',
        reason: 'Defective seams on cricket bat handle',
        refundAmountInPaise: 249900,
      );

      expect(request.id, startsWith('ret_'));
      expect(request.orderId, equals('ord_9001'));
      expect(request.reason, contains('Defective'));
      expect(request.status, equals(ReturnStatus.requested));
      expect(request.refundAmountInRupees, equals(2499.0));
    });

    test(
        'updateReturnStatus transitions state to completed and sets resolvedAt',
        () async {
      final request = await repo.requestReturn(
        orderId: 'ord_9002',
        orderItemId: 'item_9002',
        userId: 'user_1',
        reason: 'Wrong color shoes delivered',
        refundAmountInPaise: 199900,
      );

      final updated = await repo.updateReturnStatus(
        returnId: request.id,
        status: ReturnStatus.completed,
        actorId: 'seller_2',
      );

      expect(updated.status, equals(ReturnStatus.completed));
      expect(updated.resolvedAt, isNotNull);
    });
  });
}
