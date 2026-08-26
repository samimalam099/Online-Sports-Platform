import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../sports/presentation/widgets/search_bar_widget.dart';
import '../providers/sports_place_providers.dart';
import '../widgets/location_permission_banner.dart';
import '../widgets/map_filter_bar.dart';
import '../widgets/map_view_widget.dart';
import '../widgets/place_card_widget.dart';
import '../widgets/place_preview_sheet.dart';

class MapDiscoveryPage extends ConsumerStatefulWidget {
  const MapDiscoveryPage({super.key});

  @override
  ConsumerState<MapDiscoveryPage> createState() => _MapDiscoveryPageState();
}

class _MapDiscoveryPageState extends ConsumerState<MapDiscoveryPage> {
  bool _showPermissionBanner = true;

  @override
  Widget build(BuildContext context) {
    final placesAsync = ref.watch(nearbyPlacesProvider);
    final mode = ref.watch(mapDisplayModeProvider);
    final selectedPlace = ref.watch(selectedPlaceProvider);
    final radius = ref.watch(selectedRadiusProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Nearby Facilities'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar & Filter Controls
            Padding(
              padding: AppSpacing.insetAllMd,
              child: Column(
                children: [
                  SearchBarWidget(
                    hintText: 'Search academy, ground or coach in India...',
                    onChanged: (val) {
                      ref.read(placeSearchQueryProvider.notifier).state = val;
                    },
                  ),
                  AppSpacing.gapSm,
                  const MapFilterBar(),
                ],
              ),
            ),

            if (_showPermissionBanner)
              LocationPermissionBanner(
                onAllow: () {
                  setState(() => _showPermissionBanner = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Location permission granted. Showing sports facilities near Jaipur.')),
                  );
                },
              ),

            // Content Area (Map or List View)
            Expanded(
              child: Stack(
                children: [
                  placesAsync.when(
                    data: (places) {
                      if (places.isEmpty) {
                        return AppEmptyView(
                          title: 'No Facilities Found',
                          subtitle:
                              'No sports facilities found within ${radius.toInt()} km.',
                          icon: Icons.stadium_outlined,
                          actionText: 'Increase Search Radius',
                          onAction: () {
                            ref.read(selectedRadiusProvider.notifier).state =
                                25.0;
                          },
                        );
                      }

                      if (mode == MapDisplayMode.map) {
                        return MapViewWidget(places: places);
                      }

                      // List View sorted by distance
                      return ListView.separated(
                        padding: AppSpacing.insetAllMd,
                        itemCount: places.length,
                        separatorBuilder: (_, __) => AppSpacing.gapSm,
                        itemBuilder: (ctx, i) =>
                            PlaceCardWidget(place: places[i]),
                      );
                    },
                    loading: () => const AppLoading(
                        message: 'Locating nearby sports facilities...'),
                    error: (err, _) => AppErrorView(message: err.toString()),
                  ),

                  // Marker Preview Bottom Sheet Overlay
                  if (mode == MapDisplayMode.map && selectedPlace != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: PlacePreviewSheet(place: selectedPlace),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
