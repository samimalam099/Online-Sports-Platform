import 'package:flutter/material.dart';
import '../../../../../core/widgets/placeholder_page.dart';

import '../../../../../core/localization/app_localizations.dart';
class OrganizerDashboardPage extends StatelessWidget {
  const OrganizerDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: context.tr('Tournament Organizer Dashboard'),
      routeName: '/dashboard/organizer',
    );
  }
}
