import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/inventory_reservation.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/marketplace_local_data_source.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final MarketplaceLocalDataSource _dataSource;

  InventoryRepositoryImpl(this._dataSource);

  @override
  Future<InventoryItem?> getInventoryByVariantId(String variantId) async {
    return _dataSource.getInventoryByVariantId(variantId);
  }

  @override
  Future<List<InventoryItem>> getSellerInventory(String sellerId) async {
    return _dataSource.getSellerInventory(sellerId);
  }

  @override
  Future<InventoryReservation?> reserveStock({
    required String variantId,
    required int quantity,
    String? orderId,
    Duration holdDuration = const Duration(minutes: 15),
  }) async {
    return _dataSource.reserveStock(
      variantId: variantId,
      quantity: quantity,
      orderId: orderId,
      holdDuration: holdDuration,
    );
  }

  @override
  Future<bool> releaseReservation(String reservationId) async {
    return _dataSource.releaseReservation(reservationId);
  }

  @override
  Future<bool> convertReservation(String reservationId, String orderId) async {
    return _dataSource.convertReservation(reservationId, orderId);
  }

  @override
  Future<bool> updateStock({
    required String variantId,
    required int newQuantity,
    required String sellerId,
  }) async {
    return _dataSource.updateStock(
      variantId: variantId,
      newQuantity: newQuantity,
      sellerId: sellerId,
    );
  }
}
