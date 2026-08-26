import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/marketplace/data/services/mock_shipping_service.dart';
import 'package:sports_platform/features/marketplace/domain/entities/marketplace_enums.dart';
import 'package:sports_platform/features/marketplace/domain/entities/shipping_address.dart';

void main() {
  group('Shipping Abstraction & Shipment Tracking Tests', () {
    late MockShippingService service;
    late ShippingAddress address;

    setUp(() {
      service = MockShippingService();
      address = const ShippingAddress(
        id: 'addr_1',
        userId: 'user_1',
        name: 'Rahul Sharma',
        phone: '+919876543210',
        addressLine1: '42 Sports Enclave',
        city: 'Jaipur',
        state: 'Rajasthan',
        postalCode: '302001',
        isDefault: true,
      );
    });

    test('getRates calculates standard and express shipping rates', () async {
      final rates = await service.getRates(address, 1200);
      expect(rates.length, equals(2));

      final standard = rates.firstWhere((r) => r.providerId == 'ship_standard');
      expect(standard.rateInPaise, equals(4900));
      expect(standard.rateInRupees, equals(49.0));

      final express = rates.firstWhere((r) => r.providerId == 'ship_express');
      expect(express.rateInPaise, equals(9900));
      expect(express.rateInRupees, equals(99.0));
    });

    test(
        'createShipment generates shipment with tracking number and packed status',
        () async {
      final shipment = await service.createShipment(
        orderId: 'ord_5001',
        providerId: 'ship_express',
        destinationAddress: address,
      );

      expect(shipment.orderId, equals('ord_5001'));
      expect(shipment.trackingNumber, startsWith('TRK'));
      expect(shipment.status, equals(ShipmentStatus.packed));
    });

    test('trackShipment retrieves active shipment status', () async {
      final shipment = await service.createShipment(
        orderId: 'ord_5002',
        providerId: 'ship_standard',
        destinationAddress: address,
      );

      final tracked = await service.trackShipment(shipment.trackingNumber);
      expect(tracked, isNotNull);
      expect(tracked!.id, equals(shipment.id));
      expect(tracked.status, equals(ShipmentStatus.packed));
    });
  });
}
