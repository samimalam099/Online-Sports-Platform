import 'package:flutter/material.dart';
import '../../../../core/widgets/placeholder_page.dart';

class PlaceDetailPlaceholderPage extends StatelessWidget {
  final String placeId;

  const PlaceDetailPlaceholderPage({super.key, required this.placeId});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: 'Facility Overview',
      routeName: '/place/$placeId',
      paramId: placeId,
    );
  }
}
