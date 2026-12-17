import 'package:flutter_test/flutter_test.dart';
import 'package:story_stream/data/demo_story_repository.dart';
import 'package:story_stream/models/story.dart';

void main() {
  group('DemoStoryRepository', () {
    late DemoStoryRepository repository;

    setUp(() {
      repository = DemoStoryRepository();
    });

    test('filters by genre and case-insensitive search terms', () {
      final stories = repository.search(query: 'MARa', category: 'Sci-Fi');

      expect(stories, hasLength(1));
      expect(stories.single.title, 'The Glass Orbit');
    });

    test('returns an empty result for unmatched searches', () {
      expect(repository.search(query: 'no such story'), isEmpty);
    });

    test('provides a featured story', () {
      expect(repository.featuredStory?.id, 'glass-orbit');
    });

    test('keeps drafts out of discovery and includes them in the library', () {
      const draft = Story(
        id: 'my-draft',
        title: 'My Draft',
        author: 'Preview Author',
        category: 'Fantasy',
        synopsis: 'A preview synopsis for this story.',
        content: 'A sample story passage long enough for a local draft.',
        format: StoryFormat.text,
        minutes: 1,
        rating: 0,
        coverStyle: 1,
        isDraft: true,
      );
      repository.addStory(draft);

      expect(repository.stories.first.id, 'my-draft');
      expect(repository.search(query: 'My Draft'), isEmpty);
    });
  });
}
