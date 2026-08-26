import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../domain/services/deep_link_service.dart';

class DeepLinkServiceImpl implements DeepLinkService {
  @override
  DeepLinkDestination? parse(String deepLinkUri) {
    try {
      final uri = Uri.parse(deepLinkUri);

      // Handle custom scheme "sports://"
      if (uri.scheme == 'sports') {
        final host =
            uri.host; // e.g. "match", "tournament", "order", "video-analysis"
        final pathSegments = uri.pathSegments;
        final id = pathSegments.isNotEmpty ? pathSegments.first : '';

        switch (host) {
          case 'match':
            return DeepLinkDestination(
              routePath: AppRoutes.matchDetail.replaceAll(':id', id),
            );
          case 'tournament':
            return DeepLinkDestination(
              routePath: AppRoutes.tournamentDetail.replaceAll(':id', id),
            );
          case 'coach-booking':
            return DeepLinkDestination(
              routePath: AppRoutes.coachBookingDetail.replaceAll(':id', id),
            );
          case 'order':
            return DeepLinkDestination(
              routePath: AppRoutes.orderDetail.replaceAll(':id', id),
            );
          case 'video-analysis':
            return DeepLinkDestination(
              routePath: AppRoutes.videoAnalysisReport.replaceAll(':id', id),
            );
          case 'academy':
            return DeepLinkDestination(
              routePath: AppRoutes.academyDetail.replaceAll(':id', id),
            );
          case 'ground':
            return DeepLinkDestination(
              routePath: AppRoutes.groundDetail.replaceAll(':id', id),
            );
          default:
            return const DeepLinkDestination(
                routePath: AppRoutes.notifications);
        }
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  void navigate(BuildContext context, String deepLinkUri) {
    final destination = parse(deepLinkUri);
    if (destination != null) {
      context.push(destination.routePath);
    }
  }
}
