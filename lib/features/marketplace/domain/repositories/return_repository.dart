import '../entities/marketplace_enums.dart';
import '../entities/return_request.dart';

abstract class ReturnRepository {
  Future<ReturnRequest> requestReturn({
    required String orderId,
    required String orderItemId,
    required String userId,
    required String reason,
    required int refundAmountInPaise,
  });
  Future<ReturnRequest?> getReturnById(String returnId);
  Future<List<ReturnRequest>> getUserReturns(String userId);
  Future<List<ReturnRequest>> getSellerReturns(String sellerId);
  Future<ReturnRequest> updateReturnStatus({
    required String returnId,
    required ReturnStatus status,
    required String actorId,
  });
}
