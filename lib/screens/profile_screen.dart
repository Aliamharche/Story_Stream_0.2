import 'package:material_ui/material_ui.dart';

import '../models/story.dart';
import '../widgets/app_components.dart';
import '../widgets/story_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    required this.stories,
    required this.onOpenSettings,
    required this.onOpenAccount,
    required this.onOpenCreator,
    required this.onOpenStory,
    super.key,
  });

  final List<Story> stories;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenAccount;
  final VoidCallback onOpenCreator;
  final ValueChanged<Story> onOpenStory;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedTab = 0;

  static const List<String> _tabs = [
    'Likes',
    'Purchases / Cart',
    'Recently Read',
    'Recommended',
  ];

  List<Story> get _recentlyRead => widget.stories
      .where((story) => !story.isDraft && story.progress > 0)
      .toList();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profileContent = switch (_selectedTab) {
      0 => _likesContent(),
      1 => _purchasesContent(),
      2 => _readingHistoryContent(),
      _ => _recommendedContent(),
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Your profile',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Settings',
                    onPressed: widget.onOpenSettings,
                    icon: const Icon(Icons.settings_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const DemoModeBanner(),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: theme.colorScheme.primaryContainer,
                            child: Text(
                              'R',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Reader Preview',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '@story_explorer · local sample',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Account access',
                            onPressed: widget.onOpenAccount,
                            icon: const Icon(Icons.login_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Reader and creator profile preview. Real account details and creator status require a connected backend.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            height: 1.45,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: 19),
                      const Divider(),
                      const SizedBox(height: 13),
                      Row(
                        children: const [
                          _ProfileStat(value: '03', label: 'Liked'),
                          _ProfileStat(value: '—', label: 'Unlocked'),
                          _ProfileStat(value: '—', label: 'In cart'),
                          _ProfileStat(value: '—', label: 'Earnings'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 19),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _tabs.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    return ChoiceChip(
                      label: Text(_tabs[index]),
                      selected: _selectedTab == index,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _selectedTab = index),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: KeyedSubtree(
                  key: ValueKey(_selectedTab),
                  child: profileContent,
                ),
              ),
              const SizedBox(height: 15),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.dashboard_customize_rounded),
                  title: const Text('Creator studio'),
                  subtitle: const Text(
                    'Draft stories and manage creator tools',
                  ),
                  trailing: const Icon(Icons.arrow_forward_rounded),
                  onTap: widget.onOpenCreator,
                ),
              ),
              const SizedBox(height: 14),
              const PreviewNotice(
                message: 'Profile, likes, purchases, cart, reading history, recommendations, and earnings shown here are local preview data. Nothing is synced and no purchase or payout action is available.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _likesContent() {
    final likedStories = widget.stories
        .where((story) => !story.isDraft)
        .take(3)
        .toList(growable: false);
    return Column(
      key: const ValueKey('likes-content'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(
          title: 'Liked stories',
          subtitle: 'Favorites · preview collection',
        ),
        const SizedBox(height: 13),
        Wrap(
          spacing: 14,
          runSpacing: 18,
          children: [
            for (final story in likedStories)
              StoryCard(
                story: story,
                compact: true,
                onTap: () => widget.onOpenStory(story),
              ),
          ],
        ),
      ],
    );
  }

  Widget _purchasesContent() {
    return Column(
      key: const ValueKey('purchases-content'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(
          title: 'Purchases & cart',
          subtitle: 'Purchase history and checkout are not connected',
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.lock_open_rounded),
                    SizedBox(width: 9),
                    Text(
                      'Unlocked library',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const EmptyCollection(
                  icon: Icons.menu_book_outlined,
                  title: 'No purchases to show',
                  message: 'Your unlocked stories will appear here once purchases are supported by the backend.',
                ),
                const Divider(height: 25),
                const Row(
                  children: [
                    Icon(Icons.shopping_cart_outlined),
                    SizedBox(width: 9),
                    Text(
                      'Cart · 0 items',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: null,
                    child: const Text('Checkout unavailable in preview'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _readingHistoryContent() {
    final recent = _recentlyRead;
    return Column(
      key: const ValueKey('history-content'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(
          title: 'Recently read & listened',
          subtitle: 'Sample progress · not synced',
        ),
        const SizedBox(height: 12),
        if (recent.isEmpty)
          const EmptyCollection(
            icon: Icons.history_rounded,
            title: 'No reading history yet',
            message: 'Your recent stories will show up here.',
          )
        else
          for (final story in recent)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primaryContainer,
                  child: Icon(
                    story.format == StoryFormat.audio
                        ? Icons.graphic_eq_rounded
                        : Icons.auto_stories_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                title: Text(story.title),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: LinearProgressIndicator(
                    value: story.progress,
                    minHeight: 4,
                  ),
                ),
                trailing: Text('${(story.progress * 100).round()}%'),
              ),
            ),
      ],
    );
  }

  Widget _recommendedContent() {
    return Column(
      key: const ValueKey('recommendations-content'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(
          title: 'Recommended for you',
          subtitle: 'Curated sample stories · no personalization service',
        ),
        const SizedBox(height: 13),
        Wrap(
          spacing: 14,
          runSpacing: 18,
          children: [
            for (final story in widget.stories.where((item) => !item.isDraft))
              StoryCard(
                story: story,
                compact: true,
                onTap: () => widget.onOpenStory(story),
              ),
          ],
        ),
      ],
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
