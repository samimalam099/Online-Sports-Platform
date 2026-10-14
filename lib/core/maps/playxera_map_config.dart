import 'package:latlong2/latlong.dart';

enum PlayxeraMapType {
  googleStreets,
  googleSatellite,
  openStreetMap,
}

abstract class PlayxeraMapConfig {
  /// Default center coordinates (Centroid of registered grounds / Jaipur, Rajasthan)
  static const LatLng defaultCenter = LatLng(26.8920, 75.8050);
  static const double defaultZoom = 13.0;
  static const double detailZoom = 15.0;

  /// Google Maps standard streets raster tile URL template
  static const String googleStreetsTileUrl =
      'https://{s}.google.com/vt/lyrs=m&x={x}&y={y}&z={z}';

  /// Google Maps satellite + labels hybrid raster tile URL template
  static const String googleSatelliteTileUrl =
      'https://{s}.google.com/vt/lyrs=y&x={x}&y={y}&z={z}';

  /// High-reliability fallback OpenStreetMap tile URL template
  static const String openStreetMapTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Subdomains for Google Maps tile load-balancing
  static const List<String> googleSubdomains = ['mt0', 'mt1', 'mt2', 'mt3'];

  /// Package User-Agent for standard tile usage
  static const String userAgentPackage = 'com.playxera.app';

  /// Get tile URL based on map type
  static String getTileUrl(PlayxeraMapType type) {
    switch (type) {
      case PlayxeraMapType.googleStreets:
        return googleStreetsTileUrl;
      case PlayxeraMapType.googleSatellite:
        return googleSatelliteTileUrl;
      case PlayxeraMapType.openStreetMap:
        return openStreetMapTileUrl;
    }
  }

  /// Get subdomains based on map type
  static List<String> getSubdomains(PlayxeraMapType type) {
    if (type == PlayxeraMapType.openStreetMap) {
      return const ['a', 'b', 'c'];
    }
    return googleSubdomains;
  }
}
