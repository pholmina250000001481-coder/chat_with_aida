import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/typography.dart';
import '../utils/brutal_box.dart';
import '../utils/constants.dart';

/// Sticky top bar with the AIDA badge, title, online status and actions.
class HeaderWidget extends StatelessWidget {
  const HeaderWidget({
    super.key,
    required this.onNewChat,
    required this.onHistory,
    required this.onSettingsTap,
  });

  final VoidCallback onNewChat;
  final VoidCallback onHistory;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppConstants.headerHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingLg),
      decoration: brutalDecoration(color: AppColors.white),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryRed,
              borderRadius: BorderRadius.circular(AppConstants.radius * 0.4),
              border: Border.all(color: AppColors.black, width: AppConstants.borderWidth - 2),
            ),
            alignment: Alignment.center,
            child: Text(
              'AIDA',
              style: AppTypography.caption.copyWith(color: AppColors.white, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: AppConstants.spacingMd),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('AIDA', style: AppTypography.subheading),
              Row(
                children: <Widget>[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: AppConstants.spacingXs),
                  Text('Online', style: AppTypography.caption),
                ],
              ),
            ],
          ),
          const Spacer(),
          _HeaderIcon(
            icon: Icons.add_comment_outlined,
            tooltip: 'New chat',
            onTap: onNewChat,
          ),
          _HeaderIcon(
            icon: Icons.history,
            tooltip: 'History',
            onTap: onHistory,
          ),
          _HeaderIcon(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            onTap: onSettingsTap,
          ),
        ],
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.spacingSm),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacingSm),
            child: Icon(icon, color: AppColors.black, size: 24),
          ),
        ),
      ),
    );
  }
}
