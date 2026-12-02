import 'package:flutter/widgets.dart';
// ignore: depend_on_referenced_packages
import 'package:google_sign_in_web/web_only.dart' as web;

/// Renders Google Identity Services' official Sign-In button on Flutter Web.
Widget buildGoogleSignInWebButton({double? minimumWidth, String? locale}) {
  return web.renderButton(
    configuration: web.GSIButtonConfiguration(
      type: web.GSIButtonType.standard,
      theme: web.GSIButtonTheme.outline,
      size: web.GSIButtonSize.large,
      text: web.GSIButtonText.continueWith,
      shape: web.GSIButtonShape.pill,
      logoAlignment: web.GSIButtonLogoAlignment.center,
      minimumWidth: minimumWidth?.clamp(200.0, 400.0),
      locale: locale,
    ),
  );
}
