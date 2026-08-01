import 'package:flutter/material.dart';

import '../utils/constants.dart';
import 'avatar_widget.dart';
import 'loading_bubble.dart';

/// Fades the animated loading bubble in/out while the assistant "thinks".
class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key, required this.isTyping});

  final bool isTyping;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppConstants.animationDuration,
      child: isTyping
          ? Padding(
              key: const ValueKey<String>('typing'),
              padding: const EdgeInsets.only(bottom: AppConstants.messageGap),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.only(top: AppConstants.spacingSm),
                    child: AvatarWidget(),
                  ),
                  SizedBox(width: AppConstants.spacingSm),
                  LoadingBubble(),
                ],
              ),
            )
          : const SizedBox.shrink(key: ValueKey<String>('idle')),
    );
  }
}
