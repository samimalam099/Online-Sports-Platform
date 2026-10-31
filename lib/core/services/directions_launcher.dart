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
    String? destinationAddress,
    String travelMode = 'driving',
  }) async {
    final bool hasPreciseCoords = (destinationLat != 0.0 && destinationLng != 0.0) &&
        !(destinationLat == 26.9124 && destinationLng == 75.7873 && (destinationAddress?.isNotEmpty ?? false));

    final String query = (destinationAddress != null && destinationAddress.trim().isNotEmpty)
        ? (destinationTitle != null && destinationTitle.trim().isNotEmpty && !destinationAddress.toLowerCase().contains(destinationTitle.toLowerCase())
            ? '$destinationTitle, $destinationAddress'
            : destinationAddress.trim())
        : (destinationTitle ?? '$destinationLat,$destinationLng');

    final modeParam = travelMode == 'walking'
        ? 'w'
        : (travelMode == 'two_wheeler' ? 'b' : 'd');

    // 1. Native Google Maps Navigation Intent (turn-by-turn route directly in app)
    final intentUri = Uri.parse(
      hasPreciseCoords
          ? 'google.navigation:q=$destinationLat,$destinationLng&mode=$modeParam'
          : 'google.navigation:q=${Uri.encodeComponent(query)}&mode=$modeParam',
    );

    // 2. Android Universal Geo Intent (opens Google Maps / Navigation app)
    final geoUri = Uri.parse(
      hasPreciseCoords
          ? 'geo:$destinationLat,$destinationLng?q=$destinationLat,$destinationLng(${Uri.encodeComponent(destinationTitle ?? 'Destination')})'
          : 'geo:0,0?q=${Uri.encodeComponent(query)}',
    );

    // 3. Web & Universal Google Maps Route URL (works on all Android/iOS/Browsers)
    final destParam = hasPreciseCoords ? '$destinationLat,$destinationLng' : Uri.encodeComponent(query);
    final googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$destParam&travelmode=$travelMode',
    );

    try {
      if (await canLaunchUrl(intentUri)) {
        return await launchUrl(intentUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}

    try {
      if (await canLaunchUrl(geoUri)) {
        return await launchUrl(geoUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}

    try {
      if (await canLaunchUrl(googleMapsUrl)) {
        return await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}

    return false;
  }
}
