import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();

  final String? url = dotenv.env['SUPABASE_URL'];
  final String? publishableKey = dotenv.env['SUPABASE_ANON_KEY'];
  if (url != null && url.isNotEmpty && publishableKey != null && publishableKey.isNotEmpty) {
    await Supabase.initialize(url: url, publishableKey: publishableKey);
  }

  runApp(const AidaApp());
}
