import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../utils/brutal_box.dart';
import '../utils/constants.dart';

/// Red send button with a disabled grey state.
class SendButton extends StatelessWidget {
  const SendButton({super.key, required this.onPressed, required this.enabled});

  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final Color fill = enabled ? AppColors.primaryRed : const Color(0xFFC9C9C9);
    final Color iconColor = enabled ? AppColors.white : AppColors.black.withValues(alpha: 0.35);

    return AnimatedContainer(
      duration: AppConstants.animationDuration,
      width: 48,
      height: 48,
      decoration: brutalDecoration(color: fill),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          customBorder: const CircleBorder(),
          child: Center(
            child: Icon(Icons.arrow_upward_rounded, color: iconColor, size: 26),
          ),
        ),
      ),
    );
  }
}
