import 'package:flutter/material.dart';
import '../../../../core/widgets/placeholder_page.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(
      title: 'Splash Screen',
      routeName: '/splash',
    );
  }
}
