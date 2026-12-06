import 'package:flutter/material.dart';

abstract class AppShadows {
  // PlayXera High-Performance Shadow System (Light 4px-10px blur for 60fps smooth scrolling)
  static final List<BoxShadow> soft = [
    const BoxShadow(
      color: Color.fromRGBO(15, 23, 42, 0.04),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  static final List<BoxShadow> medium = [
    const BoxShadow(
      color: Color.fromRGBO(15, 23, 42, 0.05),
      blurRadius: 8,
      offset: Offset(0, 3),
    ),
  ];

  static final List<BoxShadow> elevated = [
    const BoxShadow(
      color: Color.fromRGBO(15, 23, 42, 0.07),
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];

  static final List<BoxShadow> primaryGlow = [
    const BoxShadow(
      color: Color.fromRGBO(14, 57, 91, 0.12),
      blurRadius: 8,
      offset: Offset(0, 3),
    ),
  ];
}
