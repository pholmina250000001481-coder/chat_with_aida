/// Who produced a chat [Message].
enum Sender { user, assistant }

/// A single chat message.
class Message {
  const Message({required this.id, required this.text, required this.sender});

  final String id;
  final String text;
  final Sender sender;

  bool get isUser => sender == Sender.user;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'text': text,
        'sender': isUser ? 'user' : 'assistant',
      };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: json['id'] as String,
        text: json['text'] as String,
        sender: json['sender'] == 'user' ? Sender.user : Sender.assistant,
      );
}
