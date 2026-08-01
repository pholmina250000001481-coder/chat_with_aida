import 'package:flutter/material.dart';

/// AIDA's Neo-Brutalist color palette (flat, vibrant colors).
abstract final class AppColors {
  /// When true, the app renders in dark mode.
  static bool dark = false;

  static Color get background =>
      dark ? const Color(0xFF12141F) : const Color(0xFFEAF2FF);
  static Color get white =>
      dark ? const Color(0xFF1E2230) : const Color(0xFFFFFFFF);
  static Color get cream =>
      dark ? const Color(0xFF2A2E3D) : const Color(0xFFFFF8EC);
  static const Color primaryRed = Color(0xFFFF4B4B);
  static const Color yellow = Color(0xFFFFD84D);
  static Color get black =>
      dark ? const Color(0xFFEDF0F7) : const Color(0xFF222222);
  static const Color success = Color(0xFF6BD66B);
}
