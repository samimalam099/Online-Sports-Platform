import 'package:flutter/material.dart';

abstract class AppShadows {
  // Sportzon Shadow System (0px 2px 6px, 0px 4px 20px, 0px 10px 30px)
  static final List<BoxShadow> soft = [
    const BoxShadow(
      color: Color.fromRGBO(15, 23, 42, 0.04),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  static final List<BoxShadow> medium = [
    const BoxShadow(
      color: Color.fromRGBO(15, 23, 42, 0.06),
      blurRadius: 20,
      offset: Offset(0, 4),
    ),
  ];

  static final List<BoxShadow> elevated = [
    const BoxShadow(
      color: Color.fromRGBO(15, 23, 42, 0.08),
      blurRadius: 30,
      offset: Offset(0, 10),
    ),
  ];

  static final List<BoxShadow> primaryGlow = [
    const BoxShadow(
      color: Color.fromRGBO(14, 57, 91, 0.20),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];
}
