import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/typography.dart';
import '../utils/constants.dart';

/// Expandable composer text field (grows up to 6 lines).
class MessageInput extends StatelessWidget {
  const MessageInput({
    super.key,
    required this.controller,
    required this.onChanged,
    this.listening = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool listening;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      minLines: 1,
      maxLines: AppConstants.composerMaxLines,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      style: AppTypography.body,
      cursorColor: AppColors.primaryRed,
      decoration: InputDecoration(
        hintText: listening ? 'Listening...' : 'Message AIDA...',
        hintStyle: AppTypography.body.copyWith(
          color: AppColors.black.withValues(alpha: 0.4),
        ),
        border: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
