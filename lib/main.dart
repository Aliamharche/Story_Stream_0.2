import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/demo_story_repository.dart';
import 'data/onboarding_preferences.dart';
import 'data/story_interaction_store.dart';
import 'screens/app_shell.dart';
import 'screens/onboarding_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/app_components.dart';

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
  final DemoStoryRepository _repository = DemoStoryRepository();
  late final Future<SharedPreferences> _preferences =
      SharedPreferences.getInstance();
  late final Future<void> _storiesReady = _preferences.then(
    _repository.restoreFrom,
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StoryStream',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: FutureBuilder<SharedPreferences>(
        future: _preferences,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _PreferenceLoadError(onRetry: () => setState(() {}));
          }
          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final preferences = OnboardingPreferences(snapshot.data!);
          if (!preferences.isComplete) {
            return OnboardingScreen(
              hasAcceptedPolicy: preferences.hasAcceptedCurrentPolicy,
              onAcceptPolicy: preferences.acceptCurrentPolicy,
              onComplete: () async {
                await preferences.complete();
                if (mounted) setState(() {});
              },
            );
          }
          return FutureBuilder<void>(
            future: _storiesReady,
            builder: (context, storySnapshot) {
              if (storySnapshot.hasError) {
                return Scaffold(
                  body: Center(
                    child: Text(
                      'Could not load saved preview stories: '
                      '${storySnapshot.error}',
                    ),
                  ),
                );
              }
              if (storySnapshot.connectionState != ConnectionState.done) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              return AppShell(
                repository: _repository,
                interactions: StoryInteractionStore(snapshot.data!),
                isDark: _themeMode == ThemeMode.dark,
                onThemeModeChanged: (isDark) {
                  setState(() {
                    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
                  });
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _PreferenceLoadError extends StatelessWidget {
  const _PreferenceLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppBrand(),
              const SizedBox(height: 15),
              const Text('Could not load local onboarding preferences.'),
              const SizedBox(height: 10),
              FilledButton(onPressed: onRetry, child: const Text('Try again')),
            ],
          ),
        ),
      ),
    );
  }
}
