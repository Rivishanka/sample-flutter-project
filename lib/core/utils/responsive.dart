import 'package:flutter/material.dart';

class AppResponsive {
  AppResponsive._();

  static const double maxContentWidth = 520;

  static Widget centered(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final contentWidth = width > maxContentWidth ? maxContentWidth : width;
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: contentWidth, child: child),
        );
      },
    );
  }
}

