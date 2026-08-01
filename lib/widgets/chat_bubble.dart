import 'package:flutter/material.dart';

import '../models/message.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../utils/brutal_box.dart';
import '../utils/constants.dart';
import 'avatar_widget.dart';

/// A single chat bubble. Assistant messages align left on cream,
/// user messages align right on red, capped at 75% of the screen width.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message, this.avatar, this.onReplay});

  final Message message;
  final Widget? avatar;
  final VoidCallback? onReplay;

  @override
  Widget build(BuildContext context) {
    final double maxWidth = MediaQuery.sizeOf(context).width * AppConstants.messageMaxWidthFactor;

    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (!message.isUser) ...<Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: AppConstants.spacingSm),
                    child: avatar ?? const AvatarWidget(),
                  ),
                  const SizedBox(width: AppConstants.spacingSm),
                ],
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.all(AppConstants.messagePadding),
                    decoration: brutalDecoration(
                      color: message.isUser ? AppColors.primaryRed : AppColors.cream,
                    ),
                    child: Text(
                      message.text,
                      style: AppTypography.body.copyWith(
                        color: message.isUser ? AppColors.white : AppColors.black,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (!message.isUser && onReplay != null)
              Padding(
                padding: const EdgeInsets.only(
                  top: AppConstants.spacingXs,
                  left: 40,
                ),
                child: InkWell(
                  onTap: onReplay,
                  borderRadius: BorderRadius.circular(AppConstants.spacingXs),
                  child: const Icon(
                    Icons.volume_up_outlined,
                    size: 18,
                    color: AppColors.black,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
