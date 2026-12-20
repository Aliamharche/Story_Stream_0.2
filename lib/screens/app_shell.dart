import 'package:material_ui/material_ui.dart';

import '../data/api_configuration.dart';
import '../data/story_repository.dart';
import '../data/story_interaction_store.dart';
import '../models/story.dart';
import '../widgets/app_components.dart';
import 'account_screen.dart';
import 'create_story_screen.dart';
import 'discover_screen.dart';
import 'library_screen.dart';
import 'privacy_policy_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'story_reader_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    required this.repository,
    required this.interactions,
    required this.isDark,
    required this.onThemeModeChanged,
    super.key,
  });

  final StoryRepository repository;
  final StoryInteractionStore interactions;
  final bool isDark;
  final ValueChanged<bool> onThemeModeChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  int _catalogRevision = 0;
  bool _isPreviewPlaying = false;
  final ApiConfiguration _apiConfiguration = ApiConfiguration.fromEnvironment();

  static const List<_NavigationItem> _navigationItems = [
    _NavigationItem('Discover', Icons.explore_rounded),
    _NavigationItem('Library', Icons.bookmark_rounded),
    _NavigationItem('Create', Icons.add_circle_rounded),
    _NavigationItem('Profile', Icons.person_rounded),
  ];

  Future<void> _openStory(Story story) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            StoryReaderScreen(story: story, interactions: widget.interactions),
      ),
    );
    if (mounted) setState(() {});
  }

  void _openAccount() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const AccountScreen()));
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          isDark: widget.isDark,
          onThemeModeChanged: widget.onThemeModeChanged,
          apiConfiguration: _apiConfiguration,
          onOpenPrivacyPolicy: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PrivacyPolicyScreen(),
              ),
            );
          },
        ),
      ),
    );
  }

  void _onStorySaved(Story story) {
    setState(() => _catalogRevision++);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DiscoverScreen(
        repository: widget.repository,
        interactions: widget.interactions,
        onOpenStory: _openStory,
        onOpenAccount: _openAccount,
      ),
      LibraryScreen(
        stories: widget.repository.stories,
        onOpenStory: _openStory,
      ),
      CreateStoryScreen(
        key: ValueKey(_catalogRevision),
        repository: widget.repository,
        onStorySaved: _onStorySaved,
      ),
      ProfileScreen(
        stories: widget.repository.stories,
        onOpenSettings: _openSettings,
        onOpenAccount: _openAccount,
        onOpenCreator: () => setState(() => _selectedIndex = 2),
        onOpenStory: _openStory,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final content = IndexedStack(index: _selectedIndex, children: pages);
        final miniPlayer = _MiniPlayer(
          isPlaying: _isPreviewPlaying,
          onToggle: () => setState(() {
            _isPreviewPlaying = !_isPreviewPlaying;
          }),
        );

        if (isWide) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 22,
                    ),
                    child: Column(
                      children: [
                        const AppBrand(),
                        const SizedBox(height: 36),
                        NavigationRail(
                          selectedIndex: _selectedIndex,
                          onDestinationSelected: (index) {
                            setState(() => _selectedIndex = index);
                          },
                          labelType: NavigationRailLabelType.all,
                          destinations: [
                            for (final item in _navigationItems)
                              NavigationRailDestination(
                                icon: Icon(item.icon),
                                label: Text(item.label),
                              ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          'PREVIEW',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(letterSpacing: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1180),
                              child: content,
                            ),
                          ),
                        ),
                        miniPlayer,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(child: content),
                miniPlayer,
              ],
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            destinations: [
              for (final item in _navigationItems)
                NavigationDestination(icon: Icon(item.icon), label: item.label),
            ],
          ),
        );
      },
    );
  }
}

class _NavigationItem {
  const _NavigationItem(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _MiniPlayer extends StatelessWidget {
  const _MiniPlayer({required this.isPlaying, required this.onToggle});

  final bool isPlaying;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 760),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Row(
          children: [
            Container(
              height: 38,
              width: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF334F83), Color(0xFF6D88BA)],
                ),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.graphic_eq_rounded,
                color: Colors.white,
                size: 19,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Audio preview · not connected',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    'Saltwater & Static',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: isPlaying ? 'Pause preview' : 'Play preview',
              onPressed: onToggle,
              icon: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
