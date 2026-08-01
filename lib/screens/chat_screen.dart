import 'package:flutter/material.dart';

import '../models/conversation.dart';
import '../models/message.dart';
import '../services/ai_service.dart';
import '../services/chat_storage.dart';
import '../services/supabase_chat_storage.dart';
import '../services/tts_service.dart';
import '../theme/colors.dart';
import '../utils/constants.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_drawer.dart';
import '../widgets/composer.dart';
import '../widgets/header.dart';
import '../widgets/typing_indicator.dart';

/// Chat screen with persisted conversations and a history drawer.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, this.storage});

  final ChatStorage? storage;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<Conversation> _conversations = <Conversation>[];
  Conversation _current = Conversation.createNew();
  late final ChatStorage _storage;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _storage = widget.storage ??
        (SupabaseChatStorage.instance.isConfigured
            ? SupabaseChatStorage.instance
            : MemoryChatStorage());
    _conversations.add(_current);
    _load();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final List<Conversation> saved = await _storage.load();
    if (!mounted) return;
    setState(() {
      if (saved.isNotEmpty) {
        _conversations
          ..clear()
          ..addAll(saved);
        _current = _conversations.last;
      }
    });
    await _persist();
  }

  Future<void> _persist() => _storage.save(_conversations);

  void _startNewChat() {
    Navigator.of(context).pop();
    setState(() {
      _current = Conversation.createNew();
      _conversations.add(_current);
    });
    _persist();
  }

  void _openConversation(Conversation conversation) {
    Navigator.of(context).pop();
    setState(() => _current = conversation);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _send(String text) {
    if (_isTyping) return;
    setState(() {
      _current.messages.add(Message(
        id: 'u${_current.messages.length}',
        text: text,
        sender: Sender.user,
      ));
      _current.setTitleIfMissing();
      _isTyping = true;
    });
    _scrollToBottom();
    _persist();
    _fetchReply(text);
  }

  Future<void> _fetchReply(String prompt) async {
    final List<Message> messages = _current.messages;
    final List<Message> history = messages.length > 1
        ? List<Message>.of(messages.sublist(0, messages.length - 1))
        : const <Message>[];

    final String reply;
    try {
      reply = await AiService.instance.send(history, prompt);
    } on AiException catch (e) {
      if (!mounted) return;
      setState(() => _isTyping = false);
      _scrollToBottom();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() => _isTyping = false);
      _scrollToBottom();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Something went wrong. Try again.')),
      );
      return;
    }

    if (!mounted || reply.isEmpty) return;
    setState(() {
      _isTyping = false;
      _current.messages.add(Message(
        id: 'a${_current.messages.length}',
        text: reply,
        sender: Sender.assistant,
      ));
    });
    _scrollToBottom();
    _persist();
    _speak(reply);
  }

  Future<void> _speak(String text) async {
    try {
      await TtsService.instance.speak(text);
    } catch (_) {
      // TTS is unsupported on this platform/device.
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: AppConstants.animationDuration,
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: ChatDrawer(
        conversations: _conversations,
        currentId: _current.id,
        onNewChat: _startNewChat,
        onOpen: _openConversation,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingLg),
          child: Column(
            children: <Widget>[
              HeaderWidget(
                onNewChat: _startNewChat,
                onHistory: () => Scaffold.of(context).openDrawer(),
                onSettingsTap: () {},
              ),
              const SizedBox(height: AppConstants.spacingXl),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(bottom: AppConstants.spacingLg),
                  itemCount: _current.messages.length + 1,
                  itemBuilder: (BuildContext context, int index) {
                    if (index == _current.messages.length) {
                      return TypingIndicator(isTyping: _isTyping);
                    }
                    final Message message = _current.messages[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppConstants.messageGap),
                      child: ChatBubble(
                        message: message,
                        avatar: message.isUser ? null : const AvatarWidget(),
                        onReplay: message.isUser
                            ? null
                            : () => _speak(message.text),
                      ),
                    );
                  },
                ),
              ),
              ChatComposer(onSend: _send),
            ],
          ),
        ),
      ),
    );
  }
}
