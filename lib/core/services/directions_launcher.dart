import 'package:url_launcher/url_launcher.dart';

abstract class DirectionsLauncher {
  static Future<bool> launchDirections({
    required double destinationLat,
    required double destinationLng,
    String? destinationTitle,
  }) async {
    final googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$destinationLat,$destinationLng',
    );

    if (await canLaunchUrl(googleMapsUrl)) {
      return await launchUrl(googleMapsUrl,
          mode: LaunchMode.externalApplication);
    } else {
      return false;
    }
  }
}
