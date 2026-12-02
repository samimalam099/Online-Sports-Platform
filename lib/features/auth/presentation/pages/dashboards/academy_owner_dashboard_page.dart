import 'package:flutter/material.dart';
import '../../../../../core/widgets/placeholder_page.dart';

import '../../../../../core/localization/app_localizations.dart';
class AcademyOwnerDashboardPage extends StatelessWidget {
  const AcademyOwnerDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: context.tr('Academy Owner Dashboard'),
      routeName: '/dashboard/academy-owner',
    );
  }
}
