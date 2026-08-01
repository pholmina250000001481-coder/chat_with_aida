import 'package:flutter/material.dart';

import 'screens/chat_screen.dart';
import 'theme/app_theme.dart';
import 'theme/colors.dart';

/// Root AIDA application widget.
class AidaApp extends StatefulWidget {
  const AidaApp({super.key});

  @override
  State<AidaApp> createState() => _AidaAppState();
}

class _AidaAppState extends State<AidaApp> {
  bool _darkMode = false;

  void _setDarkMode(bool value) {
    setState(() {
      _darkMode = value;
      AppColors.dark = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AIDA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      home: ChatScreen(
        isDarkMode: _darkMode,
        onToggleDarkMode: _setDarkMode,
      ),
    );
  }
}
