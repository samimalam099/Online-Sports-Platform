import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/return_request.dart';
import '../../domain/repositories/return_repository.dart';
import '../datasources/marketplace_local_data_source.dart';

class ReturnRepositoryImpl implements ReturnRepository {
  final MarketplaceLocalDataSource _dataSource;

  ReturnRepositoryImpl(this._dataSource);

  @override
  Future<ReturnRequest> requestReturn({
    required String orderId,
    required String orderItemId,
    required String userId,
    required String reason,
    required int refundAmountInPaise,
  }) async {
    return _dataSource.requestReturn(
      orderId: orderId,
      orderItemId: orderItemId,
      userId: userId,
      reason: reason,
      refundAmountInPaise: refundAmountInPaise,
    );
  }

  @override
  Future<ReturnRequest?> getReturnById(String returnId) async {
    return _dataSource.getReturnById(returnId);
  }

  @override
  Future<List<ReturnRequest>> getUserReturns(String userId) async {
    return _dataSource.getUserReturns(userId);
  }

  @override
  Future<List<ReturnRequest>> getSellerReturns(String sellerId) async {
    return _dataSource.getSellerReturns(sellerId);
  }

  @override
  Future<ReturnRequest> updateReturnStatus({
    required String returnId,
    required ReturnStatus status,
    required String actorId,
  }) async {
    return _dataSource.updateReturnStatus(
      returnId: returnId,
      status: status,
      actorId: actorId,
    );
  }
}
