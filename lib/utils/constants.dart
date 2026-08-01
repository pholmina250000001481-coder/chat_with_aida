import 'package:flutter/material.dart';

/// Shared layout, spacing, border, shadow and animation constants.
abstract final class AppConstants {
  static const double borderWidth = 4;
  static const double radius = 20;
  static const double headerHeight = 72;

  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 12;
  static const double spacingLg = 16;
  static const double spacingXl = 20;
  static const double spacingXxl = 24;

  static const double messageMaxWidthFactor = 0.75;
  static const double messagePadding = 18;
  static const double messageGap = 20;

  static const int composerMaxLines = 6;

  static const Offset hardShadowOffset = Offset(8, 8);

  static const Duration animationDuration = Duration(milliseconds: 200);
  static const Duration mockResponseDelay = Duration(milliseconds: 1400);
}
