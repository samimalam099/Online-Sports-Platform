import '../entities/shipment.dart';
import '../entities/shipping_address.dart';

class ShippingRate {
  final String providerId;
  final String providerName;
  final int rateInPaise;
  final int estimatedDays;

  const ShippingRate({
    required this.providerId,
    required this.providerName,
    required this.rateInPaise,
    required this.estimatedDays,
  });

  double get rateInRupees => rateInPaise / 100.0;
}

abstract class ShippingService {
  Future<List<ShippingRate>> getRates(
      ShippingAddress destinationAddress, int totalWeightGrams);
  Future<Shipment> createShipment({
    required String orderId,
    required String providerId,
    required ShippingAddress destinationAddress,
  });
  Future<Shipment?> trackShipment(String trackingNumber);
  Future<bool> cancelShipment(String shipmentId);
}
