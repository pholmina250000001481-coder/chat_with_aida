import 'package:flutter/material.dart';

import '../models/conversation.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../utils/brutal_box.dart';
import '../utils/constants.dart';

/// Drawer listing saved conversations with a "new chat" action.
class ChatDrawer extends StatelessWidget {
  const ChatDrawer({
    super.key,
    required this.conversations,
    required this.currentId,
    required this.onNewChat,
    required this.onOpen,
  });

  final List<Conversation> conversations;
  final String currentId;
  final VoidCallback onNewChat;
  final ValueChanged<Conversation> onOpen;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spacingLg,
                AppConstants.spacingLg,
                AppConstants.spacingLg,
                AppConstants.spacingMd,
              ),
              child: Row(
                children: <Widget>[
                  Text('Chats', style: AppTypography.subheading),
                  const Spacer(),
                  InkWell(
                    onTap: onNewChat,
                    borderRadius: BorderRadius.circular(AppConstants.spacingSm),
                    child: const Padding(
                      padding: EdgeInsets.all(AppConstants.spacingXs),
                      child: Icon(Icons.add_comment_outlined,
                          color: AppColors.black, size: 24),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingLg,
              ),
              child: _NewChatTile(onTap: onNewChat),
            ),
            const SizedBox(height: AppConstants.spacingXl),
            Expanded(
              child: conversations.isEmpty
                  ? Center(
                      child: Text('No chats yet',
                          style: AppTypography.caption),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingLg,
                      ),
                      itemCount: conversations.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Conversation conversation = conversations[index];
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppConstants.spacingMd,
                          ),
                          child: _ConversationTile(
                            conversation: conversation,
                            selected: conversation.id == currentId,
                            onTap: () => onOpen(conversation),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewChatTile extends StatelessWidget {
  const _NewChatTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radius * 0.5),
        child: Ink(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingLg,
            vertical: AppConstants.spacingMd,
          ),
          decoration: brutalDecoration(color: AppColors.primaryRed),
          child: Row(
            children: <Widget>[
              const Icon(Icons.add, color: AppColors.white, size: 22),
              const SizedBox(width: AppConstants.spacingSm),
              Text('New chat',
                  style: AppTypography.body.copyWith(color: AppColors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.conversation,
    required this.selected,
    required this.onTap,
  });

  final Conversation conversation;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radius * 0.5),
        child: Ink(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingLg,
            vertical: AppConstants.spacingMd,
          ),
          decoration: brutalDecoration(
            color: selected ? AppColors.yellow : AppColors.white,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      conversation.title ?? 'New chat',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body,
                    ),
                    const SizedBox(height: AppConstants.spacingXs),
                    Text(
                      _formatTime(conversation.createdAt),
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              const Icon(Icons.chat_bubble_outline,
                  color: AppColors.black, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatTime(DateTime time) {
    final DateTime local = time.toLocal();
    final DateTime now = DateTime.now();
    final String hh = local.hour.toString().padLeft(2, '0');
    final String mm = local.minute.toString().padLeft(2, '0');
    final bool sameDay = local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    return sameDay ? '$hh:$mm' : '${local.month}/${local.day} $hh:$mm';
  }
}
