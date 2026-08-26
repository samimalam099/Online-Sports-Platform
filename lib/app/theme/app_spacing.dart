import 'package:flutter/material.dart';

abstract class AppSpacing {
  static const double xxxs = 2.0;
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;

  // Insets shortcuts
  static const EdgeInsets insetAllXs = EdgeInsets.all(xs);
  static const EdgeInsets insetAllSm = EdgeInsets.all(sm);
  static const EdgeInsets insetAllMd = EdgeInsets.all(md);
  static const EdgeInsets insetAllLg = EdgeInsets.all(lg);
  static const EdgeInsets insetAllXl = EdgeInsets.all(xl);

  static const EdgeInsets insetSymmetricHSm =
      EdgeInsets.symmetric(horizontal: sm);
  static const EdgeInsets insetSymmetricHMd =
      EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets insetSymmetricHLg =
      EdgeInsets.symmetric(horizontal: lg);

  static const EdgeInsets insetSymmetricVSm =
      EdgeInsets.symmetric(vertical: sm);
  static const EdgeInsets insetSymmetricVMd =
      EdgeInsets.symmetric(vertical: md);
  static const EdgeInsets insetSymmetricVLg =
      EdgeInsets.symmetric(vertical: lg);

  // SizedBox gaps
  static const SizedBox gapXs = SizedBox(width: xs, height: xs);
  static const SizedBox gapSm = SizedBox(width: sm, height: sm);
  static const SizedBox gapMd = SizedBox(width: md, height: md);
  static const SizedBox gapLg = SizedBox(width: lg, height: lg);
  static const SizedBox gapXl = SizedBox(width: xl, height: xl);
}
