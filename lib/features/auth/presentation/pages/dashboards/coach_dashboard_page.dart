import 'package:flutter/material.dart';
import '../../../../../core/widgets/placeholder_page.dart';

import '../../../../../core/localization/app_localizations.dart';
class CoachDashboardPage extends StatelessWidget {
  const CoachDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: context.tr('Coach Management Dashboard'),
      routeName: '/dashboard/coach',
    );
  }
}
