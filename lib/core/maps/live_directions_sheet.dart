import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../services/location_service.dart';
import 'directions_service.dart';
import 'playxera_map_markers.dart';
import 'playxera_unified_map.dart';

class LiveDirectionsSheet extends StatefulWidget {
  final double destinationLat;
  final double destinationLng;
  final String destinationTitle;
  final String? destinationAddress;
  final String? sport;

  const LiveDirectionsSheet({
    super.key,
    required this.destinationLat,
    required this.destinationLng,
    required this.destinationTitle,
    this.destinationAddress,
    this.sport,
  });

  @override
  State<LiveDirectionsSheet> createState() => _LiveDirectionsSheetState();
}

class _LiveDirectionsSheetState extends State<LiveDirectionsSheet> {
  final MapController _mapController = MapController();
  final DirectionsService _directionsService = DirectionsService();
  final LocationService _locationService = AppLocationServiceImpl();

  LatLng? _userLocation;
  late LatLng _destinationLocation;
  TravelMode _selectedMode = TravelMode.driving;

  bool _isLoadingRoute = true;
  RouteResult? _routeResult;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _destinationLocation = LatLng(widget.destinationLat, widget.destinationLng);
    _initUserLocationAndRoute();
  }

  Future<void> _initUserLocationAndRoute() async {
    setState(() {
      _isLoadingRoute = true;
      _errorMessage = null;
    });

    try {
      final locData = await _locationService.getCurrentLocation();
      if (locData.latitude != null && locData.longitude != null) {
        _userLocation = LatLng(locData.latitude!, locData.longitude!);
      }
    } catch (e) {
      debugPrint('[LiveDirectionsSheet] Could not get GPS location: $e');
    }

    // Fallback origin if GPS unavailable: ~2.5km offset from destination for preview
    _userLocation ??= LatLng(
      widget.destinationLat - 0.02,
      widget.destinationLng - 0.02,
    );

    await _fetchRoute();
  }

  Future<void> _fetchRoute() async {
    if (_userLocation == null) return;

    setState(() => _isLoadingRoute = true);

    try {
      final result = await _directionsService.getRoute(
        origin: _userLocation!,
        destination: _destinationLocation,
        mode: _selectedMode,
      );

      if (mounted) {
        setState(() {
          _routeResult = result;
          _isLoadingRoute = false;
        });

        // Fit map bounds to show both origin and destination comfortably
        _fitRouteBounds();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingRoute = false;
          _errorMessage = 'Failed to load route: $e';
        });
      }
    }
  }

  void _fitRouteBounds() {
    if (_userLocation == null) return;
    try {
      final bounds = LatLngBounds.fromPoints([_userLocation!, _destinationLocation]);
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(40),
        ),
      );
    } catch (_) {}
  }

  Future<void> _startTurnByTurnNavigation() async {
    // Mode parameter for Google Navigation intent: 'd' for driving, 'b' for bicycling / two-wheeler, 'w' for walking
    final modeParam = _selectedMode == TravelMode.walking
        ? 'w'
        : (_selectedMode == TravelMode.twoWheeler ? 'b' : 'd');

    // 1. Try native Google Maps Turn-by-Turn Navigation Intent URI
    final intentUri = Uri.parse(
      'google.navigation:q=${widget.destinationLat},${widget.destinationLng}&mode=$modeParam',
    );

    // 2. Direct web/app Google Maps Directions URL fallback
    final travelMode = _selectedMode == TravelMode.walking
        ? 'walking'
        : (_selectedMode == TravelMode.twoWheeler ? 'two_wheeler' : 'driving');
    final originParam = _userLocation != null ? '${_userLocation!.latitude},${_userLocation!.longitude}' : '';
    final webUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&origin=$originParam&destination=${widget.destinationLat},${widget.destinationLng}&travelmode=$travelMode',
    );

    final geoUri = Uri.parse(
      'geo:${widget.destinationLat},${widget.destinationLng}?q=${widget.destinationLat},${widget.destinationLng}(${Uri.encodeComponent(widget.destinationTitle)})',
    );

    try {
      if (await canLaunchUrl(intentUri)) {
        await launchUrl(intentUri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {}

    try {
      if (await canLaunchUrl(geoUri)) {
        await launchUrl(geoUri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {}

    // Fallback to standard Google Maps URL
    try {
      final launched = await launchUrl(webUrl, mode: LaunchMode.externalApplication);
      if (launched) return;
    } catch (_) {}

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps navigation app')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[];
    if (_userLocation != null) {
      markers.add(PlayxeraMapMarkers.userLocationMarker(position: _userLocation!));
    }
    markers.add(
      PlayxeraMapMarkers.destinationGroundMarker(
        position: _destinationLocation,
        title: widget.destinationTitle,
        isSelected: true,
      ),
    );

    final polylines = <Polyline>[];
    if (_routeResult != null && _routeResult!.polylinePoints.isNotEmpty) {
      polylines.add(
        Polyline(
          points: _routeResult!.polylinePoints,
          strokeWidth: 5.0,
          color: AppColors.primary,
        ),
      );
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Handle & Header
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8, left: 16, right: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.navigation_rounded, color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ride to Ground',
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                        Text(
                          widget.destinationTitle,
                          style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1),

          // Upper Half: Google Map View with Route
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                PlayxeraUnifiedMap(
                  controller: _mapController,
                  initialCenter: _destinationLocation,
                  initialZoom: 14.0,
                  markers: markers,
                  polylines: polylines,
                  userLocation: _userLocation,
                  showControls: true,
                  onRecenterUser: _fitRouteBounds,
                ),
                if (_isLoadingRoute)
                  Container(
                    color: Colors.black12,
                    child: const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    ),
                  ),
              ],
            ),
          ),

          // Lower Half: Ride-Hailing Navigation Dashboard (Ola / Uber / Rapido Style)
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Travel Mode Selector Tabs
                  Row(
                    children: [
                      _buildModeChip(TravelMode.driving, Icons.directions_car_rounded, 'Drive'),
                      const SizedBox(width: 8),
                      _buildModeChip(TravelMode.twoWheeler, Icons.two_wheeler_rounded, 'Bike'),
                      const SizedBox(width: 8),
                      _buildModeChip(TravelMode.walking, Icons.directions_walk_rounded, 'Walk'),
                    ],
                  ),

                  // Route Stats Banner (ETA & Distance)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _routeResult?.durationText ?? '-- min',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.success,
                                  ),
                                ),
                                Row(
                                  children: [
                                    const Icon(Icons.route_rounded, size: 14, color: AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                    Text(
                                      _routeResult?.distanceText ?? '-- km',
                                      style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: Colors.green.shade300),
                                      ),
                                      child: Text(
                                        'Fastest Route',
                                        style: TextStyle(
                                          color: Colors.green.shade800,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        // Destination mini info
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  widget.destinationTitle,
                                  style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.end,
                                ),
                                if (widget.destinationAddress != null)
                                  Text(
                                    widget.destinationAddress!,
                                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.orange, fontSize: 11),
                        textAlign: TextAlign.center,
                      ),
                    ),

                  // Big Navigation Button (Ola / Uber style)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _startTurnByTurnNavigation,
                      icon: const Icon(Icons.navigation_rounded, color: Colors.white, size: 22),
                      label: const Text(
                        'Start Turn-by-Turn Navigation',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeChip(TravelMode mode, IconData icon, String label) {
    final isSelected = _selectedMode == mode;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          if (_selectedMode != mode) {
            setState(() => _selectedMode = mode);
            _fetchRoute();
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.12) : AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: isSelected ? AppColors.primary : AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
