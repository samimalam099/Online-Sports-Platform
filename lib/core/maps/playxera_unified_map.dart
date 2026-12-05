import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../app/theme/app_colors.dart';
import 'playxera_map_config.dart';

class PlayxeraUnifiedMap extends StatefulWidget {
  final LatLng initialCenter;
  final double initialZoom;
  final List<Marker> markers;
  final List<Polyline> polylines;
  final ValueChanged<LatLng>? onTap;
  final MapController? controller;
  final bool showControls;
  final bool showLayerToggle;
  final LatLng? userLocation;
  final PlayxeraMapType defaultMapType;
  final VoidCallback? onRecenterUser;
  final double controlsBottomOffset;

  const PlayxeraUnifiedMap({
    super.key,
    required this.initialCenter,
    this.initialZoom = 13.5,
    this.markers = const [],
    this.polylines = const [],
    this.onTap,
    this.controller,
    this.showControls = true,
    this.showLayerToggle = true,
    this.userLocation,
    this.defaultMapType = PlayxeraMapType.googleStreets,
    this.onRecenterUser,
    this.controlsBottomOffset = 16.0,
  });

  @override
  State<PlayxeraUnifiedMap> createState() => _PlayxeraUnifiedMapState();
}

class _PlayxeraUnifiedMapState extends State<PlayxeraUnifiedMap> {
  late final MapController _internalController;
  late PlayxeraMapType _currentMapType;

  MapController get _effectiveController => widget.controller ?? _internalController;

  @override
  void initState() {
    super.initState();
    _internalController = MapController();
    _currentMapType = widget.defaultMapType;
  }

  void _zoomIn() {
    final curZoom = _effectiveController.camera.zoom;
    _effectiveController.move(_effectiveController.camera.center, (curZoom + 1).clamp(3.0, 19.0));
  }

  void _zoomOut() {
    final curZoom = _effectiveController.camera.zoom;
    _effectiveController.move(_effectiveController.camera.center, (curZoom - 1).clamp(3.0, 19.0));
  }

  void _recenter() {
    if (widget.userLocation != null) {
      _effectiveController.move(widget.userLocation!, 14.5);
      widget.onRecenterUser?.call();
    } else {
      _effectiveController.move(widget.initialCenter, widget.initialZoom);
    }
  }

  void _toggleMapType() {
    setState(() {
      if (_currentMapType == PlayxeraMapType.googleStreets) {
        _currentMapType = PlayxeraMapType.googleSatellite;
      } else if (_currentMapType == PlayxeraMapType.googleSatellite) {
        _currentMapType = PlayxeraMapType.openStreetMap;
      } else {
        _currentMapType = PlayxeraMapType.googleStreets;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tileUrl = PlayxeraMapConfig.getTileUrl(_currentMapType);
    final subdomains = PlayxeraMapConfig.getSubdomains(_currentMapType);

    return Stack(
      children: [
        FlutterMap(
          mapController: _effectiveController,
          options: MapOptions(
            initialCenter: widget.initialCenter,
            initialZoom: widget.initialZoom,
            onTap: (_, point) => widget.onTap?.call(point),
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all,
            ),
          ),
          children: [
            // Standard Raster Tile Layer (Google Maps Streets, Satellite, or OSM)
            TileLayer(
              urlTemplate: tileUrl,
              subdomains: subdomains,
              userAgentPackageName: PlayxeraMapConfig.userAgentPackage,
              maxZoom: 20,
              maxNativeZoom: 19,
            ),
            // Route Polylines
            if (widget.polylines.isNotEmpty)
              PolylineLayer(
                polylines: widget.polylines,
              ),
            // Markers
            if (widget.markers.isNotEmpty)
              MarkerLayer(
                markers: widget.markers,
              ),
          ],
        ),

        // Controls Overlay
        if (widget.showControls)
          Positioned(
            right: 12,
            bottom: widget.controlsBottomOffset,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Layer Toggle (Satellite / Streets)
                if (widget.showLayerToggle)
                  _buildMapButton(
                    icon: _currentMapType == PlayxeraMapType.googleSatellite
                        ? Icons.map_rounded
                        : Icons.layers_rounded,
                    tooltip: 'Toggle Map Layer',
                    onTap: _toggleMapType,
                  ),
                const SizedBox(height: 8),

                // Recenter / GPS Button
                _buildMapButton(
                  icon: Icons.my_location_rounded,
                  tooltip: 'My Location',
                  iconColor: widget.userLocation != null ? AppColors.primary : Colors.black87,
                  onTap: _recenter,
                ),
                const SizedBox(height: 8),

                // Zoom In
                _buildMapButton(
                  icon: Icons.add,
                  tooltip: 'Zoom In',
                  onTap: _zoomIn,
                ),
                const SizedBox(height: 4),

                // Zoom Out
                _buildMapButton(
                  icon: Icons.remove,
                  tooltip: 'Zoom Out',
                  onTap: _zoomOut,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildMapButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    Color iconColor = Colors.black87,
  }) {
    return Material(
      color: Colors.white,
      elevation: 4,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          child: Icon(icon, color: iconColor, size: 20),
        ),
      ),
    );
  }
}
