import 'package:flutter/material.dart';
import '../../../../../core/widgets/placeholder_page.dart';

import '../../../../../core/localization/app_localizations.dart';
class SellerDashboardPage extends StatelessWidget {
  const SellerDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: context.tr('Sports Product Seller Dashboard'),
      routeName: '/dashboard/seller',
    );
  }
}
