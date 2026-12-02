import 'package:flutter/material.dart';
import '../../../../core/widgets/placeholder_page.dart';

import '../../../../core/localization/app_localizations.dart';
class PlaceDetailPlaceholderPage extends StatelessWidget {
  final String placeId;

  const PlaceDetailPlaceholderPage({super.key, required this.placeId});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: context.tr('Facility Overview'),
      routeName: '/place/$placeId',
      paramId: placeId,
    );
  }
}
