import 'message.dart';

/// A saved conversation with its message history.
class Conversation {
  Conversation({
    required this.id,
    required this.createdAt,
    required this.messages,
    this.title,
  });

  final String id;
  final DateTime createdAt;
  final List<Message> messages;
  String? title;

  factory Conversation.createNew() => Conversation(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt: DateTime.now(),
        messages: <Message>[],
      );

  /// Titles the conversation from its first user message, once.
  void setTitleIfMissing() {
    if (title != null) return;
    for (final Message message in messages) {
      if (message.isUser) {
        final String text = message.text.trim();
        title = text.length > 30 ? '${text.substring(0, 30)}...' : text;
        return;
      }
    }
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'title': title,
        'messages': messages.map((Message m) => m.toJson()).toList(),
      };

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
        id: json['id'] as String,
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
        title: json['title'] as String?,
        messages: (json['messages'] as List<dynamic>)
            .map((dynamic m) => Message.fromJson(m as Map<String, dynamic>))
            .toList(),
      );
}
