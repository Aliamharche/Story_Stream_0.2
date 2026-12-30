import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:story_stream/data/story_interaction_store.dart';
import 'package:story_stream/models/story.dart';
import 'package:story_stream/screens/story_reader_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late StoryInteractionStore interactions;
  const story = Story(
    id: 'reader-interactions-test',
    title: 'Reader test story',
    author: 'Preview Author',
    category: 'Fantasy',
    synopsis: 'A reader interaction test story.',
    content: 'A story passage that is long enough to show in the reader.',
    format: StoryFormat.text,
    minutes: 1,
    rating: 0,
    coverStyle: 0,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    interactions = StoryInteractionStore(preferences);
  });

  testWidgets('edits and confirms deletion of a local reader comment', (
    tester,
  ) async {
    await interactions.addComment(story.id, 'Original comment.');
    await tester.pumpWidget(
      MaterialApp(
        home: StoryReaderScreen(story: story, interactions: interactions),
      ),
    );
    await tester.ensureVisible(find.text('Original comment.'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('comment-options')), findsOneWidget);

    await tester.tap(find.byKey(const Key('comment-options')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit comment'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).last,
      'Edited local comment.',
    );
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Edited local comment.'), findsOneWidget);

    await tester.ensureVisible(find.text('Edited local comment.'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('comment-options')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete comment'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-delete-comment')));
    await tester.pumpAndSettle();

    expect(interactions.commentsFor(story.id), isEmpty);
    expect(find.text('Edited local comment.'), findsNothing);
  });

  testWidgets('validates, saves, and resets a reader background URL', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: StoryReaderScreen(story: story, interactions: interactions),
      ),
    );
    await tester.tap(find.byTooltip('Reading appearance'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('reader-background-url')),
      'http://example.test/reader.jpg',
    );
    await tester.tap(find.byKey(const Key('reader-background-save')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid HTTPS image URL.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('reader-background-url')),
      'https://example.test/reader.jpg',
    );
    await tester.tap(find.byKey(const Key('reader-background-save')));
    await tester.pumpAndSettle();
    expect(
      interactions.readingBackgroundFor(story.id),
      'https://example.test/reader.jpg',
    );
    await tester.tap(find.byKey(const Key('reader-background-reset')));
    await tester.pumpAndSettle();
    expect(interactions.readingBackgroundFor(story.id), isNull);
  });
}
