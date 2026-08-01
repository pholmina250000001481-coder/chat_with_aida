import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../utils/brutal_box.dart';
import '../utils/constants.dart';

/// Round microphone button that toggles speech-to-text listening.
/// Turns red with a stop icon while recording.
class MicButton extends StatelessWidget {
  const MicButton({super.key, required this.active, required this.onPressed});

  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: AppConstants.animationDuration,
          width: 48,
          height: 48,
          decoration: brutalDecoration(
            color: active ? AppColors.primaryRed : AppColors.yellow,
          ),
          child: Icon(
            active ? Icons.stop_rounded : Icons.mic,
            color: active ? AppColors.white : AppColors.black,
            size: 26,
          ),
        ),
      ),
    );
  }
}
