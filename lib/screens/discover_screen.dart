import 'package:material_ui/material_ui.dart';

import '../data/story_repository.dart';
import '../data/story_interaction_store.dart';
import '../data/story_recommendation_ranker.dart';
import '../models/story.dart';
import '../widgets/app_components.dart';
import '../widgets/story_card.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({
    required this.repository,
    required this.interactions,
    required this.onOpenStory,
    required this.onOpenAccount,
    super.key,
  });

  final StoryRepository repository;
  final StoryInteractionStore interactions;
  final ValueChanged<Story> onOpenStory;
  final VoidCallback onOpenAccount;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';

  static const List<String> _categories = [
    'All',
    'Fantasy',
    'Sci-Fi',
    'Mystery',
    'Romance',
    'Drama',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final featured = widget.repository.featuredStory;
    final results = widget.repository.search(
      query: _searchController.text,
      category: _selectedCategory,
    );
    final likedCategories = widget.interactions.likedCategories(
      widget.repository.stories,
    );
    final recommendations = StoryRecommendationRanker.rank(
      stories: results.where((story) => story.id != featured?.id),
      likedCategories: likedCategories,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppBrand(),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: widget.onOpenAccount,
                    icon: const Icon(Icons.person_outline_rounded, size: 19),
                    label: const Text('Sign in'),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              const DemoModeBanner(),
              const SizedBox(height: 27),
              Text(
                'Find your next\\nfavorite world.',
                style: theme.textTheme.headlineMedium?.copyWith(
                  height: 1.03,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.1,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Stories to read, hear, and carry with you.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 22),
              TextField(
                key: const Key('story-search'),
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search stories, authors, genres',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final isSelected = category == _selectedCategory;
                    return ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (_) => setState(() {
                        _selectedCategory = category;
                      }),
                      showCheckmark: false,
                      side: BorderSide(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.dividerColor,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              if (featured != null && _searchController.text.isEmpty)
                _FeaturedStoryCard(
                  story: featured,
                  onTap: () => widget.onOpenStory(featured),
                ),
              if (featured != null && _searchController.text.isEmpty)
                const SizedBox(height: 30),
              SectionHeading(
                title: _searchController.text.isEmpty
                    ? likedCategories.isEmpty
                          ? 'Picked for you'
                          : 'Because you liked ${likedCategories.first}'
                    : 'Search results',
                subtitle: _searchController.text.isEmpty
                    ? likedCategories.isEmpty
                          ? 'A few worlds worth stepping into'
                          : 'Local preview ranking based on your liked genres'
                    : '${results.length} stories in this preview',
              ),
              const SizedBox(height: 16),
              if (recommendations.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: EmptyCollection(
                    icon: Icons.search_off_rounded,
                    title: 'No stories found',
                    message: 'Try another title or choose a different genre.',
                  ),
                )
              else
                SizedBox(
                  height: 292,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: recommendations.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final story = recommendations[index];
                      return StoryCard(
                        story: story,
                        compact: true,
                        onTap: () => widget.onOpenStory(story),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 25),
              SectionHeading(
                title: 'Continue your story',
                subtitle: 'Reading progress shown here is sample data',
              ),
              const SizedBox(height: 14),
              for (final story in results.where((item) => item.progress > 0))
                _ContinueReadingTile(
                  story: story,
                  onTap: () => widget.onOpenStory(story),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedStoryCard extends StatelessWidget {
  const _FeaturedStoryCard({required this.story, required this.onTap});

  final Story story;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: const Color(0xFF14243B),
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Container(
          height: 242,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF10213A), Color(0xFF274A68)],
            ),
          ),
          child: Stack(
            children: [
              if (safeHttpsImageUri(story.coverUrl) case final coverUri?)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: Image.network(
                      coverUri.toString(),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox.shrink(),
                    ),
                  ),
                ),
              if (safeHttpsImageUri(story.coverUrl) != null)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      color: const Color(0xCC0D1A2C),
                    ),
                  ),
                ),
              Positioned(
                right: -25,
                top: -38,
                child: Container(
                  height: 255,
                  width: 255,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF7ED7C6).withValues(alpha: 0.13),
                  ),
                ),
              ),
              Positioned(
                right: 24,
                top: 28,
                child: Icon(
                  Icons.public_rounded,
                  size: 122,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF75D6C5)
                              .withValues(alpha: 0.17),
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: const Text(
                          'FEATURED · PREVIEW',
                          style: TextStyle(
                            color: Color(0xFFA8F1DF),
                            fontSize: 10,
                            letterSpacing: 1.3,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        story.category.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white70,
                          letterSpacing: 1.8,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        story.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: story.titleStyle.applyTo(
                          theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            height: 1.05,
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        story.synopsis,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.78),
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.headphones_rounded,
                            color: Color(0xFF9CE7D8),
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            story.format.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 13),
                          Text(
                            'by ${story.author}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 20,
                bottom: 20,
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContinueReadingTile extends StatelessWidget {
  const _ContinueReadingTile({required this.story, required this.onTap});

  final Story story;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(11),
        leading: SizedBox(
          height: 56,
          width: 56,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF345677), Color(0xFF90B8C6)],
                ),
              ),
              child: const Icon(
                Icons.auto_stories_rounded,
                color: Colors.white,
              ),
            ),
          ),
        ),
        title: Text(
          story.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 7),
          child: LinearProgressIndicator(
            value: story.progress,
            minHeight: 4,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
