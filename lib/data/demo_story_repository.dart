import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/story.dart';
import 'story_repository.dart';

class DemoStoryRepository implements StoryRepository {
  DemoStoryRepository();

  static const List<Story> _sampleStories = [
    Story(
      id: 'glass-orbit',
      title: 'The Glass Orbit',
      author: 'Mara Voss',
      category: 'Sci-Fi',
      synopsis: 'A quiet cartographer maps a vanished moon and finds a signal that remembers her name.',
      format: StoryFormat.hybrid,
      minutes: 18,
      rating: 4.9,
      coverStyle: 0,
      progress: 0.42,
      isFeatured: true,
    ),
    Story(
      id: 'saltwater',
      title: 'Saltwater & Static',
      author: 'Noah Vale',
      category: 'Mystery',
      synopsis: 'A late-night radio host follows a voice through the fog-bound coast.',
      format: StoryFormat.audio,
      minutes: 26,
      rating: 4.8,
      coverStyle: 1,
      progress: 0.68,
    ),
    Story(
      id: 'little-wild',
      title: 'A Little Wild',
      author: 'Inez Rowan',
      category: 'Fantasy',
      synopsis: 'A runaway botanist discovers a greenhouse where every plant grows a secret.',
      format: StoryFormat.text,
      minutes: 12,
      rating: 4.7,
      coverStyle: 2,
    ),
    Story(
      id: 'blue-hour',
      title: 'Blue Hour, Again',
      author: 'Samira Cole',
      category: 'Romance',
      synopsis: 'Two strangers keep meeting at the same bookshop just before closing.',
      format: StoryFormat.hybrid,
      minutes: 21,
      rating: 4.9,
      coverStyle: 3,
    ),
    Story(
      id: 'paper-sky',
      title: 'The Paper Sky',
      author: 'Elliot Finch',
      category: 'Fantasy',
      synopsis:
          'An apprentice cloudmaker tries to save a city from its own weather.',
      format: StoryFormat.text,
      minutes: 15,
      rating: 4.6,
      coverStyle: 4,
    ),
    Story(
      id: 'last-train',
      title: 'The Last Train Home',
      author: 'Ari Bennett',
      category: 'Drama',
      synopsis: 'A midnight journey offers one passenger the chance to rewrite a goodbye.',
      format: StoryFormat.audio,
      minutes: 32,
      rating: 4.8,
      coverStyle: 5,
    ),
  ];

  static const _savedStoriesKey = 'story_stream_saved_stories_v1';
  final List<Story> _userStories = [];
  SharedPreferences? _preferences;
  bool _isRestored = false;

  @override
  List<Story> get stories =>
      List.unmodifiable([..._userStories, ..._sampleStories]);

  Future<void> restoreFrom(SharedPreferences preferences) async {
    if (_isRestored) return;
    _preferences = preferences;
    final stored = preferences.getString(_savedStoriesKey);
    if (stored != null) {
      final decoded = jsonDecode(stored);
      if (decoded is! List<dynamic>) {
        throw const FormatException('Saved preview stories are invalid.');
      }
      _userStories
        ..clear()
        ..addAll(
          decoded.map(
            (item) => Story.fromJson(Map<String, dynamic>.from(item as Map)),
          ),
        );
    }
    _isRestored = true;
  }

  @override
  Future<void> addStory(Story story) async {
    final next = [
      story,
      ..._userStories.where((existing) => existing.id != story.id),
    ];
    final preferences = _preferences;
    if (preferences != null &&
        !await preferences.setString(
          _savedStoriesKey,
          jsonEncode(next.map((item) => item.toJson()).toList()),
        )) {
      throw StateError('Could not save your story to this device.');
    }
    _userStories
      ..clear()
      ..addAll(next);
  }

  @override
  Story? get featuredStory => _sampleStories.firstWhere(
    (story) => story.isFeatured,
    orElse: () => _sampleStories.first,
  );

  @override
  List<Story> search({String query = '', String category = 'All'}) {
    final normalizedQuery = query.trim().toLowerCase();
    return stories
        .where((story) {
          if (story.isDraft) return false;
          final matchesCategory =
              category == 'All' || story.category == category;
          final searchable =
              '${story.title} ${story.author} ${story.category} ${story.synopsis}'
                  .toLowerCase();
          return matchesCategory &&
              (normalizedQuery.isEmpty || searchable.contains(normalizedQuery));
        })
        .toList(growable: false);
  }
}
