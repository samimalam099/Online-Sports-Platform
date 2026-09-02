import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/navigation_utils.dart';

class AppScaffold extends StatelessWidget {
  final String? title;
  final Widget? titleWidget;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool showAppBar;
  final bool centerTitle;
  final Widget? leading;
  final String fallbackRoute;
  final bool automaticallyImplyLeading;

  const AppScaffold({
    super.key,
    this.title,
    this.titleWidget,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.showAppBar = true,
    this.centerTitle = false,
    this.leading,
    this.fallbackRoute = '/home',
    this.automaticallyImplyLeading = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget? effectiveLeading = leading;

    if (effectiveLeading == null && automaticallyImplyLeading) {
      if (context.canPop()) {
        effectiveLeading = AppBackButton(fallbackRoute: fallbackRoute);
      }
    }

    return Scaffold(
      appBar: showAppBar
          ? AppBar(
              title: titleWidget ?? (title != null ? Text(title!) : null),
              actions: actions,
              centerTitle: centerTitle,
              leading: effectiveLeading,
            )
          : null,
      body: SafeArea(child: body),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
