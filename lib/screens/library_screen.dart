import 'package:flutter/material.dart';

import '../models/story.dart';
import '../widgets/app_components.dart';
import '../widgets/story_card.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    required this.stories,
    required this.onOpenStory,
    super.key,
  });

  final List<Story> stories;
  final ValueChanged<Story> onOpenStory;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final continueReading = widget.stories
        .where((story) => story.progress > 0)
        .toList(growable: false);
    final shownStories = _selectedTab == 0
        ? continueReading
        : widget.stories.take(3).toList(growable: false);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your library',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Pick up where your imagination left off.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              const DemoModeBanner(),
              const SizedBox(height: 22),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    label: Text('In progress'),
                    icon: Icon(Icons.play_circle_outline_rounded),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('Saved preview'),
                    icon: Icon(Icons.bookmark_border_rounded),
                  ),
                ],
                selected: {_selectedTab},
                onSelectionChanged: (selection) {
                  setState(() => _selectedTab = selection.first);
                },
              ),
              const SizedBox(height: 20),
              if (shownStories.isEmpty)
                const SizedBox(
                  height: 300,
                  child: EmptyCollection(
                    icon: Icons.menu_book_rounded,
                    title: 'Your reading list is ready',
                    message: 'Stories you save will appear here after the account and library services are connected.',
                  ),
                )
              else
                Wrap(
                  spacing: 16,
                  runSpacing: 20,
                  children: [
                    for (final story in shownStories)
                      StoryCard(
                        story: story,
                        compact: true,
                        onTap: () => widget.onOpenStory(story),
                      ),
                  ],
                ),
              const SizedBox(height: 26),
              const PreviewNotice(
                message: 'Library items and reading progress in this preview are sample data. They are not synced or saved to an account.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
