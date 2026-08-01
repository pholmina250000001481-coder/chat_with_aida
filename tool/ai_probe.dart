// Standalone probe: verifies the OPENROUTER_API_KEY works and a limited
// reply comes back from the configured model. Run with:
//   dart run tool/ai_probe.dart
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

const String _envPath = '.env';

String? _env(String name) {
  final File file = File(_envPath);
  if (!file.existsSync()) return null;
  for (final String line in file.readAsLinesSync()) {
    final int idx = line.indexOf('=');
    if (idx <= 0) continue;
    final String n = line.substring(0, idx).trim();
    if (n == name) {
      final String v = line.substring(idx + 1).trim();
      return v.isEmpty ? null : v;
    }
  }
  return null;
}

Future<void> main(List<String> args) async {
  final String? key = _env('OPENROUTER_API_KEY');
  if (key == null || key.startsWith('your-')) {
    stderr.writeln('OPENROUTER_API_KEY missing or still a placeholder in $_envPath');
    stderr.writeln('Get a free key at https://openrouter.ai/keys');
    exit(1);
  }

  final String baseUrl = _env('OPENROUTER_BASE_URL') ?? 'https://openrouter.ai/api/v1';
  final String model = args.isNotEmpty
      ? args.first
      : _env('OPENROUTER_MODEL') ?? 'google/gemma-4-31b-it:free';
  final int maxTokens = int.tryParse(_env('AI_MAX_TOKENS') ?? '') ?? 200;

  final http.Response resp = await http
      .post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: <String, String>{
          'Authorization': 'Bearer $key',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(<String, dynamic>{
          'model': model,
          'messages': <Map<String, String>>[
            <String, String>{
              'role': 'system',
              'content': 'You are AIDA, a friendly, concise assistant. '
                  'Keep answers under 40 words.',
            },
            <String, String>{
              'role': 'user',
              'content': 'Say hello and tell me one short interesting fact.',
            },
          ],
          'max_tokens': maxTokens,
          'stream': false,
        }),
      )
      .timeout(const Duration(seconds: 90));

  stdout.writeln('HTTP ${resp.statusCode}');
  if (resp.statusCode != 200) {
    stdout.writeln(resp.body);
    exit(1);
  }

  final Map<String, dynamic> data = jsonDecode(resp.body) as Map<String, dynamic>;
  final String text = (data['choices'] as List<dynamic>).first['message']['content'] as String;
  stdout.writeln('MODEL: ${data['model']}');
  stdout.writeln('REPLY: $text');
  stdout.writeln('USAGE: ${data['usage']}');
}
