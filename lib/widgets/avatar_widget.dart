import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/typography.dart';

/// Small square "AIDA" badge shown next to assistant messages.
class AvatarWidget extends StatelessWidget {
  const AvatarWidget({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primaryRed,
        border: Border.all(color: AppColors.black, width: 2),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: AppColors.black,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'A',
        style: AppTypography.subheading.copyWith(
          color: AppColors.white,
          fontSize: size * 0.5,
          height: 1,
        ),
      ),
    );
  }
}
