import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'colors.dart';

/// Manrope-based text hierarchy with Material fallback.
abstract final class AppTypography {
  static const double _fontSizeHeading = 32;
  static const double _fontSizeSubheading = 20;
  static const double _fontSizeBody = 16;
  static const double _fontSizeCaption = 12;

  static TextStyle get heading =>
      GoogleFonts.manrope(fontSize: _fontSizeHeading, fontWeight: FontWeight.w700, color: AppColors.black);

  static TextStyle get subheading =>
      GoogleFonts.manrope(fontSize: _fontSizeSubheading, fontWeight: FontWeight.w600, color: AppColors.black);

  static TextStyle get body =>
      GoogleFonts.manrope(fontSize: _fontSizeBody, fontWeight: FontWeight.w500, color: AppColors.black);

  static TextStyle get caption =>
      GoogleFonts.manrope(fontSize: _fontSizeCaption, fontWeight: FontWeight.w500, color: AppColors.black);
}
