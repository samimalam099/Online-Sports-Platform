import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';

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

import '../../../../core/localization/app_localizations.dart';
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
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: context.tr('Back'),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
        title: Text(context.tr('Find Nearby Facilities')),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Controls: Search Bar + 10 km Radius Selector
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Row(
                children: [
                  Expanded(
                    child: SearchBarWidget(
                      hintText: context.tr('Search academy, ground or coach...'),
                      onChanged: (val) {
                        ref.read(placeSearchQueryProvider.notifier).state = val;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  const RadiusSelectorChip(),
                ],
              ),
            ),

            // Second Row: Map | List Toggle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  MapListSegmentControl(),
                ],
              ),
            ),
            const SizedBox(height: 6),

            if (_showPermissionBanner)
              LocationPermissionBanner(
                onAllow: () {
                  setState(() => _showPermissionBanner = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            context.tr('Location permission granted. Showing sports facilities near Jaipur.'))),
                  );
                },
              ),

            // Content Area (MAP VIEW)
            Expanded(
              child: Stack(
                children: [
                  placesAsync.when(
                    data: (places) {
                      if (places.isEmpty) {
                        return AppEmptyView(
                          title: context.tr('No Facilities Found'),
                          subtitle:
                              context.tr('No sports facilities found within {toInt} km.', {'toInt': '${radius.toInt()}'}),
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

                      // List View
                      return ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: places.length,
                        separatorBuilder: (_, __) => AppSpacing.gapSm,
                        itemBuilder: (ctx, i) =>
                            PlaceCardWidget(place: places[i]),
                      );
                    },
                    loading: () => AppLoading(
                        message: context.tr('Locating nearby sports facilities...')),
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

            // Bottom Filter Chips Section (Placed below Map)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  FacilityTypeFilterChips(),
                  SizedBox(height: 6),
                  SportFilterChips(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
