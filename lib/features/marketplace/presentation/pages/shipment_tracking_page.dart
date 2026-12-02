import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/shipment.dart';
import '../providers/marketplace_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class ShipmentTrackingPage extends ConsumerWidget {
  final String trackingNumber;

  const ShipmentTrackingPage({
    super.key,
    required this.trackingNumber,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shippingService = ref.watch(shippingServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Shipment Tracking')),
      ),
      body: FutureBuilder<Shipment?>(
        future: shippingService.trackShipment(trackingNumber),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final shipment = snapshot.data;
          if (shipment == null) {
            return Center(child: Text(context.tr('Tracking information not found.')));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              shipment.provider,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            Chip(
                              label: Text(
                                shipment.status.name.toUpperCase(),
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12),
                              ),
                              backgroundColor: _getStatusColor(shipment.status),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(context.tr('Tracking Number: {trackingNumber}', {'trackingNumber': '${shipment.trackingNumber}'}),
                            style: const TextStyle(color: Colors.grey)),
                        if (shipment.estimatedDelivery != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            context.tr('Estimated Delivery: {day}/{month}/{year}', {'day': '${shipment.estimatedDelivery!.day}', 'month': '${shipment.estimatedDelivery!.month}', 'year': '${shipment.estimatedDelivery!.year}'}),
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.green),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  context.tr('Tracking Timeline'),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildTimelineStep(
                    'Packed',
                    'Item inspected and securely packed',
                    shipment.status.index >= ShipmentStatus.packed.index),
                _buildTimelineStep(
                    'Shipped',
                    'Handed over to delivery courier partner',
                    shipment.status.index >= ShipmentStatus.shipped.index),
                _buildTimelineStep(
                    'In Transit',
                    'Package arrived at sorting hub',
                    shipment.status.index >= ShipmentStatus.inTransit.index),
                _buildTimelineStep(
                    'Out for Delivery',
                    'Courier executive assigned for doorstep delivery',
                    shipment.status.index >=
                        ShipmentStatus.outForDelivery.index),
                _buildTimelineStep(
                    'Delivered',
                    'Package delivered successfully',
                    shipment.status.index >= ShipmentStatus.delivered.index),
              ],
            ),
          );
        },
      ),
    );
  }

  Color _getStatusColor(ShipmentStatus status) {
    switch (status) {
      case ShipmentStatus.delivered:
        return Colors.green;
      case ShipmentStatus.outForDelivery:
      case ShipmentStatus.inTransit:
        return Colors.blue;
      case ShipmentStatus.shipped:
      case ShipmentStatus.packed:
        return Colors.orange;
      case ShipmentStatus.returned:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildTimelineStep(
      String title, String description, bool isCompleted) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isCompleted ? Colors.green : Colors.grey,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isCompleted ? Colors.black : Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
