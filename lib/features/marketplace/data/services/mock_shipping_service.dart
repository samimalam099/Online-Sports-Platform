import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/shipment.dart';
import '../../domain/entities/shipping_address.dart';
import '../../domain/services/shipping_service.dart';

class MockShippingService implements ShippingService {
  final List<Shipment> _shipments = [];

  @override
  Future<List<ShippingRate>> getRates(
    ShippingAddress destinationAddress,
    int totalWeightGrams,
  ) async {
    // Basic rates in paise (₹49 standard, ₹99 express)
    return const [
      ShippingRate(
        providerId: 'ship_standard',
        providerName: 'Standard Courier (3-5 Days)',
        rateInPaise: 4900,
        estimatedDays: 4,
      ),
      ShippingRate(
        providerId: 'ship_express',
        providerName: 'Express Air Courier (1-2 Days)',
        rateInPaise: 9900,
        estimatedDays: 2,
      ),
    ];
  }

  @override
  Future<Shipment> createShipment({
    required String orderId,
    required String providerId,
    required ShippingAddress destinationAddress,
  }) async {
    final now = DateTime.now();
    final shipment = Shipment(
      id: 'ship_${now.millisecondsSinceEpoch}',
      orderId: orderId,
      provider: providerId == 'ship_express'
          ? 'Express Courier'
          : 'Standard Logistics',
      trackingNumber: 'TRK${now.millisecondsSinceEpoch}',
      status: ShipmentStatus.packed,
      estimatedDelivery: now.add(const Duration(days: 3)),
      createdAt: now,
    );
    _shipments.add(shipment);
    return shipment;
  }

  @override
  Future<Shipment?> trackShipment(String trackingNumber) async {
    try {
      return _shipments.firstWhere((s) => s.trackingNumber == trackingNumber);
    } catch (_) {
      // Fallback synthetic shipment if tracking mock not in memory
      final now = DateTime.now();
      return Shipment(
        id: 'ship_mock',
        orderId: 'ord_mock',
        provider: 'SpeedPost India',
        trackingNumber: trackingNumber,
        status: ShipmentStatus.inTransit,
        estimatedDelivery: now.add(const Duration(days: 2)),
        createdAt: now.subtract(const Duration(days: 1)),
      );
    }
  }

  @override
  Future<bool> cancelShipment(String shipmentId) async {
    _shipments.removeWhere((s) => s.id == shipmentId);
    return true;
  }
}
