import 'package:flutter_test/flutter_test.dart';
import 'package:story_stream/data/demo_story_repository.dart';

void main() {
  group('DemoStoryRepository', () {
    const repository = DemoStoryRepository();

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
  });
}
