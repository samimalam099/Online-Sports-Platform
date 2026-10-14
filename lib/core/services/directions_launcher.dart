import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../maps/live_directions_sheet.dart';

abstract class DirectionsLauncher {
  /// Opens the in-app Ride-Hailing style Live Directions & Route Preview Sheet (Ola / Uber / Rapido style)
  static void openRideHailingDirections(
    BuildContext context, {
    required double destinationLat,
    required double destinationLng,
    required String destinationTitle,
    String? destinationAddress,
    String? sport,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => LiveDirectionsSheet(
        destinationLat: destinationLat,
        destinationLng: destinationLng,
        destinationTitle: destinationTitle,
        destinationAddress: destinationAddress,
        sport: sport,
      ),
    );
  }

  /// Direct launch into Google Maps turn-by-turn navigation or web directions
  static Future<bool> launchDirections({
    required double destinationLat,
    required double destinationLng,
    String? destinationTitle,
    String travelMode = 'driving',
  }) async {
    // 1. Try Google Navigation Native App Intent
    final intentUri = Uri.parse(
      'google.navigation:q=$destinationLat,$destinationLng&mode=${travelMode == 'walking' ? 'w' : (travelMode == 'two_wheeler' ? 'b' : 'd')}',
    );

    // 2. Web fallback
    final googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$destinationLat,$destinationLng&travelmode=$travelMode',
    );

    try {
      if (await canLaunchUrl(intentUri)) {
        return await launchUrl(intentUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}

    if (await canLaunchUrl(googleMapsUrl)) {
      return await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else {
      return false;
    }
  }
}
