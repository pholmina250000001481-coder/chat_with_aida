import 'package:flutter/material.dart';

import 'screens/chat_screen.dart';
import 'theme/app_theme.dart';

/// Root AIDA application widget.
class AidaApp extends StatelessWidget {
  const AidaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AIDA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const ChatScreen(),
    );
  }
}
