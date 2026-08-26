import 'package:flutter/material.dart';
import '../../../../core/widgets/placeholder_page.dart';

class AcademyJoinPage extends StatelessWidget {
  final String academyId;

  const AcademyJoinPage({super.key, required this.academyId});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: 'Academy Admission',
      routeName: '/academy/$academyId/join',
      paramId: academyId,
    );
  }
}
