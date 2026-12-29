import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:story_stream/data/demo_story_repository.dart';
import 'package:story_stream/models/story.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

    test(
      'keeps drafts out of discovery and includes them in the library',
      () async {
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
        await repository.addStory(draft);

        expect(repository.stories.first.id, 'my-draft');
        expect(repository.search(query: 'My Draft'), isEmpty);
      },
    );

    test(
      'restores saved stories and their title style after restart',
      () async {
        SharedPreferences.setMockInitialValues({});
        final preferences = await SharedPreferences.getInstance();
        await repository.restoreFrom(preferences);
        const story = Story(
          id: 'my-saved-story',
          title: 'Moonlit Draft',
          author: 'Preview Author',
          category: 'Fantasy',
          synopsis: 'A preview synopsis for this story.',
          content: 'A sample story passage long enough for a local draft.',
          format: StoryFormat.text,
          minutes: 1,
          rating: 0,
          coverStyle: 1,
          coverUrl: 'https://images.example.test/cover.jpg',
          isDraft: true,
          titleStyle: StoryTitleStyle.literary,
        );
        await repository.addStory(story);

        final restarted = DemoStoryRepository();
        await restarted.restoreFrom(preferences);
        expect(restarted.stories.first.toJson(), story.toJson());
        expect(restarted.search(query: 'Moonlit Draft'), isEmpty);
      },
    );
  });
}
