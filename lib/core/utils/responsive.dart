import 'package:flutter/material.dart';

class Responsive {
  Responsive._();

  static double width(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static double height(BuildContext context) =>
      MediaQuery.sizeOf(context).height;

  static bool isTablet(BuildContext context) => width(context) >= 600;

  static bool isLargeTablet(BuildContext context) => width(context) >= 900;

  static int gridCrossAxisCount(BuildContext context) {
    if (isLargeTablet(context)) return 4;
    if (isTablet(context)) return 3;
    return 2;
  }

  static double horizontalPadding(BuildContext context) {
    if (isLargeTablet(context)) return 32;
    if (isTablet(context)) return 24;
    return 16;
  }

  /// Lower ratio = taller grid cells, reducing card content overflow.
  static double cardAspectRatio(BuildContext context) {
    if (isLargeTablet(context)) return 0.68;
    if (isTablet(context)) return 0.62;
    return 0.54;
  }
}
