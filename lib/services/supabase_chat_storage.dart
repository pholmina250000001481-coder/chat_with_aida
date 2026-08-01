import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/conversation.dart';
import 'chat_storage.dart';

/// Persists conversation history in a Supabase `conversations` table.
///
/// Table schema (run in the Supabase SQL editor):
/// ```sql
/// create table public.conversations (
///   id text primary key,
///   title text,
///   created_at timestamptz not null default now(),
///   messages jsonb not null default '[]'::jsonb
/// );
/// alter table public.conversations enable row level security;
/// create policy "allow all" on public.conversations
///   for all using (true) with check (true);
/// ```
class SupabaseChatStorage implements ChatStorage {
  SupabaseChatStorage._();

  static final SupabaseChatStorage instance = SupabaseChatStorage._();

  static const String _table = 'conversations';

  bool get isConfigured {
    try {
      final String? url = dotenv.env['SUPABASE_URL'];
      final String? key = dotenv.env['SUPABASE_ANON_KEY'];
      return url != null &&
          key != null &&
          url.isNotEmpty &&
          key.isNotEmpty &&
          !url.startsWith('your-') &&
          !key.startsWith('your-');
    } on Error {
      return false;
    }
  }

  SupabaseClient get _client => Supabase.instance.client;

  @override
  Future<List<Conversation>> load() async {
    final List<dynamic> rows = await _client
        .from(_table)
        .select()
        .order('created_at');
    return rows
        .map((dynamic row) => Conversation.fromJson(_fromRow(row as Map<String, dynamic>)))
        .toList();
  }

  @override
  Future<void> save(List<Conversation> conversations) async {
    final List<Map<String, dynamic>> rows =
        conversations.map(_toRow).toList();
    await _client.from(_table).upsert(rows);
  }

  static Map<String, dynamic> _toRow(Conversation conversation) =>
      <String, dynamic>{
        'id': conversation.id,
        'title': conversation.title,
        'created_at': conversation.createdAt.toUtc().toIso8601String(),
        'messages': conversation.messages
            .map((dynamic m) => m.toJson())
            .toList(),
      };

  static Map<String, dynamic> _fromRow(Map<String, dynamic> row) =>
      <String, dynamic>{
        'id': row['id'],
        'title': row['title'],
        'createdAt': DateTime.parse(row['created_at'] as String)
            .millisecondsSinceEpoch,
        'messages': row['messages'],
      };
}
