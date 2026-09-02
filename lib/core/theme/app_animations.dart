import 'package:flutter/material.dart';

abstract class AppAnimations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);

  static const Curve curveFastOutSlowIn = Curves.fastOutSlowIn;
  static const Curve curveEaseInOut = Curves.easeInOut;
  static const Curve curveBounceOut = Curves.bounceOut;
}
