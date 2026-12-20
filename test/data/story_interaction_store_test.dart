import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:story_stream/data/demo_story_repository.dart';
import 'package:story_stream/data/story_interaction_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late DemoStoryRepository stories;
  late StoryInteractionStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    stories = DemoStoryRepository();
    store = StoryInteractionStore(preferences);
  });

  test('persists likes and ratings in local preferences', () async {
    final story = stories.featuredStory!;
    await store.toggleLike(story);
    await store.setRating(story.id, 4);

    final restored = StoryInteractionStore(preferences);
    expect(restored.isLiked(story.id), isTrue);
    expect(restored.ratingFor(story.id), 4);
    expect(restored.likedCategories(stories.stories), contains(story.category));
  });

  test('accepts a 300-word comment and rejects 301 words', () async {
    final storyId = stories.featuredStory!.id;
    final threeHundredWords = List.filled(300, 'word').join(' ');
    expect(countCommentWords(threeHundredWords), 300);
    await store.addComment(storyId, threeHundredWords);
    expect(store.commentsFor(storyId).single.text, threeHundredWords);

    final threeHundredAndOneWords = List.filled(301, 'word').join(' ');
    expect(countCommentWords(threeHundredAndOneWords), 301);
    await expectLater(
      store.addComment(storyId, threeHundredAndOneWords),
      throwsArgumentError,
    );
    expect(store.commentsFor(storyId), hasLength(1));
  });

  test(
    'normalizes surrounding whitespace and rejects blank comments',
    () async {
      final storyId = stories.featuredStory!.id;
      await expectLater(
        store.addComment(storyId, ' \n\t '),
        throwsArgumentError,
      );
      await store.addComment(storyId, '  A thoughtful note.  ');
      expect(store.commentsFor(storyId).single.text, 'A thoughtful note.');
    },
  );
}
