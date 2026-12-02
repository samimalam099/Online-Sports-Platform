import 'package:flutter/material.dart';
import '../../../../core/widgets/placeholder_page.dart';

import '../../../../core/localization/app_localizations.dart';
class AcademyJoinPage extends StatelessWidget {
  final String academyId;

  const AcademyJoinPage({super.key, required this.academyId});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: context.tr('Academy Admission'),
      routeName: '/academy/$academyId/join',
      paramId: academyId,
    );
  }
}
