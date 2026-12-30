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
    'counts words across repeated whitespace without stripping punctuation',
    () {
      final exactlyThreeHundred = List.filled(300, 'word,').join(' \n\t  ');
      expect(countCommentWords(exactlyThreeHundred), 300);
      expect(countCommentWords('$exactlyThreeHundred !!!'), 301);
    },
  );

  test('edits and deletes comments in persisted local state', () async {
    final storyId = stories.featuredStory!.id;
    await store.addComment(storyId, 'Original comment.');
    final comment = store.commentsFor(storyId).single;

    await store.updateComment(storyId, comment.id, 'Updated comment!');
    expect(store.commentsFor(storyId).single.text, 'Updated comment!');

    final restored = StoryInteractionStore(preferences);
    expect(restored.commentsFor(storyId).single.text, 'Updated comment!');
    await restored.deleteComment(storyId, comment.id);
    expect(restored.commentsFor(storyId), isEmpty);
    expect(StoryInteractionStore(preferences).commentsFor(storyId), isEmpty);
  });

  test(
    'rejects invalid comment edits and persists reader background reset',
    () async {
      final storyId = stories.featuredStory!.id;
      await store.addComment(storyId, 'Keep this comment.');
      final comment = store.commentsFor(storyId).single;
      await expectLater(
        store.updateComment(
          storyId,
          comment.id,
          List.filled(301, 'word').join(' '),
        ),
        throwsArgumentError,
      );

      await store.setReadingBackground(
        storyId,
        'https://images.example.test/reader.jpg',
      );
      expect(
        StoryInteractionStore(preferences).readingBackgroundFor(storyId),
        'https://images.example.test/reader.jpg',
      );
      await expectLater(
        store.setReadingBackground(storyId, 'http://images.example.test/a.jpg'),
        throwsArgumentError,
      );
      await store.setReadingBackground(storyId, null);
      expect(
        StoryInteractionStore(preferences).readingBackgroundFor(storyId),
        isNull,
      );
    },
  );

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
