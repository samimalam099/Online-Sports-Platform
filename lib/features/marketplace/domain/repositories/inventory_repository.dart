import '../entities/inventory_item.dart';
import '../entities/inventory_reservation.dart';

abstract class InventoryRepository {
  Future<InventoryItem?> getInventoryByVariantId(String variantId);
  Future<List<InventoryItem>> getSellerInventory(String sellerId);
  Future<InventoryReservation?> reserveStock({
    required String variantId,
    required int quantity,
    String? orderId,
    Duration holdDuration = const Duration(minutes: 15),
  });
  Future<bool> releaseReservation(String reservationId);
  Future<bool> convertReservation(String reservationId, String orderId);
  Future<bool> updateStock({
    required String variantId,
    required int newQuantity,
    required String sellerId,
  });
}
