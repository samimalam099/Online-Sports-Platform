import 'package:flutter/material.dart';
import '../../../../core/widgets/placeholder_page.dart';

import '../../../../core/localization/app_localizations.dart';
class VideoAnalysisPage extends StatelessWidget {
  const VideoAnalysisPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: context.tr('AI Video Performance Analysis'),
      routeName: '/video-analysis',
    );
  }
}
