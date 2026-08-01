import '../models/conversation.dart';

/// Persists conversation history.
abstract class ChatStorage {
  Future<List<Conversation>> load();

  Future<void> save(List<Conversation> conversations);
}

/// In-memory fallback (used in tests or when Supabase is not configured).
class MemoryChatStorage implements ChatStorage {
  final List<Conversation> _store = <Conversation>[];

  @override
  Future<List<Conversation>> load() async => List<Conversation>.of(_store);

  @override
  Future<void> save(List<Conversation> conversations) async {
    _store
      ..clear()
      ..addAll(conversations);
  }
}
