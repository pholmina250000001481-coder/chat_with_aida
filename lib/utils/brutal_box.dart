import 'package:flutter/material.dart';

import '../theme/colors.dart';
import 'constants.dart';

/// Builds the signature Neo-Brutalist surface: thick black border,
/// large radius, flat fill and a hard (blur-free) drop shadow.
BoxDecoration brutalDecoration({Color? color}) {
  return BoxDecoration(
    color: color ?? AppColors.white,
    border: Border.all(color: AppColors.black, width: AppConstants.borderWidth),
    borderRadius: BorderRadius.circular(AppConstants.radius),
    boxShadow: <BoxShadow>[
      BoxShadow(
        color: AppColors.black,
        offset: AppConstants.hardShadowOffset,
        blurRadius: 0,
      ),
    ],
  );
}
