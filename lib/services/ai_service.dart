import 'dart:async';
import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/message.dart';

/// Thrown when the AI provider cannot produce a reply.
class AiException implements Exception {
  AiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// OpenAI-compatible chat client (works with OpenRouter, Groq, xAI, etc.)
/// configured via .env. Responses are token-limited to stay cheap.
class AiService {
  AiService._();

  static final AiService instance = AiService._();

  static const int _maxHistoryMessages = 8;

  String? get _apiKey => dotenv.env['OPENROUTER_API_KEY'];
  String get _baseUrl =>
      dotenv.env['OPENROUTER_BASE_URL'] ?? 'https://openrouter.ai/api/v1';
  String get _model =>
      dotenv.env['OPENROUTER_MODEL'] ?? 'meta-llama/llama-3.3-70b-instruct:free';
  int get _maxTokens => int.tryParse(dotenv.env['AI_MAX_TOKENS'] ?? '') ?? 200;

  bool get isConfigured =>
      _apiKey != null && _apiKey!.isNotEmpty && !_apiKey!.startsWith('your-');

  /// Sends the recent conversation and returns the assistant reply text.
  Future<String> send(List<Message> history, String prompt) async {
    if (!isConfigured) {
      throw AiException('AI is not configured. Add OPENROUTER_API_KEY to .env');
    }

    final List<Map<String, String>> messages = <Map<String, String>>[
      <String, String>{
        'role': 'system',
        'content': 'You are AIDA, a friendly, concise chatbot. '
            'Keep answers short and to the point. '
            'Never use emojis or emoji-like characters.',
      },
    ];

    final List<Message> context = history.length > _maxHistoryMessages
        ? history.sublist(history.length - _maxHistoryMessages)
        : history;

    for (final Message m in context) {
      messages.add(<String, String>{
        'role': m.isUser ? 'user' : 'assistant',
        'content': m.text,
      });
    }
    messages.add(<String, String>{'role': 'user', 'content': prompt});

    final http.Response response;
    try {
      response = await _postWithRetry(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: <String, String>{
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://aida.app',
          'X-Title': 'AIDA',
        },
        body: jsonEncode(<String, dynamic>{
          'model': _model,
          'messages': messages,
          'max_tokens': _maxTokens,
          'stream': false,
        }),
      );
    } on TimeoutException {
      throw AiException('AI is taking too long. Try again.');
    } on http.ClientException catch (e) {
      throw AiException('Network error: ${e.message}');
    }

    if (response.statusCode != 200) {
      throw AiException('AI error (${response.statusCode})');
    }

    final Map<String, dynamic> data = jsonDecode(response.body) as Map<String, dynamic>;
    final List<dynamic> choices = data['choices'] as List<dynamic>? ?? <dynamic>[];
    if (choices.isEmpty) {
      throw AiException('AI returned an empty response.');
    }
    final String raw = (choices.first['message']?['content'] as String? ?? '').trim();
    return sanitize(raw);
  }

  /// Removes emojis and non-spoken symbols so replies read cleanly and
  /// TTS does not trip over them.
  static String sanitize(String text) {
    return text
        .replaceAll(_dashPattern, ' ')
        .replaceAll(_emojiPattern, '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static final RegExp _dashPattern = RegExp(r'[\u2010\u2011\u2012\u2013\u2014\u2015\u2043]');

  static final RegExp _emojiPattern = RegExp(
    r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}\u{2B00}-\u{2BFF}'
    r'\u{25A0}-\u{25FF}\u{2190}-\u{21FF}\u{27F0}-\u{27FF}\u{20E3}\u{200D}'
    r'\u{00A9}\u{00AE}\u{2122}\u{2022}\u{2023}\u{2027}\u{00B7}'
    r'\u{3030}\u{303D}\u{3297}\u{3299}\u{1F1E6}-\u{1F1FF}]',
    unicode: true,
  );

  /// Posts with up to two retries on 429 (free-tier rate limits).
  Future<http.Response> _postWithRetry(
    Uri uri, {
    required Map<String, String> headers,
    required String body,
  }) async {
    const int maxAttempts = 3;
    http.Response response = await http
        .post(uri, headers: headers, body: body)
        .timeout(const Duration(seconds: 60));

    for (int attempt = 1; attempt < maxAttempts && response.statusCode == 429; attempt++) {
      await Future<void>.delayed(Duration(seconds: 2 * attempt));
      response = await http
          .post(uri, headers: headers, body: body)
          .timeout(const Duration(seconds: 60));
    }
    return response;
  }
}
