import 'package:flutter/material.dart';

import 'data/demo_story_repository.dart';
import 'screens/app_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const StoryStreamApp());
}

class StoryStreamApp extends StatefulWidget {
  const StoryStreamApp({super.key});

  @override
  State<StoryStreamApp> createState() => _StoryStreamAppState();
}

class _StoryStreamAppState extends State<StoryStreamApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StoryStream',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: AppShell(
        repository: const DemoStoryRepository(),
        isDark: _themeMode == ThemeMode.dark,
        onThemeModeChanged: (isDark) {
          setState(() {
            _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
          });
        },
      ),
    );
  }
}
