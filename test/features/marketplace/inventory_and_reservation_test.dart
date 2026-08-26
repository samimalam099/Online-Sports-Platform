import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/marketplace/data/datasources/marketplace_local_data_source.dart';
import 'package:sports_platform/features/marketplace/data/repositories/inventory_repository_impl.dart';
import 'package:sports_platform/features/marketplace/domain/entities/inventory_item.dart';
import 'package:sports_platform/features/marketplace/domain/entities/marketplace_enums.dart';

void main() {
  group('Inventory & Reservation Architecture Tests', () {
    late MarketplaceLocalDataSource dataSource;
    late InventoryRepositoryImpl repo;

    setUp(() {
      dataSource = MarketplaceLocalDataSource();
      repo = InventoryRepositoryImpl(dataSource);
    });

    test(
        'InventoryItem calculates availableQuantity correctly without negative stock',
        () {
      final item = InventoryItem(
        id: 'inv_1',
        variantId: 'var_1_1',
        quantity: 10,
        reservedQuantity: 3,
        updatedAt: DateTime.now(),
      );

      expect(item.availableQuantity, equals(7));
      expect(item.isLowStock, isFalse);
      expect(item.isOutOfStock, isFalse);

      final overReserved = item.copyWith(reservedQuantity: 15);
      expect(overReserved.availableQuantity, equals(0));
      expect(overReserved.isOutOfStock, isTrue);
    });

    test(
        'reserveStock prevents overselling when requested quantity exceeds available stock',
        () async {
      // Seed inventory with 5 available items
      await repo.updateStock(
          variantId: 'var_test', newQuantity: 5, sellerId: 'seller_1');

      final res1 = await repo.reserveStock(variantId: 'var_test', quantity: 4);
      expect(res1, isNotNull);
      expect(res1!.quantity, equals(4));
      expect(res1.status, equals(ReservationStatus.active));

      // Attempting to reserve 2 when only 1 is available should return null (failed hold)
      final res2 = await repo.reserveStock(variantId: 'var_test', quantity: 2);
      expect(res2, isNull);
    });

    test(
        'convertReservation deducts total quantity and releases reservation hold',
        () async {
      await repo.updateStock(
          variantId: 'var_convert', newQuantity: 10, sellerId: 'seller_1');

      final reservation =
          await repo.reserveStock(variantId: 'var_convert', quantity: 3);
      expect(reservation, isNotNull);

      final converted =
          await repo.convertReservation(reservation!.id, 'ord_1001');
      expect(converted, isTrue);

      final updatedItem = await repo.getInventoryByVariantId('var_convert');
      expect(updatedItem!.quantity, equals(7));
      expect(updatedItem.reservedQuantity, equals(0));
      expect(updatedItem.availableQuantity, equals(7));
    });

    test('releaseReservation restores reservedQuantity to available pool',
        () async {
      await repo.updateStock(
          variantId: 'var_release', newQuantity: 10, sellerId: 'seller_1');

      final reservation =
          await repo.reserveStock(variantId: 'var_release', quantity: 4);
      expect(reservation, isNotNull);

      final released = await repo.releaseReservation(reservation!.id);
      expect(released, isTrue);

      final updatedItem = await repo.getInventoryByVariantId('var_release');
      expect(updatedItem!.quantity, equals(10));
      expect(updatedItem.reservedQuantity, equals(0));
      expect(updatedItem.availableQuantity, equals(10));
    });
  });
}
